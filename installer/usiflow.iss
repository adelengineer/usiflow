; Installateur Windows d'UsiFlow (Inno Setup 6).
; Construit par la CI : iscc /DVersion=0.2.0 installer\usiflow.iss
; Résultat : installer\Output\UsiFlow-Setup-<version>.exe

#ifndef Version
  #define Version "0.0.0"
#endif

[Setup]
; Identifiant FIXE : ne jamais le changer (sinon Windows voit un autre programme
; et la mise à jour ne remplace plus l'ancienne version).
AppId={{6F2C8E4A-3B1D-4C7E-9A52-0D8E1F4B7C31}
AppName=UsiFlow
AppVersion={#Version}
AppVerName=UsiFlow {#Version}
AppPublisher=UsiFlow
VersionInfoVersion={#Version}
VersionInfoProductName=UsiFlow
DefaultDirName={autopf}\UsiFlow
DefaultGroupName=UsiFlow
DisableProgramGroupPage=yes
; Programme installé pour tout le PC (Program Files) ; choix « pour moi seulement » possible.
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\usiflow.exe
UninstallDisplayName=UsiFlow
WizardStyle=modern
WizardSizePercent=110
Compression=lzma2/ultra64
SolidCompression=yes
OutputDir=Output
OutputBaseFilename=UsiFlow-Setup-{#Version}
; Fermer UsiFlow s'il est ouvert pendant une mise à jour.
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"
; Traduction arabe officielle d'Inno Setup, copiée ici : absente des anciennes versions du compilateur.
Name: "ar"; MessagesFile: "Arabic.isl"

[CustomMessages]
fr.Raccourci=Créer un raccourci sur le Bureau
en.Raccourci=Create a desktop shortcut
ar.Raccourci=إنشاء اختصار على سطح المكتب
fr.Pare=Autoriser les téléphones et postes de l'atelier à joindre ce PC (pare-feu, ports 8742-8743)
en.Pare=Allow workshop phones and PCs to reach this PC (firewall, ports 8742-8743)
ar.Pare=السماح لهواتف وحواسيب الورشة بالاتصال بهذا الحاسوب (جدار الحماية، المنفذان 8742-8743)
fr.Lancer=Lancer UsiFlow
en.Lancer=Launch UsiFlow
ar.Lancer=تشغيل UsiFlow
fr.DossierTitre=Dossier des données de l'atelier
en.DossierTitre=Workshop data folder
ar.DossierTitre=مجلد بيانات الورشة
fr.DossierSous=Où UsiFlow range les fichiers Excel, plans et fichiers CAO de chaque société ?
en.DossierSous=Where should UsiFlow keep the Excel, drawing and CAD files of each company?
ar.DossierSous=أين يحفظ UsiFlow ملفات Excel والمخططات وملفات CAO لكل شركة؟
fr.DossierTexte=Un dossier par société, avec son fichier Excel (commandes, état, livraisons, paiements) et ses plans. Ils restent lisibles même sans UsiFlow. Conseil : un 2e disque (D:) ou un dossier synchronisé. Modifiable ensuite dans Paramètres → Sauvegarde.
en.DossierTexte=One folder per company, with its Excel file (orders, status, deliveries, payments) and its drawings. They stay readable even without UsiFlow. Tip: a 2nd drive (D:) or a synced folder. Can be changed later in Settings → Backup.
ar.DossierTexte=مجلد لكل شركة، فيه ملف Excel (الطلبيات، الحالة، التسليم، الدفع) والمخططات. تبقى مقروءة حتى بدون UsiFlow. نصيحة: قرص ثانٍ (D:) أو مجلد متزامن. يمكن تغييره لاحقاً في الإعدادات ← النسخ الاحتياطي.

[Tasks]
Name: "bureau"; Description: "{cm:Raccourci}"
Name: "parefeu"; Description: "{cm:Pare}"; Check: IsAdminInstallMode

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\UsiFlow"; Filename: "{app}\usiflow.exe"
Name: "{autodesktop}\UsiFlow"; Filename: "{app}\usiflow.exe"; Tasks: bureau

[Run]
; Règle de pare-feu pour le Serveur local. Tous les profils : le Wi-Fi d'atelier est souvent classé « Public » par Windows.
; Les données restent protégées par l'appairage (code à usage unique) et le jeton de chaque appareil.
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""UsiFlow Serveur"""; Flags: runhidden; Tasks: parefeu
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""UsiFlow Serveur"" dir=in action=allow protocol=TCP localport=8742 profile=any"; Flags: runhidden; Tasks: parefeu
; Recherche automatique du Serveur par les téléphones (UDP 8743).
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""UsiFlow Recherche"""; Flags: runhidden; Tasks: parefeu
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""UsiFlow Recherche"" dir=in action=allow protocol=UDP localport=8743 profile=any"; Flags: runhidden; Tasks: parefeu
Filename: "{app}\usiflow.exe"; Description: "{cm:Lancer}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""UsiFlow Serveur"""; Flags: runhidden; RunOnceId: "SupprimerPareFeu"
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""UsiFlow Recherche"""; Flags: runhidden; RunOnceId: "SupprimerPareFeuRecherche"

; Les données (base de l'atelier) sont dans le dossier de l'utilisateur
; (%APPDATA%\...\usiflow) et ne sont PAS supprimées à la désinstallation.

[UninstallDelete]
Type: files; Name: "{app}\dossier-export.txt"

[Code]
var
  DossierPage: TInputDirWizardPage;

procedure InitializeWizard;
begin
  DossierPage := CreateInputDirPage(wpSelectDir, CustomMessage('DossierTitre'), CustomMessage('DossierSous'),
    CustomMessage('DossierTexte'), False, 'UsiFlow Donnees');
  DossierPage.Add('');
  DossierPage.Values[0] := GetPreviousData('DossierExport', ExpandConstant('{userdocs}\UsiFlow Donnees'));
end;

procedure RegisterPreviousData(PreviousDataKey: Integer);
begin
  SetPreviousData(PreviousDataKey, 'DossierExport', DossierPage.Values[0]);
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Lignes: TArrayOfString;
begin
  if CurStep = ssPostInstall then
  begin
    ForceDirectories(DossierPage.Values[0]);
    SetArrayLength(Lignes, 1);
    Lignes[0] := DossierPage.Values[0];
    // Lu par UsiFlow au démarrage (Paramètres → Sauvegarde peut le changer ensuite).
    SaveStringsToUTF8File(ExpandConstant('{app}\dossier-export.txt'), Lignes, False);
  end;
end;

