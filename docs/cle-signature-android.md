# Clé de signature Android (APK)

Android n'installe une mise à jour **que si elle est signée avec la même clé** que
l'application déjà installée. Avec la clé de test de la CI, il faut désinstaller avant
chaque mise à jour. Avec la clé UsiFlow stable, les mises à jour s'installent par-dessus,
sans perdre la configuration du téléphone.

## Où est la clé

- **Jamais dans le dépôt** (`*.jks`, `*.keystore` et `android/key.properties` sont ignorés par git).
- Dans la CI : deux secrets du dépôt GitHub (Settings → Secrets and variables → Actions) :
  | Secret | Contenu |
  |---|---|
  | `USIFLOW_KEYSTORE_B64` | le fichier `usiflow.jks` encodé en base64 (une seule ligne) |
  | `USIFLOW_KEYSTORE_PASSWORD` | le mot de passe du fichier (le même pour la clé) |
- Alias de la clé : `usiflow` (variable `USIFLOW_KEY_ALIAS` pour un autre alias).
- Sans ces secrets, la CI signe avec la clé de test et affiche un avertissement.

## Garder une copie

Gardez `usiflow.jks` **et** son mot de passe en deux endroits sûrs (clé USB rangée hors de
l'atelier + Google Drive personnel, par exemple). Si la clé est perdue, les téléphones
devront désinstaller UsiFlow une fois pour passer à une nouvelle clé (les données de
l'atelier sont sur le Serveur : rien n'est perdu, il faut seulement rappairer le téléphone).

## Le plus simple : script Windows

`tool/windows/Creer-cle-APK.bat` (double-clic) : trouve `keytool` (Android Studio, Java,
`%USERPROFILE%\.jdks`), crée `usiflow.jks` + `mot-de-passe-apk.txt` dans son dossier
(ne remplace jamais une clé existante), puis copie tour à tour le mot de passe et le
base64 dans le presse-papiers et ouvre la page des secrets GitHub.

## Créer la clé à la main (PC avec Java / Android Studio)

```
keytool -genkeypair -v -keystore usiflow.jks -storetype PKCS12 -alias usiflow -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=UsiFlow, O=UsiFlow, C=DZ"
```

Puis, dans PowerShell ouvert dans le même dossier (`ReadAllBytes` sans chemin complet
lit le dossier de Windows, pas le dossier courant), copier le base64 dans le presse-papiers :

```
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\usiflow.jks")) | Set-Clipboard
```

Collez-le dans le secret `USIFLOW_KEYSTORE_B64`, et le mot de passe dans
`USIFLOW_KEYSTORE_PASSWORD`. Le prochain build de la CI est signé avec cette clé.

## Build local

Créez `android/key.properties` (ignoré par git) :

```
storeFile=C:/chemin/usiflow.jks
storePassword=...
keyAlias=usiflow
keyPassword=...
```

## Passage à la clé stable

Le premier APK signé avec la clé stable demande **une dernière désinstallation** de
l'APK de test sur chaque téléphone. Ensuite, plus jamais.
