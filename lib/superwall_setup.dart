import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:superwallkit_flutter/superwallkit_flutter.dart';

/// Vrai uniquement après confirmation que le SDK Superwall est configuré.
final ValueNotifier<bool> _superwallReady = ValueNotifier<bool>(false);

String _superwallApiKey() {
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      return const String.fromEnvironment('SUPERWALL_IOS_API_KEY');
    case TargetPlatform.android:
      return const String.fromEnvironment('SUPERWALL_ANDROID_API_KEY');
    default:
      return '';
  }
}

/// Configure Superwall au démarrage sur mobile, si une clé publique pk_ existe.
void configureSuperwall() {
  if (kIsWeb) return;
  if (defaultTargetPlatform != TargetPlatform.iOS &&
      defaultTargetPlatform != TargetPlatform.android) {
    return;
  }

  final key = _superwallApiKey();
  if (key.isEmpty || !key.startsWith('pk_')) return;

  try {
    final options = SuperwallOptions();
    if (kDebugMode) {
      options.testModeBehavior = TestModeBehavior.always;
    }
    _superwallReady.value = false;
    Superwall.configure(key, options: options, completion: () async {
      try {
        _superwallReady.value =
            await Superwall.shared.getConfigurationStatus() ==
                ConfigurationStatus.configured;
      } catch (_) {}
    });
  } catch (_) {}
}

/// Bouton « Upgrade » qui ouvre le paywall Superwall (placement campaign_trigger).
class SuperwallUpgradeButton extends StatelessWidget {
  const SuperwallUpgradeButton({super.key});

  Future<void> _openPaywall() async {
    try {
      await Superwall.shared.registerPlacement('campaign_trigger');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _superwallReady,
      builder: (context, ready, _) {
        if (!ready) return const SizedBox.shrink();
        return ElevatedButton(
          onPressed: () => unawaited(_openPaywall()),
          child: const Text('Upgrade'),
        );
      },
    );
  }
}
