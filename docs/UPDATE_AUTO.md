# Mise à jour automatique silencieuse

TurquoiseMind vérifie les nouveautés sur GitHub au démarrage, puis toutes les 6 heures. Si une version signée plus récente existe pour la plateforme, le jeu la télécharge et l'installe sans boîte de dialogue. Si l'installation ne permet pas la mise à jour automatique (`.deb`, `.rpm`, dossier système, version portable Windows...), la carte **Mises à jour** n'apparaît pas dans les paramètres.

| Système | Installation qui se met à jour toute seule | Remarque |
|---|---|---|
| Windows | `TurquoiseMind-...-windows-x64-setup.exe`, avec le dossier par défaut (`%LOCALAPPDATA%\Programs\TurquoiseMind`) | La mise à jour s'installe à la fermeture du jeu. Une autre version portable ou un autre dossier ne se met pas à jour : la carte **Mises à jour** est alors masquée. |
| Linux | AppImage, « Dossier utilisateur » de l'installateur universel `.sh`, ou archive portable décompressée dans son propre dossier | La mise à jour s'applique à la fermeture du jeu. `.deb`, `.rpm` et dossiers sans droit d'écriture ne se mettent pas à jour : la carte est masquée. |
| Android | APK téléchargé sur GitHub (hors Google Play) | La première fois, autoriser « Installer des applications inconnues ». |

Chaque release GitHub contient un fichier `release.json` signé. Le jeu refuse tout fichier qui ne porte pas la signature d'une de ses clés publiques.

## Ce qu'il faut faire une seule fois

Les étapes ci-dessous se font sur ton ordinateur, avec Flutter installé et le projet récupéré (`flutter pub get` déjà lancé). Ne mets jamais les clés privées dans le dépôt.

### 1. Générer la clé de signature des mises à jour

```sh
dart run app_self_update:sign new-key --key "$HOME/cles-turquoisemind/main.key"
```

- L'outil demande une phrase secrète (au moins 8 caractères, lettres et signes du clavier anglais uniquement). Retiens-la.
- Il écrit le fichier `main.key` et affiche une clé publique. Copie cette clé publique.
- Sous Windows, remplace `$HOME/cles-turquoisemind/main.key` par par exemple `%USERPROFILE%\cles-turquoisemind\main.key`.

Crée aussi une clé de secours, à garder hors de l'ordinateur :

```sh
dart run app_self_update:sign new-key --key "$HOME/cles-turquoisemind/backup.key"
```

Copie aussi sa clé publique.

### 2. Ajouter les clés publiques dans GitHub (variables)

Dans le dépôt GitHub : **Settings → Secrets and variables → Actions → Variables → New repository variable**.

| Variable | Valeur |
|---|---|
| `UPDATE_PUBLIC_KEY_MAIN` | Clé publique affichée pour `main.key` |
| `UPDATE_PUBLIC_KEY_BACKUP` | Clé publique affichée pour `backup.key` (facultative mais conseillée) |

Ces clés publiques sont inscrites dans l'application au moment de la compilation.

### 3. Ajouter la clé privée dans GitHub (secrets)

Dans le même écran : **Secrets → New repository secret**.

| Secret | Valeur |
|---|---|
| `APP_SELF_UPDATE_KEY` | Tout le contenu du fichier `main.key` (pas le chemin du fichier) |
| `APP_SELF_UPDATE_KEY_PASSPHRASE` | La phrase secrète choisie à l'étape 1 |

### 4. Créer la clé de signature Android

La clé Android sert à signer l'APK. Android refuse une mise à jour signée avec une autre clé. Garde ce fichier et ses mots de passe : s'ils sont perdus, les personnes qui ont installé l'APK devront désinstaller puis réinstaller le jeu.

```sh
keytool -genkeypair -v -keystore turquoisemind-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias turquoisemind
```

`keytool` fait partie de Java. Choisis un mot de passe pour le fichier et un mot de passe pour la clé (souvent le même), et réponds aux questions affichées.

Encode ensuite le fichier en Base64 :

- Linux : `base64 -w0 turquoisemind-release.jks > keystore.b64`
- macOS : `base64 -i turquoisemind-release.jks -o keystore.b64`
- Windows PowerShell : `[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\turquoisemind-release.jks")) | Set-Content -NoNewline keystore.b64`

Ajoute ces secrets GitHub (**Secrets → New repository secret**) :

| Secret | Valeur |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Tout le contenu de `keystore.b64` |
| `ANDROID_KEYSTORE_PASSWORD` | Mot de passe du fichier `.jks` |
| `ANDROID_KEY_PASSWORD` | Mot de passe de la clé |
| `ANDROID_KEY_ALIAS` | `turquoisemind` (ou l'alias choisi) |

## Ensuite, pour chaque version

Le workflow **Release installers** refuse de continuer si une des clés obligatoires manque, et affiche son nom. `UPDATE_PUBLIC_KEY_MAIN`, les deux secrets `APP_SELF_UPDATE_*` et les quatre secrets Android sont obligatoires. `UPDATE_PUBLIC_KEY_BACKUP` est facultative mais conseillée.

Pour publier une version, pousse un tag ou lance le workflow manuellement :

```sh
git tag v0.2.0
git push origin v0.2.0
```

Le workflow :

1. inscrit la version dans l'application, pour Windows, Linux et Android ;
2. construit les fichiers, dont l'APK Android universel ;
3. signe les fichiers de mise à jour et crée `release.json` ;
4. publie la release GitHub avec tous les fichiers, `release.json` compris.

## Premier lancement sur Android

L'APK GitHub n'est pas installé par Google Play. Au premier téléchargement, Android demande d'autoriser « Installer des applications inconnues » pour TurquoiseMind.

Quand une mise à jour est prête :

- si l'autorisation manque, la carte **Mises à jour** des paramètres propose **Autoriser les mises à jour**. Au retour dans le jeu, la vérification reprend et l'installation démarre ;
- l'APK est confié au système, sans boîte de dialogue sur Android 12 et plus récent ;
- certains téléphones (Xiaomi, Samsung avec Auto Blocker) demandent une confirmation. Si l'application est au premier plan, la boîte d'Android s'ouvre. Sinon, une notification (si les notifications sont autorisées) permet de l'ouvrir ; au retour dans le jeu, la boîte s'ouvre aussi ;
- si le téléphone refuse l'installation silencieuse, la prochaine ouverture du jeu ou le bouton **Vérifier maintenant** des paramètres ouvre la boîte d'Android pour terminer la mise à jour ;
- après l'installation, Android ferme le jeu. Une notification **TurquoiseMind est à jour** permet de le rouvrir.

## Sauvegarde et sécurité

- Ne mets jamais `main.key`, `backup.key`, `turquoisemind-release.jks`, `keystore.b64` ni les mots de passe dans le dépôt ou dans une conversation.
- Garde une copie de `main.key` et de `backup.key` et de leurs phrases secrètes dans un endroit sûr, hors de l'ordinateur.
- En cas de fuite d'une clé, retire-la et remplace-la. Pour changer une clé de mise à jour sans bloquer les joueurs : livre d'abord une version qui contient la nouvelle clé publique, signe les releases suivantes avec la nouvelle clé, puis retire l'ancienne.
