# Essai de l'installateur Windows comme chez un client (lancé par la CI, sur une machine neuve).
# NE PAS lancer sur un vrai poste : il efface les données d'UsiFlow de ce PC.
param(
  [Parameter(Mandatory)] [string] $Setup,
  [string] $Ancien = '',
  [Parameter(Mandatory)] [string] $Images
)
$ErrorActionPreference = 'Stop'
if (-not $env:GITHUB_ACTIONS) { throw 'Réservé à la CI : ce script efface les données locales.' }
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
New-Item -ItemType Directory -Force $Images | Out-Null

$dossier = "$env:ProgramFiles\UsiFlow"
$exe = "$dossier\usiflow.exe"
$donnees = "$env:APPDATA\UsiFlow"
$script:echecs = @()

function Verifier([string] $quoi, [bool] $ok, [string] $detail = '') {
  if ($ok) { Write-Host "OK     $quoi" }
  else { Write-Host "::error::ECHEC  $quoi $detail"; $script:echecs += $quoi }
}

function Photo([string] $nom) {
  try {
    $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $img = New-Object System.Drawing.Bitmap $b.Width, $b.Height
    $g = [System.Drawing.Graphics]::FromImage($img)
    $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
    $img.Save("$Images\$nom.png")
    $g.Dispose(); $img.Dispose()
  } catch { Write-Host "Photo $nom impossible : $_" }
}

function Base { Get-ChildItem $donnees -Recurse -Filter '*.sqlite' -ErrorAction SilentlyContinue | Select-Object -First 1 }

