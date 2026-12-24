import 'dart:async';
import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:app_self_update/app_self_update.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/localization/localization_manager.dart';

/// État lisible de la mise à jour automatique (affiché dans les paramètres).
enum UpdateState {
  /// Mise à jour indisponible : pas de clé publique, ou installation non
  /// prise en charge (paquet système, version portable, etc.).
  disabled,

  /// Aucune vérification en cours.
  idle,

  /// Recherche d'une version plus récente sur GitHub.
  checking,

  /// Téléchargement de la nouvelle version.
  downloading,

  /// Installation en cours de préparation ou d'exécution.
  installing,

  /// Mise à jour prête : elle s'installera à la fermeture du jeu.
  readyToInstall,

  /// Android demande l'autorisation « Installer des applications inconnues ».
  needsPermission,

  /// La dernière vérification ou installation a échoué.
  error,
}

/// Mise à jour automatique de TurquoiseMind.
///
/// Elle vérifie les releases GitHub au démarrage puis toutes les 6 heures.
/// Le fichier est signé et vérifié avant toute installation.
/// - Windows : l'installateur silencieux démarre à la fermeture du jeu ;
/// - Linux : l'AppImage ou le dossier utilisateur est remplacé à la fermeture ;
/// - Android : l'APK est confié au système dès qu'il est téléchargé.
class AppUpdateService extends ChangeNotifier with WidgetsBindingObserver {
  AppUpdateService({required LocalizationManager localization})
      : _localization = localization;

  static const String owner = 'davidharputoglu';
  static const String repo = 'turquoise-mind';
  static const String appId = 'com.davidharputoglu.turquoisemind';
  static const Duration checkInterval = Duration(hours: 6);
  static const String _retryWithBoxKey = 'update_retry_with_box';

  // Clés publiques fournies à la compilation par GitHub Actions
  // (variables du dépôt UPDATE_PUBLIC_KEY_MAIN et UPDATE_PUBLIC_KEY_BACKUP).
  static const String _mainKey = String.fromEnvironment(
    'UPDATE_PUBLIC_KEY_MAIN',
  );
  static const String _backupKey = String.fromEnvironment(
    'UPDATE_PUBLIC_KEY_BACKUP',
  );

  final LocalizationManager _localization;
  AppSelfUpdate? _updater;
  AndroidApkInstaller? _androidInstaller;
  StreamSubscription<InstallResult>? _androidResults;
  Timer? _timer;
  bool _started = false;
  bool _busy = false;
  bool _installStarted = false;
  bool _needsPermission = false;
  bool _manualRequested = false;
  bool _attendedInstall = false;
  bool _waitingForBox = false;
  bool _retryWithBox = false;
  UpdateChoice? _pendingUpdate;
  File? _pendingFile;

  UpdateState _state = UpdateState.disabled;
  String? _availableVersion;

  UpdateState get state => _state;
  bool get enabled => _updater != null;
  bool get needsPermission => _needsPermission;
  String? get availableVersion => _availableVersion;

  List<String> get _publicKeys => [_mainKey, _backupKey]
      .map((key) => key.trim())
      .where((key) => key.isNotEmpty)
      .toList();

