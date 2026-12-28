# UsiFlow - création de la clé de signature Android (APK), sur le PC d'Adel.
# Crée usiflow.jks + mot de passe dans CE dossier, puis guide l'ajout des 2 secrets GitHub.
$ErrorActionPreference = 'Stop'
$ici = Split-Path -Parent $MyInvocation.MyCommand.Path
$jks = Join-Path $ici 'usiflow.jks'
$mdpFichier = Join-Path $ici 'mot-de-passe-apk.txt'

function Trouver-Keytool {
  $c = Get-Command keytool -ErrorAction SilentlyContinue
  if ($c) { return $c.Source }
  $cand = @()
  if ($env:JAVA_HOME) { $cand += Join-Path $env:JAVA_HOME 'bin\keytool.exe' }
  $cand += "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe"
  $cand += "$env:ProgramFiles\Android\Android Studio\jre\bin\keytool.exe"
  $cand += Get-ChildItem "$env:USERPROFILE\.jdks\*\bin\keytool.exe" -ErrorAction SilentlyContinue | ForEach-Object FullName
  $cand += Get-ChildItem "$env:ProgramFiles\Java\*\bin\keytool.exe", "$env:ProgramFiles\Eclipse Adoptium\*\bin\keytool.exe" -ErrorAction SilentlyContinue | ForEach-Object FullName
  foreach ($k in $cand) { if ($k -and (Test-Path $k)) { return $k } }
  return $null
}

Write-Host '=== UsiFlow : clé de signature Android ===' -ForegroundColor Cyan
if (Test-Path $jks) {
  Write-Host "La clé existe déjà : $jks (elle n'est pas remplacée)." -ForegroundColor Yellow
  if (-not (Test-Path $mdpFichier)) { Write-Host 'Mot de passe introuvable (mot-de-passe-apk.txt).' -ForegroundColor Red; Read-Host 'Entrée pour fermer'; exit 1 }
  $mdp = (Get-Content $mdpFichier -Raw).Trim()
} else {
  $keytool = Trouver-Keytool
  if (-not $keytool) { Write-Host 'keytool introuvable : installez Android Studio ou Java (Temurin 17), puis relancez.' -ForegroundColor Red; Read-Host 'Entrée pour fermer'; exit 1 }
  Write-Host "keytool : $keytool"
  $car = [char[]]'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  $octets = New-Object byte[] 24; $rng.GetBytes($octets)
  $mdp = -join ($octets | ForEach-Object { $car[$_ % $car.Length] })
  & $keytool -genkeypair -keystore $jks -storetype PKCS12 -alias usiflow -keyalg RSA -keysize 4096 -validity 10000 -dname 'CN=UsiFlow, O=UsiFlow, C=DZ' -storepass $mdp -keypass $mdp
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path $jks)) { Write-Host 'Échec de keytool.' -ForegroundColor Red; Read-Host 'Entrée pour fermer'; exit 1 }
  Set-Content -Path $mdpFichier -Value $mdp -Encoding ASCII
  Write-Host "Clé créée : $jks" -ForegroundColor Green
}

$page = 'https://github.com/adelengineer/usiflow/settings/secrets/actions/new'
Write-Host ''
Write-Host 'ÉTAPE 1/2 : le MOT DE PASSE est copié.' -ForegroundColor Cyan
Set-Clipboard -Value $mdp
Start-Process $page
Write-Host '  Dans la page GitHub : Name = USIFLOW_KEYSTORE_PASSWORD , Secret = Ctrl+V , puis "Add secret".'
Read-Host '  Entrée quand c''est fait'
Write-Host 'ÉTAPE 2/2 : le FICHIER (base64) est copié.' -ForegroundColor Cyan
Set-Clipboard -Value ([Convert]::ToBase64String([IO.File]::ReadAllBytes($jks)))
Start-Process $page
Write-Host '  Name = USIFLOW_KEYSTORE_B64 , Secret = Ctrl+V , puis "Add secret".'
Read-Host '  Entrée quand c''est fait'
Set-Clipboard -Value ' '
Write-Host ''
Write-Host 'Terminé. Dites "تم" à Claude : il relance le build signé.' -ForegroundColor Green
Write-Host 'IMPORTANT : copiez usiflow.jks ET mot-de-passe-apk.txt sur votre clé USB (avec usiflow-editeur.key).' -ForegroundColor Yellow
Read-Host 'Entrée pour fermer'