function Installer([string] $fichier, [string] $langue) {
  $p = Start-Process $fichier "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /ALLUSERS /LANG=$langue /LOG=`"$Images\install-$langue.log`"" -PassThru
  if (-not $p.WaitForExit(180000)) { $p.Kill(); return -1 }
  return $p.ExitCode
}

function Demarrer([string] $photo) {
  $p = Start-Process $exe -PassThru
  Start-Sleep 20
  $p.Refresh()
  Photo $photo
  Verifier "$photo : le programme reste ouvert" (-not $p.HasExited) "(code $($p.ExitCode))"
  if (-not $p.HasExited) {
    Verifier "$photo : il répond et a sa fenêtre" ($p.Responding -and $p.MainWindowHandle -ne 0)
  }
  $b = Base
  Verifier "$photo : la base est créée" ($null -ne $b -and $b.Length -gt 0)
  return $p
}

function Desinstaller {
  Start-Process "$dossier\unins000.exe" '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -Wait
  for ($i = 0; $i -lt 30 -and (Test-Path $exe); $i++) { Start-Sleep 1 }
}

function ReglePareFeu([string] $nom) { [bool](Get-NetFirewallRule -DisplayName $nom -ErrorAction SilentlyContinue) }

# ------------------------------------------------ 1. première installation, à la main, en arabe
Write-Host '== Première installation (fenêtres en arabe)'
Verifier 'PC sans UsiFlow au départ' (-not (Test-Path $exe) -and -not (Test-Path $donnees))
$s = Start-Process $Setup '/LANG=ar' -PassThru
for ($i = 1; $i -le 9 -and -not $s.HasExited; $i++) {
  Start-Sleep 4
  Photo "installateur-ar-$i"
  if (Test-Path "$dossier\unins000.dat") { Start-Sleep 6; Photo "installateur-ar-fin"; }
  [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
}
if (-not $s.WaitForExit(60000)) { $s.Kill() }
if (-not (Test-Path $exe)) {
  Write-Host "::warning::L'installation par les fenêtres n'a pas abouti (clavier de la machine ?) : reprise en silencieux."
  Get-Process | Where-Object { $_.Path -like '*is-*.tmp*' } | Stop-Process -Force
  Verifier 'installation silencieuse' ((Installer $Setup 'ar') -eq 0)
}
# « Lancer UsiFlow » de la dernière page.
Start-Sleep 5
Get-Process usiflow -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 2

Verifier 'programme installé' (Test-Path $exe)
Verifier 'raccourci sur le Bureau' ((Test-Path "$env:PUBLIC\Desktop\UsiFlow.lnk") -or (Test-Path "$env:USERPROFILE\Desktop\UsiFlow.lnk"))
Verifier 'dossier des données choisi' (Test-Path "$dossier\dossier-export.txt")
Verifier 'pare-feu : Serveur' (ReglePareFeu 'UsiFlow Serveur')
Verifier 'pare-feu : Recherche' (ReglePareFeu 'UsiFlow Recherche')

# ------------------------------------------------ 2. rien ne manque sur un Windows neuf
# Les machines de la CI ont déjà le runtime Visual C++ : on regarde donc ce que chaque fichier
# demande (dartjni.dll ne sert que sur Android). Tout ce qui n'est pas dans Windows doit être dans le dossier d'UsiFlow.
Write-Host '== Fichiers demandés par le programme'
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
$dumpbin = (Get-ChildItem "$vs\VC\Tools\MSVC\*\bin\Hostx64\x64\dumpbin.exe" | Select-Object -Last 1).FullName
$horsWindows = '^(msvcp\d|vcruntime|concrt|vccorlib|vcomp|mfc|atl\d)'
foreach ($f in Get-ChildItem $dossier -File | Where-Object { $_.Extension -in '.exe', '.dll' -and $_.Name -notlike 'unins*' -and $_.Name -ne 'dartjni.dll' }) {
  $demandes = & $dumpbin /nologo /dependents $f.FullName | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^\S+\.dll$' }
  $manque = $demandes | Where-Object {
    -not (Test-Path "$dossier\$_") -and ($_ -match $horsWindows -or ($_ -notmatch '^(api|ext)-ms-' -and -not (Test-Path "$env:SystemRoot\System32\$_")))
  }
  Verifier "$($f.Name) trouve tout" (-not $manque) "manque : $($manque -join ', ')"
}

# ------------------------------------------------ 3. premier démarrage
Write-Host '== Premier démarrage'
$p = Demarrer 'premier-demarrage'
if (-not $p.HasExited) {
  $ailleurs = $p.Modules | Where-Object { $_.ModuleName -match $horsWindows -and $_.FileName -notlike "$dossier\*" }
  Verifier 'runtime Visual C++ pris dans le dossier du programme' (-not $ailleurs) ($ailleurs.FileName -join ', ')
  Write-Host ("Mémoire : {0:N0} Mo" -f ($p.WorkingSet64 / 1MB))
  Stop-Process $p -Force
  Start-Sleep 2
}

# ------------------------------------------------ 4. désinstallation : les données restent
Write-Host '== Désinstallation'
Desinstaller
Verifier 'programme retiré' (-not (Test-Path $exe))
Verifier 'pare-feu nettoyé' (-not (ReglePareFeu 'UsiFlow Serveur') -and -not (ReglePareFeu 'UsiFlow Recherche'))
Verifier "données de l'atelier gardées" ($null -ne (Base))

# ------------------------------------------------ 5. mise à jour pendant que l'ancienne version tourne
Write-Host '== Mise à jour'
Remove-Item $donnees -Recurse -Force
if (-not $Ancien -or -not (Test-Path $Ancien)) { $Ancien = $Setup }
Verifier 'ancienne version installée' ((Installer $Ancien 'fr') -eq 0)
Write-Host "Ancienne version : $((Get-Item $exe).VersionInfo.ProductVersion)"
Write-Host "Runtime Visual C++ fourni par l'ancienne version : $(Test-Path "$dossier\vcruntime140.dll")"
$p = Demarrer 'ancienne-version'
$creee = (Base).CreationTimeUtc
Verifier 'mise à jour installée' ((Installer $Setup 'ar') -eq 0)
Verifier "l'ancienne version est fermée" ($p.HasExited)
Get-Process usiflow -ErrorAction SilentlyContinue | Stop-Process -Force
Write-Host "Nouvelle version : $((Get-Item $exe).VersionInfo.ProductVersion)"
Verifier 'même base après la mise à jour' ($null -ne (Base) -and (Base).CreationTimeUtc -eq $creee)
$p = Demarrer 'apres-mise-a-jour'
if (-not $p.HasExited) { Stop-Process $p -Force; Start-Sleep 2 }
Desinstaller

# Les photos dans le journal aussi (pour les voir sans télécharger), si le message de commit le demande.
if ($env:PHOTOS_JOURNAL -eq 'true') {
  $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
  $reglage = New-Object System.Drawing.Imaging.EncoderParameters 1
  $reglage.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), 45L
  foreach ($f in Get-ChildItem $Images -Filter *.png) {
    $i = [System.Drawing.Image]::FromFile($f.FullName)
    $m = New-Object System.IO.MemoryStream
    $i.Save($m, $codec, $reglage); $i.Dispose()
    Write-Host "PHOTO $($f.BaseName) $([Convert]::ToBase64String($m.ToArray()))"
  }
}
if ($script:echecs.Count) { Write-Host "$($script:echecs.Count) échec(s)"; exit 1 }
Write-Host 'Essai d''installation réussi.'