  /// Démarre la surveillance des mises à jour. Sans clé publique dans la
  /// compilation (développement local), la mise à jour reste désactivée.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    if (_publicKeys.isEmpty) {
      _setState(UpdateState.disabled);
      return;
    }

    final PackageInfo info;
    try {
      info = await PackageInfo.fromPlatform();
    } catch (error) {
      debugPrint('Mise à jour : version de l\'application illisible : $error');
      _setState(UpdateState.disabled);
      return;
    }

    try {
      if (Platform.isAndroid) {
        final androidInstaller = AndroidApkInstaller(notices: _androidNotices);
        _androidInstaller = androidInstaller;
        _androidResults = androidInstaller.results.listen(_onAndroidResult);
      }
      _updater = AppSelfUpdate.github(
        owner: owner,
        repo: repo,
        appId: appId,
        publicKeys: _publicKeys,
        currentVersion: info.version,
        quit: _quit,
        windowsSwitches: const ['/UPDATE'],
        windowsUnattendedSwitches: const ['/NORELAUNCH'],
        installer: _androidInstaller,
        log: (message) => debugPrint('Mise à jour : $message'),
      );
    } catch (error) {
      debugPrint('Mise à jour : configuration invalide : $error');
      _updater = null;
      _setState(UpdateState.disabled);
      return;
    }

    // Une installation non prise en charge (paquet système, version portable,
    // Windows installé hors du dossier par défaut...) masque la carte.
    try {
      final readiness = await _updater!.readiness();
      if (readiness is InstallUnsupported) {
        debugPrint(
          'Mise à jour : installation non prise en charge : ${readiness.reason}',
        );
        _disable();
        return;
      }
    } catch (error) {
      debugPrint('Mise à jour : état de l\'installation illisible : $error');
    }

    if (Platform.isAndroid) {
      try {
        final prefs = await SharedPreferences.getInstance();
        _retryWithBox = prefs.getBool(_retryWithBoxKey) ?? false;
      } catch (error) {
        debugPrint('Mise à jour : réglage Android illisible : $error');
      }
    }

    WidgetsBinding.instance.addObserver(this);

    // Vérifie si la mise à jour lancée au démarrage précédent a bien eu lieu
    // et nettoie les anciens fichiers temporaires.
    try {
      await _updater!.confirmStart();
    } catch (error) {
      debugPrint('Mise à jour : vérification du démarrage : $error');
    }

    _setState(UpdateState.idle);
    // Laisse le menu s'afficher, puis vérifie silencieusement.
    unawaited(Future<void>.delayed(const Duration(seconds: 3), _check));
    _scheduleChecks();
  }

  AndroidUpdateNotices _androidNotices() {
    final t = _localization.t;
    return AndroidUpdateNotices(
      channelName: t('updates.notification_channel'),
      readyTitle: t('updates.notification_ready_title'),
      readyText: t('updates.notification_ready_text'),
      readyOpenText: t('updates.notification_ready_open'),
      updatedTitle: t('updates.notification_updated_title'),
    );
  }

  /// Vérifie maintenant (bouton des paramètres ou retour au jeu). Sur
  /// Android, l'installation demandée à la main ouvre la boîte de
  /// confirmation d'Android si le téléphone l'exige.
  Future<void> checkNow() {
    _manualRequested = true;
    return _check();
  }

  void _scheduleChecks() {
    _timer?.cancel();
    _timer = Timer.periodic(checkInterval, (_) {
      // Sur Android, une boîte doit être confirmée par la personne : on
      // attend qu'elle revienne dans l'application ou qu'elle demande
      // elle-même la vérification.
      if (!_retryWithBox) unawaited(_check());
    });
  }

  /// Mémorise qu'Android exige la boîte système (téléphones Xiaomi...),
  /// pour la prochaine ouverture de l'application.
  void _setRetryWithBox(bool value) {
    if (_retryWithBox == value) return;
    _retryWithBox = value;
    unawaited(_saveRetryWithBox(value));
  }

  Future<void> _saveRetryWithBox(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_retryWithBoxKey, value);
    } catch (error) {
      debugPrint('Mise à jour : réglage Android non enregistré : $error');
    }
  }

  void _disable() {
    _timer?.cancel();
    _timer = null;
    unawaited(_androidResults?.cancel());
    _androidResults = null;
    _androidInstaller?.dispose();
    _androidInstaller = null;
    final updater = _updater;
    _updater = null;
    if (updater != null) unawaited(updater.cancel());
    WidgetsBinding.instance.removeObserver(this);
    _needsPermission = false;
    _pendingUpdate = null;
    _pendingFile = null;
    _setState(UpdateState.disabled);
  }

  // ----------------------------- Android -----------------------------------

  /// Ouvre la boîte d'installation d'Android. Si l'application n'est pas au
  /// premier plan, une notification propose de l'ouvrir (quand Android
  /// autorise les notifications).
  Future<void> _showAndroidBox() async {
    final installer = _androidInstaller;
    if (installer == null) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final inFront = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (inFront) {
      final opened = await _reopenAndroidBox();
      if (!opened) await _notifyAndroidReady();
    } else {
      await _notifyAndroidReady();
    }
  }

  Future<bool> _reopenAndroidBox() async {
    final installer = _androidInstaller;
    if (installer == null) return false;
    try {
      return await installer.reopenPending();
    } catch (error) {
      debugPrint('Mise à jour Android : ouverture de la boîte : $error');
      return false;
    }
  }

  Future<void> _notifyAndroidReady() async {
    final installer = _androidInstaller;
    if (installer == null) return;
    try {
      await installer.notifyReady(waiting: true);
    } catch (error) {
      debugPrint('Mise à jour Android : notification impossible : $error');
    }
  }

  /// Résultat d'une installation Android, y compris après le redémarrage
  /// de l'application par le système.
  void _onAndroidResult(InstallResult result) {
    switch (result.outcome) {
      case InstallOutcome.waitingForPerson:
        _waitingForBox = true;
        // Pour une installation demandée à la main, le module ouvre déjà la
        // boîte quand l'application est au premier plan.
        if (!_attendedInstall) {
          unawaited(_showAndroidBox());
        }
        break;
      case InstallOutcome.installed:
        _waitingForBox = false;
        _attendedInstall = false;
        _installStarted = false;
        _setRetryWithBox(false);
        _setState(UpdateState.idle);
        _scheduleChecks();
        break;
      case InstallOutcome.cancelled:
        _waitingForBox = false;
        _attendedInstall = false;
        _installStarted = false;
        _setRetryWithBox(false);
        _setState(UpdateState.idle);
        _scheduleChecks();
        break;
      case InstallOutcome.failed:
        debugPrint('Mise à jour Android refusée : ${result.reason}');
        _waitingForBox = false;
        _attendedInstall = false;
        _installStarted = false;
        // Téléphone qui refuse l'installation silencieuse (Xiaomi...) : la
        // prochaine ouverture de l'application ouvre la boîte système.
        _setRetryWithBox(
          result.reason?.contains('refused without asking') ?? false,
        );
        _setState(UpdateState.error);
        _scheduleChecks();
        break;
    }
  }

  /// Ouvre la page Android « Installer des applications inconnues ».
  Future<void> openInstallPermission() async {
    final updater = _updater;
    if (updater == null) return;
    try {
      await updater.openSettings();
    } catch (error) {
      debugPrint('Mise à jour : ouverture des autorisations : $error');
    }
  }

  // ------------------------- Vérification et téléchargement ----------------

  Future<void> _check() async {
    final updater = _updater;
    if (updater == null || _busy || _installStarted || _pendingUpdate != null) {
      _manualRequested = false;
      return;
    }
    final attended = Platform.isAndroid && (_manualRequested || _retryWithBox);
    _manualRequested = false;
    _busy = true;
    _setState(UpdateState.checking);
    try {
      final update = await updater.check();
      if (update == null) {
        if (updater.unverifiedVersion != null) {
          debugPrint(
            'Mise à jour : la version ${updater.unverifiedVersion} n\'est pas '
            'signée par une clé de confiance, elle est ignorée.',
          );
        }
        _needsPermission = false;
        _setRetryWithBox(false);
        _setState(UpdateState.idle);
        return;
      }
      _availableVersion = update.release.version;

      final readiness = await updater.readiness();
      if (readiness is InstallUnsupported) {
        debugPrint(
          'Mise à jour : installation automatique impossible : '
          '${readiness.reason}',
        );
        _disable();
        return;
      }
      if (readiness is InstallNeedsPermission) {
        _needsPermission = true;
        _setState(UpdateState.needsPermission);
        return;
      }
      _needsPermission = false;

      _setState(UpdateState.downloading);
      final file = await updater.download(update);

      if (Platform.isAndroid) {
        // Android lance l'installation tout de suite. Le système continue
        // même si l'application se ferme.
        _attendedInstall = attended;
        _installStarted = true;
        _timer?.cancel();
        _timer = null;
        _setState(UpdateState.installing);
        await updater.install(
          update,
          file,
          mode: attended ? InstallMode.now : InstallMode.onQuit,
        );
      } else {
        // Windows et Linux : l'installation démarre seulement à la fermeture
        // du jeu (voir didRequestAppExit).
        _pendingUpdate = update;
        _pendingFile = file;
        _timer?.cancel();
        _timer = null;
        _setState(UpdateState.readyToInstall);
      }
    } on UpdateFailure catch (error) {
      debugPrint(
        'Mise à jour impossible (${error.stage.name}) : ${error.reason}',
      );
      _installStarted = false;
      _attendedInstall = false;
      if (error.stage == UpdateStage.permission) {
        _needsPermission = true;
        _setState(UpdateState.needsPermission);
      } else {
        _setState(UpdateState.error);
      }
      _scheduleChecks();
    } catch (error) {
      debugPrint('Mise à jour impossible : $error');
      _installStarted = false;
      _attendedInstall = false;
      _setState(UpdateState.error);
      _scheduleChecks();
    } finally {
      _busy = false;
    }
  }

  // ------------------------- Fermeture et cycle de vie ---------------------

  /// Fermeture du jeu sur Windows et Linux : lance l'installation préparée,
  /// puis laisse le système fermer l'application. L'installateur (Windows)
  /// ou le petit script (Linux) attend la fin du processus et applique la
  /// mise à jour.
  @override
  Future<AppExitResponse> didRequestAppExit() async {
    await _installPendingOnExit();
    return AppExitResponse.exit;
  }

  Future<void> _installPendingOnExit() async {
    final updater = _updater;
    final update = _pendingUpdate;
    final file = _pendingFile;
    if (updater == null || update == null || file == null || _installStarted) {
      return;
    }
    _installStarted = true;
    _pendingUpdate = null;
    _pendingFile = null;
    _setState(UpdateState.installing);
    try {
      await updater.install(update, file, mode: InstallMode.onQuit);
    } catch (error) {
      debugPrint(
          'Mise à jour : installation à la fermeture impossible : $error');
      _installStarted = false;
      _setState(UpdateState.error);
      _scheduleChecks();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !Platform.isAndroid) return;
    if (_waitingForBox && _installStarted) {
      // Retour dans l'application alors qu'Android attend une confirmation.
      unawaited(_reopenAndroidBox());
    } else if (_needsPermission || _retryWithBox) {
      // Retour des autorisations, ou téléphone qui exige la boîte système.
      unawaited(_check());
    }
  }

  Future<void> _quit() async {
    await _updater?.cancel();
    exit(0);
  }

  void _setState(UpdateState state) {
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_androidResults?.cancel());
    _androidInstaller?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_updater?.cancel());
    super.dispose();
  }
}
