// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'UsiFlow';

  @override
  String get actionEnregistrer => 'Save';

  @override
  String get actionAnnuler => 'Cancel';

  @override
  String get actionFermer => 'Close';

  @override
  String get actionModifier => 'Edit';

  @override
  String get actionSupprimer => 'Delete';

  @override
  String get actionArchiver => 'Archive';

  @override
  String get actionReactiver => 'Reactivate';

  @override
  String get actionAjouter => '+ Add';

  @override
  String get actionContinuer => 'Continue';

  @override
  String get actionRetour => 'Back';

  @override
  String get actionReessayer => 'Retry';

  @override
  String get actionConfirmer => 'Confirm';

  @override
  String get actionAnnulerToast => 'Undo';

  @override
  String get champObligatoire => 'Required field';

  @override
  String get marqueObligatoire => '* required';

  @override
  String get optionnel => 'optional';

  @override
  String get oui => 'Yes';

  @override
  String get non => 'No';

  @override
  String get jamais => 'Never';

  @override
  String get langue => 'Language';

  @override
  String get langueFr => 'Français';

  @override
  String get langueAr => 'العربية';

  @override
  String get langueEn => 'English';

  @override
  String erreurInattendue(String detail) {
    return 'An error occurred: $detail';
  }

  @override
  String get santeOnglet => 'Health and support';

  @override
  String get santeTitre => 'Health check';

  @override
  String get santeAide =>
      'Runs at every start. UsiFlow warns you here and at the top of the screen before a problem stops your work.';

  @override
  String get santeRefaire => 'Check now';

  @override
  String get santeEnCours => 'Checking…';

  @override
  String get santeBase => 'Database';

  @override
  String get santeBaseOk => 'Intact';

  @override
  String get santeBaseInconnue => 'Not checked yet. Try again in a moment.';

  @override
  String get santeBaseKo =>
      'The database is damaged. Stop entering data, then restore the last backup in Settings → Backup on the Server PC.';

  @override
  String get santeBaseKoClient =>
      'The data on this device is damaged. Stop entering data on this device and tell the manager. The Server PC is not affected.';

  @override
  String get santeBaseKoCourt => 'Database damaged';

  @override
  String get santeEspace => 'Free disk space';

  @override
  String santeEspaceLibre(String taille) {
    return '$taille free';
  }

  @override
  String get santeEspaceInconnu => 'Unknown on this device';

  @override
  String santeEspaceFaible(String taille) {
    return 'Only $taille left on the disk. Delete files you do not need: without space, UsiFlow can no longer save or back up.';
  }

  @override
  String get santeEspaceCourt => 'Disk almost full';

  @override
  String get santeSauvegarde => 'Last backup';

  @override
  String get santeSauvegardeAucune =>
      'None yet. The first one runs by itself, one minute after start.';

  @override
  String get rapportTitre => 'Error report';

  @override
  String get rapportBouton => 'Send an error report';

  @override
  String get rapportCarteAide =>
      'A problem in UsiFlow? This button gathers the technical details in one file to send to your support.';

  @override
  String get rapportDescription => 'What happened?';

  @override
  String get rapportConfidentialite =>
      'The file contains no client name, price, drawing, licence key or password. It contains the text you write above. Nothing is sent without you.';

  @override
  String get rapportVoir => 'See the content';

  @override
  String get rapportCreer => 'Create the file';

  @override
  String get rapportPartager => 'Share the file';

  @override
  String rapportPret(String nom) {
    return 'File ready: $nom. Attach it to your message to support (WhatsApp or email).';
  }

  @override
  String get rapportOuvrirDossier => 'Open the folder';

  @override
  String rapportEchec(String detail) {
    return 'The file could not be created: $detail';
  }

  @override
  String get secoursTitre => 'UsiFlow cannot open its data';

  @override
  String get secoursEndommagee =>
      'The database is damaged (power cut, failing disk…). Your backups are stored separately: choose the most recent one.';

  @override
  String get secoursEndommageeClient =>
      'The data on this device is damaged. Work already sent to the Server PC is not lost. Create a report and contact your support.';

  @override
  String get secoursAutre =>
      'Close UsiFlow and open it again. If the message comes back, create a report and contact your support. Do not delete anything.';

  @override
  String secoursAucuneCopie(String dossier) {
    return 'No backup found in: $dossier';
  }

  @override
  String get secoursAutreDossier => 'Look in another folder';

  @override
  String get secoursPerte =>
      'Anything entered after this copy must be redone, except what phones and other PCs can give back. The current database is kept aside.';

  @override
  String get chargement => 'Loading…';

  @override
  String get modeTitre => 'How will this device be used?';

  @override
  String get modeSousTitre =>
      'You choose this once. It can be changed later in Settings → Devices.';

  @override
  String get modeServeur => 'Server (main PC)';

  @override
  String get modeServeurDesc =>
      'Holds the database, drawings and licence. Only one Server per workshop; other devices connect to it over the local network, no internet needed.';

  @override
  String get modePosteClient => 'Client workstation (another office PC)';

  @override
  String get modePosteClientDesc =>
      'Connects to the Server. Keeps working offline with a local copy and sends actions when the network is back.';

  @override
  String get modeTelephone => 'Workshop phone / tablet';

  @override
  String get modeTelephoneDesc =>
      'For operators: PIN login, large buttons, works offline.';

  @override
  String get modeUnSeulServeur =>
      'Note: only one Server per workshop. If one already exists, choose “Client workstation”.';

  @override
  String get assistantTitre => 'First Server start-up';

  @override
  String get assistantSousTitre =>
      'Two pieces of information are enough to start. Machines, operators and clients are added later in Settings.';

  @override
  String get assistantAtelier => 'Your workshop';

  @override
  String get nomAtelier => 'Workshop name';

  @override
  String get assistantResponsable => 'Manager account (administrator)';

  @override
  String get assistantCreer => 'Create and open UsiFlow';

  @override
  String get nom => 'Name';

  @override
  String get nomComplet => 'Full name';

  @override
  String get identifiant => 'Username (PC login)';

  @override
  String get motDePasse => 'Password';

  @override
  String get motDePasseConfirmation => 'Confirm password';

  @override
  String get motDePasseConserver => 'Leave empty to keep it';

  @override
  String pin(int longueur) {
    return 'Phone PIN ($longueur digits)';
  }

  @override
  String get fonction => 'Job title (free text)';

  @override
  String get roles => 'Roles';

  @override
  String get fichePapierDefaut => 'Paper sheet by default';

  @override
  String get fichePapierDefautAide =>
      'Opens the job-sheet printout on each assignment. Does not prevent printing for others.';

  @override
  String erreurMotDePasseCourt(int min) {
    return 'At least $min characters.';
  }

  @override
  String get erreurMotsDePasseDifferents => 'The two passwords differ.';

  @override
  String erreurPin(int longueur) {
    return 'The PIN must be exactly $longueur digits.';
  }

  @override
  String get erreurIdentifiantPris => 'This username is already taken.';

  @override
  String get erreurAucunAcces =>
      'A password (PC) or a PIN (phone) is needed. Only a worker without a phone can do without.';

  @override
  String get erreurMotDePasseSansIdentifiant =>
      'A PC password needs a username.';

  @override
  String get erreurAucunRole => 'Choose at least one role.';

  @override
  String get connexionServeurTitre => 'Connect to the Server';

  @override
  String get connexionServeurSousTitre =>
      'The Server is the main workshop PC. It must be on and on the same network (Wi-Fi or cable).';

  @override
  String get adresseServeur => 'Server IP address';

  @override
  String get adresseServeurExemple => 'e.g. 192.168.1.10';

  @override
  String get port => 'Port';

  @override
  String get nomAppareil => 'Name of this device';

  @override
  String get nomAppareilExemple => 'e.g. Phone Lathe CN 1';

  @override
  String get codeAppairage => 'Pairing code';

  @override
  String get codeAppairageAide =>
      'Shown on the Server: Settings → Devices → Pair a device.';

  @override
  String get testerConnexion => 'Test connection';

  @override
  String serveurTrouve(String atelier) {
    return 'Server found: $atelier';
  }

  @override
  String get serveurInjoignable =>
      'Server unreachable. Check the address, the Wi-Fi and that UsiFlow is open on the Server.';

  @override
  String versionIncompatible(String serveur, String local) {
    return 'Different versions: update UsiFlow on this device (Server: $serveur, device: $local).';
  }

  @override
  String get appairer => 'Pair and sync';

  @override
  String get codeInvalide =>
      'Invalid or expired pairing code. Generate a new one on the Server.';

  @override
  String get appareilDesactive => 'This device was disabled by the manager.';

  @override
  String get synchronisationEnCours => 'Syncing…';

  @override
  String synchronisationReussie(int lignes) {
    return '$lignes items received from the Server.';
  }

  @override
  String get connexionTitre => 'Sign in';

  @override
  String get seConnecter => 'Sign in';

  @override
  String get erreurIdentifiants => 'Incorrect username or password.';

  @override
  String erreurVerrouille(int minutes) {
    return 'Too many attempts. Try again in $minutes min or ask the manager.';
  }

  @override
  String get erreurCompteArchive => 'This account is archived.';

  @override
  String erreurPinIncorrect(int restants) {
    return 'Wrong PIN. $restants attempt(s) left.';
  }

  @override
  String get quiEtesVous => 'Who are you?';

  @override
  String get dernier => 'Last';

  @override
  String get codePin => 'PIN code';

  @override
  String get effacer => 'Clear';

  @override
  String get ok => 'OK';

  @override
  String get aucunUtilisateurPin =>
      'No user has a PIN yet. The manager adds it in Settings → Users.';

  @override
  String get changerUtilisateur => 'Switch user';

  @override
  String get deconnexion => 'Sign out';

  @override
  String get rechercher => 'Search: no., part, delivery, company…';

  @override
  String get rechercheAucun => 'No results.';

  @override
  String get rechercheAide =>
      'Enter or click: go to the part · ⓘ: open its sheet';

  @override
  String get nouvelleCommande => 'New order';

  @override
  String serveurActif(int appareils) {
    return 'Server running · $appareils paired device(s)';
  }

  @override
  String get posteConnecte => 'Connected to the Server';

  @override
  String get horsLigne => 'Offline';

  @override
  String actionsEnAttente(int n) {
    return '$n action(s) waiting to be sent';
  }

  @override
  String get toutEstEnvoye => 'Everything is sent';

  @override
  String get sauvegardeNonConfiguree => 'Backup: to be set up';

  @override
  String get moduleAVenirTitre => 'Module under construction';

  @override
  String get moduleAVenir =>
      'This screen comes in the next build phase. The database is already prepared for it.';

  @override
  String get accesRefuse => 'You do not have access to this screen.';

  @override
  String get navTodo => 'To do now';

  @override
  String get sousTitreTodo => 'What needs action now';

  @override
  String get navSuivi => 'Parts tracking';

  @override
  String get sousTitreSuivi => 'All active parts, by stage';

  @override
  String get navCommandes => 'Orders';

  @override
  String get sousTitreCommandes => 'Company first, then the part';

  @override
  String get navAffectation => 'Assignment';

  @override
  String get sousTitreAffectation => 'Drag a part onto a machine';

  @override
  String get navSaisie => 'Job-sheet entry';

  @override
  String get sousTitreSaisie =>
      'Start, stop or enter the time of an operator without a phone';

  @override
  String get navAchats => 'Purchasing';

  @override
  String get sousTitreAchats => 'Materials to buy, part by part';

  @override
  String get navControle => 'Inspection';

  @override
  String get sousTitreControle => 'Finished parts, oldest and urgent first';

  @override
  String get navTarification => 'Pricing';

  @override
  String get sousTitreTarification =>
      'Accepted parts: calculate, then set the price';

  @override
  String get navLivraison => 'Delivery & payment';

  @override
  String get sousTitreLivraison =>
      'Delivery notes per client, then full or partial payments';

  @override
  String get navArchive => 'Archive';

  @override
  String get sousTitreArchive => 'Delivered and paid parts';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get sousTitreNotifications => 'Rejected parts to reassign, and alerts';

  @override
  String get navParametres => 'Settings';

  @override
  String get sousTitreParametres =>
      'Everything is editable, nothing is hard-coded';

  @override
  String get tuileAAffecter => 'To assign';

  @override
  String get tuileAideAAffecter => 'Ready, no machine';

  @override
  String get tuileRejetees => 'Rejected';

  @override
  String get tuileAideRejetees => 'Back from inspection';

  @override
  String get tuileEnRetard => 'Late';

  @override
  String get tuileAideEnRetard => 'Due date passed';

  @override
  String get tuileTempsAVerifier => 'Times to check';

  @override
  String get tuileAideTempsAVerifier => 'Not entered or outside hours';

  @override
  String get tuileMatiereNonAchetee => 'Material not bought';

  @override
  String get tuileAideMatiereNonAchetee => 'Waiting for Purchasing';

  @override
  String get tuileFichesNonRendues => 'Sheets not returned';

  @override
  String get tuileAideFichesNonRendues => 'Printed, not entered yet';

  @override
  String get machines => 'Machines';

  @override
  String get aucuneMachine =>
      'No machines yet. Add them in Settings → Machines.';

  @override
  String get machineActive => 'In service';

  @override
  String get machineEnPanne => 'Broken down';

  @override
  String bienvenue(String nom) {
    return 'Hello $nom';
  }

  @override
  String get etapeCommande => 'Order';

  @override
  String get etapeIngenieur => 'Preparation';

  @override
  String get etapeAchats => 'Material purchasing';

  @override
  String get etapeFabrication => 'Manufacturing';

  @override
  String get etapeControle => 'Inspection';

  @override
  String get etapeTarification => 'Pricing';

  @override
  String get etapeLivraison => 'Delivery';

  @override
  String get etapePaiement => 'Payment';

  @override
  String get etapeArchive => 'Archive';

  @override
  String get roleResponsable => 'Manager';

  @override
  String get roleIngenieur => 'Engineer / Methods';

  @override
  String get roleAchats => 'Purchasing';

  @override
  String get roleOuvrier => 'Operator';

  @override
  String get roleControle => 'Quality inspection';

  @override
  String get roleFacturation => 'Pricing / Invoicing';

  @override
  String get roleLivraison => 'Delivery';

  @override
  String get droitAdmin => 'All rights (administrator)';

  @override
  String get droitVoirPrix => 'See prices';

  @override
  String get droitVoirClients => 'See clients';

  @override
  String get droitAffecter => 'Assign';

  @override
  String get droitRetourArriere => 'Step back';

  @override
  String get droitParametres => 'Settings';

  @override
  String get motifPanne => 'Breakdown';

  @override
  String get motifManqueMatiere => 'Material shortage';

  @override
  String get motifReglage => 'Setup';

  @override
  String get motifAttenteControle => 'Waiting for inspection';

  @override
  String get motifPause => 'Break';

  @override
  String get motifCoupure => 'Power cut';

  @override
  String get motifCoteHorsTolerance => 'Dimension out of tolerance';

  @override
  String get motifEtatSurface => 'Surface finish';

  @override
  String get motifConfirmeParErreur => 'Confirmed by mistake';

  @override
  String get motifErreurSaisie => 'Entry error';

  @override
  String get motifDemandeClient => 'Client request';

  @override
  String get motifAutre => 'Other';

  @override
  String get prioriteUrgente => 'Urgent';

  @override
  String get prioriteNormale => 'Normal';

  @override
  String get prioriteBasse => 'Low';

  @override
  String get ongletUtilisateurs => 'Users';

  @override
  String get ongletRoles => 'Roles';

  @override
  String get ongletAppareils => 'Devices';

  @override
  String get ongletMachines => 'Machines';

  @override
  String get ongletEtapes => 'Stages';

  @override
  String get ongletMotifs => 'Reasons';

  @override
  String get ongletTarification => 'Pricing';

  @override
  String get ongletNumerotation => 'Numbering';

  @override
  String get ongletEntreprise => 'Company';

  @override
  String get colNom => 'Name';

  @override
  String get colFonction => 'Job title';

  @override
  String get colRoles => 'Roles';

  @override
  String get colConnexion => 'Login';

  @override
  String get colEtat => 'Status';

  @override
  String get colType => 'Type';

  @override
  String get colDerniereSynchro => 'Last sync';

  @override
  String get etatActif => 'Active';

  @override
  String get etatArchive => 'Archived';

  @override
  String get etatDesactive => 'Disabled';

  @override
  String get connexionPc => 'PC';

  @override
  String get connexionPin => 'PIN';

  @override
  String get afficherArchives => 'Show archived';

  @override
  String get nouvelUtilisateur => 'New user';

  @override
  String get modifierUtilisateur => 'Edit user';

  @override
  String get regleSuppression =>
      'A user without history is deleted; with history they are archived (their parts and times keep their name).';

  @override
  String get dernierAdmin =>
      'Not possible: this is the last active manager. Give the Manager role to someone else first.';

  @override
  String get pasSoiMeme => 'You cannot archive or delete your own account.';

  @override
  String utilisateurEnregistre(String nom) {
    return 'User saved: $nom';
  }

  @override
  String utilisateurSupprime(String nom) {
    return 'User deleted: $nom';
  }

  @override
  String utilisateurArchive(String nom) {
    return 'User archived: $nom';
  }

  @override
  String utilisateurReactive(String nom) {
    return 'User reactivated: $nom';
  }

  @override
  String get aucunUtilisateur => 'No users.';

  @override
  String get rolesAide =>
      'The 7 base roles are editable templates. The job title is free text; rights come from the role.';

  @override
  String get nouveauRole => 'New role';

  @override
  String get creerRole => '+ Create role';

  @override
  String get nomRole => 'Role name';

  @override
  String get rolePersonnalise => 'custom';

  @override
  String get roleSysteme =>
      'All rights, not editable (the manager must always be able to manage everything).';

  @override
  String get etapesVisibles => 'See stages';

  @override
  String get etapesConfirmables => 'Confirm stages';

  @override
  String get droitsGlobaux => 'Rights';

  @override
  String roleUtilisePar(int n) {
    return 'Used by $n user(s)';
  }

  @override
  String get roleEnregistre => 'Role saved';

  @override
  String get roleSupprime => 'Role deleted';

  @override
  String get roleArchive => 'Role archived (still linked to history)';

  @override
  String get roleUtiliseImpossible =>
      'This role is still assigned to active users.';

  @override
  String get appairerAppareil => 'Pair a device';

  @override
  String codeAffiche(String code, int minutes) {
    return 'Code: $code · valid $minutes min';
  }

  @override
  String get codeAppairageExplication =>
      'On the phone or client PC, choose its mode then enter the address and this code.';

  @override
  String get adresseCeServeur => 'This Server’s address';

  @override
  String get aucunAppareil => 'No paired device.';

  @override
  String get typeTelephone => 'Phone';

  @override
  String get typePosteClient => 'Client workstation';

  @override
  String get typePosteAdmin => 'Admin workstation';

  @override
  String get typeServeur => 'Server';

  @override
  String get desactiverAppareil => 'Disable';

  @override
  String get activerAppareil => 'Enable';

  @override
  String get appareilDesactiveOk => 'Device disabled: it can no longer sync.';

  @override
  String get modificationSurServeur =>
      'Read-only on this workstation: changes are made on the Server. Sending from client workstations comes with the full sync module.';

  @override
  String get synchroniserMaintenant => 'Sync now';

  @override
  String get pieceSuivante => 'NEXT PART';

  @override
  String get aucunePiece => 'No parts in your queue right now.';

  @override
  String get aucunePieceAide =>
      'The manager assigns the parts. They will appear here at the next sync.';

  @override
  String get scannerFiche => 'Scan a job card';

  @override
  String get connecteAuPc => 'Connected to the PC';

  @override
  String get actionDesactiver => 'Disable';

  @override
  String get actionFusionner => 'Merge into…';

  @override
  String get actionRenommer => 'Rename';

  @override
  String get monter => 'Move up';

  @override
  String get descendre => 'Move down';

  @override
  String get libelle => 'Label';

  @override
  String get telephone => 'Phone';

  @override
  String get email => 'Email';

  @override
  String get adresse => 'Address';

  @override
  String get erreurNombre => 'Invalid number';

  @override
  String get erreurValeurNegative => 'The value cannot be negative';

  @override
  String get ongletClients => 'Clients';

  @override
  String get modificationPartielleSurPoste =>
      'On this workstation you can edit Machines, Clients, Steps and Reasons. Users, Roles and Devices are edited on the Server.';

  @override
  String get nouvelleMachine => 'New machine';

  @override
  String get modifierMachine => 'Edit machine';

  @override
  String get aideMachines =>
      'Each machine has its qualified operators: only they can be assigned to it. A machine already used is archived, never erased.';

  @override
  String get nomMachine => 'Machine name';

  @override
  String get nomMachineAide => 'As operators call it (e.g. CNC lathe 1)';

  @override
  String get typeMachine => 'Type';

  @override
  String get typeMachineAide => 'Pick one or type your own';

  @override
  String get typesMachineSuggeres =>
      'CNC lathe|Manual lathe|Machining centre|CNC milling machine|Manual milling machine|Grinder|Drill press|EDM';

  @override
  String get commandeNumerique => 'CNC control';

  @override
  String get commandeNumeriqueAide =>
      'E.g. Fanuc 0i-TF. Empty = manual machine';

  @override
  String get tauxHoraire => 'Hourly rate';

  @override
  String get tauxHoraireAide => 'Used to compute prices. No default value.';

  @override
  String get tauxNonSaisi => 'Rate not set';

  @override
  String tauxParHeure(String taux) {
    return '$taux DA/h';
  }

  @override
  String get ouvriersMachine => 'Qualified operators';

  @override
  String get ouvriersMachineAide => 'Operators who can work on this machine.';

  @override
  String get aucunOuvrierMachine => 'No qualified operator';

  @override
  String get declarerPanne => 'Mark as broken down';

  @override
  String get remettreEnService => 'Back in service';

  @override
  String machineEnregistree(String nom) {
    return 'Machine “$nom” saved';
  }

  @override
  String machineDeclareeEnPanne(String nom) {
    return '“$nom” marked as broken down';
  }

  @override
  String machineRemiseEnService(String nom) {
    return '“$nom” back in service';
  }

  @override
  String machineSupprimee(String nom) {
    return 'Machine “$nom” deleted (never used)';
  }

  @override
  String machineArchivee(String nom) {
    return 'Machine “$nom” archived (history kept)';
  }

  @override
  String get erreurMachineNomPris => 'A machine already has this name';

  @override
  String get machinesOuvrier => 'This operator’s machines';

  @override
  String get machinesOuvrierAide =>
      'Tick the machines this person can work on.';

  @override
  String get machinesOuvrierAucune =>
      'No machines: add them in the Machines tab.';

  @override
  String get nouveauClient => 'New client';

  @override
  String get modifierClient => 'Edit client';

  @override
  String get aideClients =>
      'Tax details are optional. A client with orders is archived, never erased. Duplicates (“X Ltd” and “X”): use Merge.';

  @override
  String get aucunClient => 'No clients.';

  @override
  String get rechercherClient => 'Company, phone, tax ID…';

  @override
  String get societe => 'Company';

  @override
  String get margePropre => 'Client-specific margin';

  @override
  String get margePropreAide => 'Empty = pricing method margin';

  @override
  String margeClient(String pct) {
    return 'Margin $pct %';
  }

  @override
  String get infosFiscales => 'Tax details';

  @override
  String get infosFiscalesAide =>
      'Optional: only needed for official invoices.';

  @override
  String get articleImposition => 'Tax article (AI)';

  @override
  String get contacts => 'Contacts';

  @override
  String get ajouterContact => 'Add contact';

  @override
  String get aucunContact => 'No contact (optional).';

  @override
  String nombreCommandes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n orders',
      one: '1 order',
      zero: 'No orders',
    );
    return '$_temp0';
  }

  @override
  String clientEnregistre(String nom) {
    return 'Client “$nom” saved';
  }

  @override
  String clientSupprime(String nom) {
    return 'Client “$nom” deleted (no documents)';
  }

  @override
  String clientArchive(String nom) {
    return 'Client “$nom” archived (documents kept)';
  }

  @override
  String get erreurClientDoublon =>
      'This client already exists (same name). Edit it or use Merge.';

  @override
  String get erreurFusionIdentique => 'Pick another client';

  @override
  String fusionnerTitre(String nom) {
    return 'Merge “$nom” into…';
  }

  @override
  String get fusionnerAide =>
      'Its orders, contacts, parts and payments move to the chosen client. It leaves the lists but stays in the history.';

  @override
  String clientsFusionnes(String source, String cible) {
    return '“$source” merged into “$cible”';
  }

  @override
  String get aideEtapes =>
      'Rename, reorder or stop using a step to fit your workshop. Order, Production and Inspection are locked. Optional step = can be skipped for a part.';

  @override
  String get etapeVerrouillee => 'Locked step: always used and required';

  @override
  String get etapeUtilisee => 'Used';

  @override
  String get etapeObligatoire => 'Required';

  @override
  String get renommerEtape => 'Rename step';

  @override
  String get renommerEtapeAide =>
      'Leave empty to restore the original translated name.';

  @override
  String get erreurEtapeVerrouillee => 'This step is locked';

  @override
  String get erreurOrdreEtapes =>
      'Not allowed: Order stays first, Archive last, Production before Inspection.';

  @override
  String get aideMotifs =>
      'These lists are offered to operators (pause), inspectors (reject), step-back and cancellation. A disabled reason is no longer offered but stays in the history.';

  @override
  String get typeMotifPause => 'Pause';

  @override
  String get typeMotifRejet => 'Reject';

  @override
  String get typeMotifRetour => 'Step back';

  @override
  String get typeMotifAnnulation => 'Cancellation';

  @override
  String get nouveauMotif => 'New reason…';

  @override
  String get aucunMotif => 'No reason in this list.';

  @override
  String get motifDesactive => 'Disabled: no longer offered';

  @override
  String get renommerMotif => 'Rename reason';

  @override
  String get renommerMotifAide =>
      'Leave empty to restore the original translated label.';

  @override
  String get erreurMotifDoublon => 'This reason already exists';

  @override
  String get badgeMetier => 'Your job in UsiFlow (from your roles)';

  @override
  String get navPreparation => 'Preparation';

  @override
  String get sousTitrePreparation =>
      'Routing, blank and material for each part';

  @override
  String get erreurEtapeIntrouvable => 'Step not found';

  @override
  String get erreurDejaDerniere => 'The part is already at the last step';

  @override
  String get erreurDejaPremiere => 'The part is already at the first step';

  @override
  String get erreurMotifObligatoire => 'A reason is required';

  @override
  String get erreurQuantite => 'Invalid quantity';

  @override
  String get erreurAchatObligatoire =>
      'Enter the purchased material quantity first';

  @override
  String get erreurFabricationNonTerminee =>
      'Not all operations are finished (on PC: “Skip without time”)';

  @override
  String get erreurPrixObligatoire => 'Set the price first';

  @override
  String get erreurMachineEnPanne => 'This machine is broken down';

  @override
  String get erreurOuvrierNonHabilite =>
      'This operator is not qualified on this machine';

  @override
  String get erreurAffectationTerminee =>
      'This job is already finished or removed';

  @override
  String get erreurPasEnCours => 'This job is not in progress';

  @override
  String get erreurDejaEnCours => 'This job is already in progress';

  @override
  String get erreurLivraisonServeurSeul =>
      'Delivery notes are created on the Server (single numbering)';

  @override
  String get erreurRienALivrer => 'No quantity to deliver';

  @override
  String get erreurHeures => 'End time must be after start time';

  @override
  String get erreurCommandeSansClient => 'Choose the client';

  @override
  String get erreurCommandeSansLigne => 'Add at least one part';

  @override
  String get erreurDelai => 'The due date cannot be before the order date';

  @override
  String get erreurDelaiManquant => 'Choose the due date';

  @override
  String get erreurMatiereNomPris => 'A material already has this name';

  @override
  String get erreurNumeroDescendant =>
      'The number must be greater than the last one used (numbers are never reused)';

  @override
  String get motifObligatoireAide =>
      'Pick a reason or type it: it stays in the history.';

  @override
  String get precision => 'Details';

  @override
  String get retourArriere => 'Step back';

  @override
  String get retourFait => 'Part sent back to the previous step';

  @override
  String get matiereClientCourt => 'Client material';

  @override
  String get tempsNonSaisi => 'Time not entered';

  @override
  String get quantite => 'Quantity';

  @override
  String get quantiteFaite => 'Quantity made';

  @override
  String get quantiteAcceptee => 'Accepted';

  @override
  String get quantiteLivree => 'Delivered';

  @override
  String get delai => 'Due date';

  @override
  String get reference => 'Reference';

  @override
  String get brut => 'Blank';

  @override
  String get brutAide => 'E.g. Round Ø40 × 120, 42CrMo4';

  @override
  String get tempsReel => 'Actual time';

  @override
  String minutes(String m) {
    return '$m min';
  }

  @override
  String get historique => 'History';

  @override
  String get systeme => 'System';

  @override
  String get numero => 'No.';

  @override
  String get colonneEtape => 'Step';

  @override
  String get designation => 'Description';

  @override
  String get prioriteLibelle => 'Priority';

  @override
  String get rechercherPiece => 'No., part, client…';

  @override
  String pieceAvancee(String numero) {
    return '$numero → next step';
  }

  @override
  String get etapeSuivante => 'Next step';

  @override
  String get aucunePieceEtape => 'No parts at this step.';

  @override
  String get aucunePieceActive =>
      'No parts in progress. Create an order to start.';

  @override
  String get valider => 'Confirm';

  @override
  String get enregistre => 'Saved';

  @override
  String get aucune => 'None';

  @override
  String get indifferent => 'Any';

  @override
  String get actionPreparation => 'Routing prepared';

  @override
  String get actionAffectation => 'Assigned to a machine';

  @override
  String get actionAffectationRetouche => 'Assigned for rework';

  @override
  String get actionFinPointage => 'Job finished (clocking)';

  @override
  String get actionControleConforme => 'Inspection passed';

  @override
  String get actionControleRejet => 'Inspection: rejected';

  @override
  String get actionLivraison => 'Delivered (delivery note)';

  @override
  String get rechercherCommande => 'No., customer, PO, part…';

  @override
  String get aucuneCommande => 'No orders. Click “New order”.';

  @override
  String get numeroProvisoire => 'Provisional no.';

  @override
  String nombrePieces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n parts',
      one: '1 part',
      zero: 'no parts',
    );
    return '$_temp0';
  }

  @override
  String get commandeTerminee => 'Completed';

  @override
  String commandeValidee(String numero) {
    return 'Order $numero confirmed';
  }

  @override
  String validerCommande(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Confirm $n parts',
      one: 'Confirm 1 part',
    );
    return '$_temp0';
  }

  @override
  String get commandeCreee => 'Order created';

  @override
  String get contact => 'Contact';

  @override
  String get matiereClient => 'Material supplied by client';

  @override
  String get matiereClientAide => 'The Purchasing step will be skipped';

  @override
  String get etapeSociete => '1. Company';

  @override
  String get etapePieces => '2. Parts';

  @override
  String get ajouterPiece => 'Add a part';

  @override
  String get creerCommande => 'Create order';

  @override
  String get suggestionsClient =>
      'Parts already made for this client are suggested';

  @override
  String get aidePreparation =>
      'Describe the operations in order (e.g. Turning, Milling) and the blank. The dispatcher will choose each operation’s machine.';

  @override
  String get gamme => 'Routing';

  @override
  String get gammeEnregistree => 'Routing saved';

  @override
  String get matiere => 'Material';

  @override
  String get operations => 'Operations';

  @override
  String get operationsAide =>
      'One line per operation. Empty = a single “Machining” operation.';

  @override
  String get operationExemple => 'E.g. Rough turning';

  @override
  String get ajouterOperation => 'Add an operation';

  @override
  String get operationTerminee => 'Finished';

  @override
  String get operationEnCours => 'In progress';

  @override
  String get operationParDefaut => 'Machining';

  @override
  String get aideAchats =>
      'Enter the quantity actually bought: it is used for the real cost.';

  @override
  String get aucunAchat => 'No material to buy.';

  @override
  String get matiereAchetee => 'Material bought';

  @override
  String get quantiteAchetee => 'Quantity bought';

  @override
  String get uniteKg => 'kg';

  @override
  String get uniteM => 'm';

  @override
  String get unitePiece => 'pc';

  @override
  String get fournisseur => 'Supplier';

  @override
  String get prixAchatTotal => 'Total price paid';

  @override
  String get prixAchatAide => 'Optional';

  @override
  String get aideControle =>
      '100 % or sample inspection. A rejected quantity sends the part back to Production for rework (reason required).';

  @override
  String get aucunControle => 'No parts to inspect.';

  @override
  String get controler => 'Inspect';

  @override
  String get controle100 => '100 %';

  @override
  String get controleEchantillon => 'Sample';

  @override
  String get quantiteControlee => 'Quantity inspected';

  @override
  String get quantiteRejetee => 'Quantity rejected';

  @override
  String get motifRejet => 'Reject reason';

  @override
  String get rejetRetourFabrication =>
      'The part will go back to Production and appear in Notifications for reassignment.';

  @override
  String get rejeter => 'Reject';

  @override
  String get controleConforme => 'Inspection saved: passed';

  @override
  String get controleRejete =>
      'Rejection saved: the part goes back to Production';

  @override
  String faiteAcceptee(int faite, int acceptee) {
    return 'Made: $faite · Accepted: $acceptee';
  }

  @override
  String get aideTarification =>
      'You decide the unit price. The actual clocked time is shown to help you.';

  @override
  String get fixerPrix => 'Set price';

  @override
  String get prixUnitaire => 'Unit price excl. tax (DA)';

  @override
  String get prixUnitaireDa => 'Price per part (DA)';

  @override
  String get prixUnitaireAide => 'Excluding tax';

  @override
  String get prixNonSaisi => 'Price not set';

  @override
  String get aucuneArchive => 'No archived parts.';

  @override
  String aAffecterTitre(int n) {
    return 'To assign ($n)';
  }

  @override
  String piecesRejetees(int n) {
    return 'Rejected parts to reassign ($n)';
  }

  @override
  String get rienAAffecter => 'Everything is assigned.';

  @override
  String get aucuneRejetee => 'No rejected parts.';

  @override
  String get rejetee => 'Rejected';

  @override
  String get affecter => 'Assign';

  @override
  String get affectationFaite => 'Part added to the machine queue';

  @override
  String get machine => 'Machine';

  @override
  String get ouvrier => 'Operator';

  @override
  String get enPremier => 'First';

  @override
  String get enPremierAide => 'Jumps the queue (urgent)';

  @override
  String get fileVide => 'Empty queue';

  @override
  String get enCours => 'In progress';

  @override
  String get enPause => 'Paused';

  @override
  String get enFile => 'Queued';

  @override
  String get retouche => 'Rework';

  @override
  String get retirerDeLaFile => 'Remove from queue';

  @override
  String get aideSaisie =>
      'For an operator without a phone (or phone off): start, pause or finish the job here, or copy the paper card with \"Start and end\". Time is credited to the operator.';

  @override
  String fichesASaisir(int n) {
    return 'Jobs on machines ($n)';
  }

  @override
  String get aucuneFiche => 'No queued jobs.';

  @override
  String get saisirFiche => 'Enter card';

  @override
  String get pointeSurTelephone => 'Clocked on phone';

  @override
  String get ficheSaisie => 'Card entered';

  @override
  String get debut => 'Start';

  @override
  String get fin => 'End';

  @override
  String get passerSansTemps => 'Skip without time';

  @override
  String get passerSansTempsAide =>
      'For a finished part whose time was not clocked: it goes to Inspection, flagged “time not entered”.';

  @override
  String get sansTempsAvertissement =>
      'This part’s actual time will be unknown: time reports and real cost will be wrong for it. This action is logged in the history.';

  @override
  String get jaiCompris => 'I understand';

  @override
  String get ongletALivrer => 'To deliver';

  @override
  String get ongletBons => 'Delivery notes';

  @override
  String get ongletAEncaisser => 'To collect';

  @override
  String get rienALivrer => 'Nothing to deliver for now.';

  @override
  String get blSurServeur =>
      'Delivery notes are created on the Server (single numbering). Here you can view them.';

  @override
  String disponibleSur(int dispo, int total) {
    return '$dispo ready / $total';
  }

  @override
  String get aLivrer => 'To deliver';

  @override
  String get recuPar => 'Received by';

  @override
  String get creerBl => 'Create delivery note';

  @override
  String blCree(String numero) {
    return 'Delivery note $numero created';
  }

  @override
  String get aucunBl => 'No delivery notes.';

  @override
  String get rienAEncaisser => 'Nothing to collect.';

  @override
  String get marquerPayee => 'Paid';

  @override
  String marqueePayee(String numero) {
    return '$numero paid → archived';
  }

  @override
  String ensuite(int n) {
    return 'NEXT ($n)';
  }

  @override
  String get pasCommence => 'Not started';

  @override
  String get debutBouton => 'START';

  @override
  String get repriseBouton => 'RESUME';

  @override
  String get pauseBouton => 'PAUSE';

  @override
  String get finBouton => 'END';

  @override
  String get pourquoiPause => 'Why the pause?';

  @override
  String get combienFaites => 'How many good parts?';

  @override
  String get travailTermine => 'Job finished';

  @override
  String get vueKanban => 'Kanban';

  @override
  String get vueTableau => 'Table';

  @override
  String get ongletMatieres => 'Materials';

  @override
  String get aideEntreprise =>
      'This information will appear on delivery notes and invoices. Everything is optional.';

  @override
  String get aideNumerotation =>
      'Numbers are given by the Server only. If you already had numbering (book, old software), enter the last number used this year: numbering continues after it. It can never go down.';

  @override
  String get serieCommandes => 'Orders';

  @override
  String get serieBl => 'Delivery notes';

  @override
  String get serieFactures => 'Invoices';

  @override
  String prochainNumero(String numero) {
    return 'Next: $numero';
  }

  @override
  String get prefixe => 'Prefix';

  @override
  String get reprendreNumerotation => 'Continue existing numbering';

  @override
  String get dernierNumeroUtilise => 'Last number used this year';

  @override
  String get dernierNumeroAide => 'E.g. 154 → the next will be 155';

  @override
  String get aideMatieres =>
      'Your material grades and their last known price (DA per kg or metre). No default price. A disabled material stays in the history.';

  @override
  String get nouvelleMatiere => 'New material';

  @override
  String get modifierMatiere => 'Edit material';

  @override
  String get aucuneMatiere => 'No materials.';

  @override
  String get nomMatiere => 'Grade';

  @override
  String get nomMatiereAide => 'E.g. 42CrMo4, C45, 304L stainless, AlMg3';

  @override
  String get forme => 'Shape';

  @override
  String get formeAide => 'E.g. round, flat, tube, hexagon';

  @override
  String get ficheSuiveuse => 'Job card';

  @override
  String get bonLivraison => 'Delivery note';

  @override
  String get date => 'Date';

  @override
  String get motifCode => 'Reason (code)';

  @override
  String get quantiteOk => 'Good qty';

  @override
  String get signature => 'Signature';

  @override
  String get ficheAideImpression =>
      'Fill in at every stop and at the end. Hand in to the office for entry before inspection.';

  @override
  String get client => 'Client';

  @override
  String get montant => 'Amount (DA)';

  @override
  String get totalHt => 'Total excl. tax';

  @override
  String get signatureAtelier => 'Workshop signature and stamp';

  @override
  String get signatureClient => 'Received by (name, signature)';

  @override
  String fichesImprimees(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards printed: enter them when returned',
      one: '1 card printed: enter it when returned',
    );
    return '$_temp0';
  }

  @override
  String erreurImpression(String detail) {
    return 'Printing failed: $detail';
  }

  @override
  String get imprimer => 'Print';

  @override
  String get imprimerFiche => 'Print card';

  @override
  String get imprimerFiles => 'Print this machine’s cards';

  @override
  String get imprimerToutes => 'Print all cards';

  @override
  String get ficheImprimee => 'Card printed, to enter';

  @override
  String get aideMethodeTarif =>
      'The final price is always decided by a person. If you enable the calculation, UsiFlow suggests a price from YOUR rates and YOUR purchases. Each change creates a new version: existing prices keep theirs.';

  @override
  String get proposerPrix => 'Suggest a calculated price';

  @override
  String get proposerPrixAide => 'Off = price entirely entered by hand';

  @override
  String get elementTemps => 'Machine time';

  @override
  String get elementTempsAide =>
      'Actual clocked time × each machine’s hourly rate (Settings → Machines)';

  @override
  String get elementMatiere => 'Material';

  @override
  String get elementMatiereAide => 'Prices paid entered in Purchasing';

  @override
  String get elementExterieur => 'External costs (subcontracting)';

  @override
  String get margeParDefaut => 'Default margin';

  @override
  String get margeParDefautAide =>
      'Empty = 0 %. A client’s own margin (Settings → Clients) replaces it.';

  @override
  String get formuleTarif =>
      'Suggested price per part = (Σ minutes ÷ 60 × rate DA/h + material DA + external DA) × (1 + margin %) ÷ quantity';

  @override
  String get aucuneMethodeTarif =>
      'No calculation method: the price is entered by hand (Settings → Pricing).';

  @override
  String margeLibelle(String pct) {
    return 'Margin $pct %';
  }

  @override
  String totalPieces(int n) {
    return 'Total ($n parts)';
  }

  @override
  String get prixPropose => 'Suggested price per part';

  @override
  String get manqueTaux =>
      'A machine used has no hourly rate: its time is not counted.';

  @override
  String get manqueTemps =>
      'Time not entered for this part: time cost is incomplete.';

  @override
  String get manquePrixMatiere =>
      'A purchase has no price: material cost is incomplete.';

  @override
  String get ongletSauvegarde => 'Backup';

  @override
  String get aideSauvegarde =>
      'The Server backs itself up once a day into this folder (a second disk is recommended). Also copy this folder to a USB stick regularly.';

  @override
  String get sauvegardeSurServeur => 'Backup is set up on the Server.';

  @override
  String get sauvegardeAncienne =>
      'No backup for more than 48 h: click “Back up now” and check the folder.';

  @override
  String derniereSauvegarde(String date) {
    return 'Last backup: $date';
  }

  @override
  String get dossierSauvegarde => 'Backup folder';

  @override
  String get dossierSauvegardeAide =>
      'E.g. D:\\UsiFlow-Backups (a disk other than Windows)';

  @override
  String get sauvegardesConservees => 'Number kept';

  @override
  String get sauvegarderMaintenant => 'Back up now';

  @override
  String sauvegardeFaite(String nom) {
    return 'Backup done: $nom';
  }

  @override
  String erreurSauvegarde(String detail) {
    return 'Backup failed: $detail';
  }

  @override
  String get aucuneSauvegarde => 'No backups yet.';

  @override
  String get restaurer => 'Restore';

  @override
  String restaurerTitre(String nom) {
    return 'Restore $nom?';
  }

  @override
  String get restaurerAvertissement =>
      'Everything done after this backup will be lost on the Server. The current database is kept alongside (“avant-restauration”). Numbers already issued will never be reused.';

  @override
  String get restaurationPrete => 'Restore ready';

  @override
  String get restaurationPreteAide =>
      'UsiFlow will close. Start it again: the backup will be restored before opening.';

  @override
  String get fermerUsiflow => 'Close UsiFlow';

  @override
  String get erreurIpVide =>
      'Enter the Server’s IP address (shown on the Server PC: Settings → Devices).';

  @override
  String get erreurIpInvalide =>
      'Invalid IP address: 4 numbers from 0 to 255 (e.g. 192.168.1.10). Copy the one shown on the Server PC.';

  @override
  String get erreurNomAppareilVide =>
      'Give this device a name (e.g. Lathe 1 phone).';

  @override
  String get erreurCodeSixChiffres =>
      'The pairing code has 6 digits (shown for 10 minutes on the Server PC).';

  @override
  String get adresseADistance => 'Remote (NetBird)';

  @override
  String get accesDistance => 'Remote access';

  @override
  String get accesDistanceInactif =>
      'For a phone outside the workshop (4G, other Wi-Fi): free NetBird private network.';

  @override
  String accesDistanceActif(String adresse) {
    return 'Active. Address for remote devices: $adresse';
  }

  @override
  String get commentFaire => 'How?';

  @override
  String get guideNetbirdIntro =>
      'NetBird creates an encrypted private network between this PC and remote phones, as if they were in the workshop. No port to open, works on 4G too.';

  @override
  String get guideNetbird1 =>
      'Create a free account at app.netbird.io (with Google or an email).';

  @override
  String get guideNetbird2 =>
      'On THIS Server PC: download NetBird from netbird.io/download, install it and sign in with that account. Let it start with Windows.';

  @override
  String get guideNetbird3 =>
      'On each remote phone: install “NetBird” from the Play Store and sign in with the same account (or invite the person from app.netbird.io → Users).';

  @override
  String get guideNetbird4 =>
      'Come back here: the “Remote” address (100.x.x.x) appears in green. On the phone, enter THIS address with the 6-digit code. It also works inside the workshop.';

  @override
  String get guideNetbird5 =>
      'NetBird must stay on, on both the PC and the phone. Otherwise the phone works offline and sends everything when back.';

  @override
  String get guideNetbirdNote =>
      'NetBird free plan: 5 users, 100 devices (NetBird’s published pricing, December 2026; check netbird.io/pricing). Only devices in your account can reach the Server.';

  @override
  String get adresseServeurDistanceAide =>
      'Outside the workshop: use the “Remote” address 100.x.x.x (NetBird).';

  @override
  String get motDePasseOublie => 'Forgot password?';

  @override
  String get recuperationTitre => 'Recover an administrator account';

  @override
  String get recuperationExplication =>
      'To prove you have access to this Server PC, UsiFlow wrote an 8-digit code into a file in its data folder. Open that file and type the code below (valid 15 min).';

  @override
  String get ouvrirDossier => 'Open folder';

  @override
  String get codeRecuperation => '8-digit code';

  @override
  String get verifier => 'Verify';

  @override
  String get recuperationChoisirCompte =>
      'Choose the administrator account and its new password.';

  @override
  String get nouveauMotDePasse => 'New password';

  @override
  String get confirmerMotDePasse => 'Confirm password';

  @override
  String get erreurCodeRecuperation => 'Wrong code.';

  @override
  String get erreurCodeExpire =>
      'Code expired or cancelled. A new code was written to the file.';

  @override
  String recuperationReussie(String identifiant) {
    return 'Password changed. Sign in with the username “$identifiant”.';
  }

  @override
  String get recuperationAucunAdmin =>
      'No active administrator found in the database.';

  @override
  String get recuperationPosteClient =>
      'The password is recovered on the Server PC.';

  @override
  String get ajouterPlan => 'Add drawing';

  @override
  String get voirPlan => 'View drawing';

  @override
  String get remplacerPlan => 'Replace (new revision)';

  @override
  String planIndice(String indice) {
    return 'Drawing · rev. $indice';
  }

  @override
  String planEnregistre(String indice) {
    return 'Drawing saved (rev. $indice).';
  }

  @override
  String get erreurFormatPlan =>
      'Unsupported format: PDF, image (JPG, PNG…) or CAD (DXF, DWG, STEP, IGES, STL, SolidWorks…).';

  @override
  String erreurPlanTropGros(int max) {
    return 'File too large (maximum $max MB).';
  }

  @override
  String get chargementPlan => 'Loading drawing…';

  @override
  String get erreurPlanServeur =>
      'Drawing unavailable: Server unreachable. Retry on the workshop Wi-Fi.';

  @override
  String get erreurPlanIntrouvable => 'Drawing file not found on this PC.';

  @override
  String get actionPlanAjoute => 'Drawing added';

  @override
  String get actionPlanRemplace => 'Drawing replaced (new revision)';

  @override
  String get scannerQr => 'Scan QR code';

  @override
  String get scannerQrServeur => 'Scan the Server QR code';

  @override
  String get scannerQrConsigne =>
      'Point at the QR shown on the Server PC: Settings → Devices → Pair a device.';

  @override
  String get scannerQrAide =>
      'Or scan this QR with the phone: address and code filled in automatically.';

  @override
  String get qrNonReconnu => 'This QR is not a UsiFlow pairing code.';

  @override
  String get qrLuSuite => 'Type the device name, then “Pair”.';

  @override
  String get rechercheServeur => 'Looking for the Server on the Wi-Fi…';

  @override
  String get aucunServeurTrouve =>
      'Server not found automatically: scan the QR or type the address.';

  @override
  String get serveursTrouves => 'Server found on the Wi-Fi:';

  @override
  String get rechercherANouveau => 'Search';

  @override
  String get pointAccesPc => 'PC hotspot (no router)';

  @override
  String get pointAccesInactif =>
      'No router? This PC can create the workshop Wi-Fi itself for the phones.';

  @override
  String pointAccesActif(String adresse) {
    return 'Active: phones on the PC’s Wi-Fi use $adresse.';
  }

  @override
  String get ouvrirReglagesWindows => 'Open Windows setting';

  @override
  String get guidePointAccesIntro =>
      'Windows can turn this PC into a Wi-Fi hotspot (“Mobile hotspot”): phones connect to it directly, without a router.';

  @override
  String get guidePointAcces1 =>
      'Click “Open Windows setting” (Settings → Network & Internet → Mobile hotspot).';

  @override
  String get guidePointAcces2 =>
      'Note the network name and password (“Edit” to change them), then turn the hotspot on.';

  @override
  String get guidePointAcces3 =>
      'On each phone: connect the Wi-Fi to this network.';

  @override
  String get guidePointAcces4 =>
      'In UsiFlow on the phone: the Server is found automatically (or scan the QR). Usual address: 192.168.137.1.';

  @override
  String get guidePointAccesNote =>
      'Limits: 8 devices by default (Windows), the PC needs a Wi-Fi adapter, shorter range than a router. Windows may require the PC to be on a network to turn the hotspot on.';

  @override
  String fichierCaoAjoute(String nom) {
    return 'CAD file attached: $nom';
  }

  @override
  String get fichierCaoSurPc =>
      'CAD file: open it on a PC (SolidWorks, AutoCAD, CAM software…).';

  @override
  String get ouvrirAvecLogiciel => 'Open with the PC software';

  @override
  String get fichiersJoints => 'Drawings and files';

  @override
  String get ajouterFichier => 'Add (PDF, photo, CAD)';

  @override
  String get actionFichierCaoAjoute => 'CAD file attached';

  @override
  String get exportExcelTitre => 'Excel export per company';

  @override
  String get exportExcelAide =>
      'One folder per company: its Excel file (orders, status, deliveries, payments) with linked drawings / CAD files. Updated daily, readable even without UsiFlow.';

  @override
  String get dossierExport => 'Excel data folder';

  @override
  String get exporterMaintenant => 'Export now';

  @override
  String get changerDossier => 'Change folder';

  @override
  String get exportJamais => 'Not exported yet.';

  @override
  String dernierExport(String date) {
    return 'Last export: $date';
  }

  @override
  String exportFait(int classeurs, int fichiers) {
    return 'Export done: $classeurs Excel file(s), $fichiers drawing(s) / file(s) copied.';
  }

  @override
  String exportFichiersOuverts(int n) {
    return '$n Excel file(s) open: close Excel and export again.';
  }

  @override
  String get navJournee => 'Day';

  @override
  String get sousTitreJournee =>
      'Worker presence and today\'s stops with their reasons.';

  @override
  String get jourPrecedent => 'Previous day';

  @override
  String get jourSuivant => 'Next day';

  @override
  String get aujourdhui => 'Today';

  @override
  String get presenceTitre => 'Presence';

  @override
  String presentsCompte(int n) {
    return '$n present';
  }

  @override
  String get aucunePresence => 'Nobody has started their day.';

  @override
  String presentDepuis(String heure) {
    return 'Present since $heure';
  }

  @override
  String get arretsDuJour => 'Today\'s stops';

  @override
  String totalArrets(String duree) {
    return 'Total $duree';
  }

  @override
  String get aucunArret => 'No stops that day.';

  @override
  String get parMotif => 'By reason';

  @override
  String get parOuvrier => 'By worker';

  @override
  String get parMachine => 'By machine';

  @override
  String get detailArrets => 'Detail';

  @override
  String get motifInconnu => 'Unknown reason';

  @override
  String get debutJournee => 'Start of day';

  @override
  String get finJournee => 'End of day';

  @override
  String get finJourneeQuestion => 'End your day?';

  @override
  String get bonneJournee => 'Have a good day!';

  @override
  String get aDemain => 'See you tomorrow!';

  @override
  String get erreurJourneeTravailEnCours =>
      'A job is running: press PAUSE or FIN first.';

  @override
  String get erreurJourneeDejaCommencee => 'Your day has already started.';

  @override
  String get erreurJourneePasCommencee => 'Your day has not started.';

  @override
  String get alertesDelaiTitre => 'Due-date alerts';

  @override
  String enRetardCompte(int n) {
    return '$n late';
  }

  @override
  String bientotCompte(int n) {
    return '$n due soon';
  }

  @override
  String bientotTitre(int n) {
    return 'Due within $n day(s)';
  }

  @override
  String nouvellePieceEnRetard(String piece) {
    return 'Late part: $piece';
  }

  @override
  String get joursAlerteDelai => 'Warn before due date (days)';

  @override
  String get joursAlerteDelaiAide => '0 = only when the due date is passed';

  @override
  String get enMarche => 'Running';

  @override
  String get machineLibre => 'Idle';

  @override
  String get travailCommence => 'Started!';

  @override
  String get glisserIci => 'Drop here to assign';

  @override
  String get prevenirClient => 'Notify client (WhatsApp)';

  @override
  String get modeleWhatsApp => 'WhatsApp message template';

  @override
  String get aucunTelephoneClient =>
      'No number saved for this client: type it (also add it in Settings → Clients).';

  @override
  String get numeroInvalide => 'Invalid number';

  @override
  String get message => 'Message';

  @override
  String get whatsAppAide =>
      'WhatsApp opens with the message ready: check it, then press Send.';

  @override
  String get ouvrirWhatsApp => 'Open WhatsApp';

  @override
  String get whatsAppIndisponible =>
      'Could not open WhatsApp or the browser on this device.';

  @override
  String get modeleWhatsAppDefaut =>
      'Hello [client],\nYour parts are ready:\n[pieces]\nYou can come and collect them.\n[atelier]';

  @override
  String get modeleWhatsAppAide =>
      'Empty = default message. Replaced fields: [client], [pieces], [atelier].';

  @override
  String get modeDemo => 'Demo mode';

  @override
  String get demoAide =>
      'Loads a fictitious workshop (clients, machines, workers, parts at every stage, time entries) to try everything without typing. DEMO-… numbers: your numbering is untouched.';

  @override
  String demoChargeeAide(String comptes, String pin) {
    return 'Demo data is present. All accounts: password demo1234 on PC, PIN $pin on phone. Office: $comptes. Remove the demo before real work.';
  }

  @override
  String get demoSuffixe => 'demo';

  @override
  String get demoCharger => 'Load demo';

  @override
  String get demoChargee =>
      'Demo loaded: open To do, Assignment, Tracking and Day.';

  @override
  String get demoRetirer => 'Remove demo';

  @override
  String get demoRetirerQuestion =>
      'All demo data will be removed (your real data stays).';

  @override
  String get demoRetiree => 'Demo removed.';

  @override
  String get ecranAtelier => 'Shop-floor screen (TV)';

  @override
  String get machinesArretees => 'stopped';

  @override
  String enFileCompte(int n) {
    return '$n queued';
  }

  @override
  String get aucuneAlerteDelai => 'No late parts.';

  @override
  String get visiteTitre => 'How to use this screen';

  @override
  String get visiteCompris => 'Got it';

  @override
  String get visiteRevoir => 'Help for this screen';

  @override
  String get visiteTodo =>
      'Each tile counts what needs an action: click it to go there.\nMachines change colour live: green running, orange paused, red broken.\n“Shop-floor screen (TV)” shows everything large on a workshop screen.';

  @override
  String get visiteSuivi =>
      'Kanban or Table: your choice is remembered.\nDrag a card to the next column to advance the part, to the previous one to step back (reason asked).\nClick a part to see its sheet, drawing and history.';

  @override
  String get visiteCommandes =>
      'New order: Ctrl+N. Pick the client, their previous parts are suggested.\nAn order can have several lines (parts) with quantity, due date and priority.\n“Validate” sends the parts to the next stage.';

  @override
  String get visitePreparation =>
      'Add the drawing (PDF, photo or CAD file): visible at every stage and on the phone.\nEnter the operations (routing) and machine type.\nThe raw stock size helps Purchasing.';

  @override
  String get visiteAffectation =>
      'At the top: search and filters (customer, machine, late) for the list and every queue.\nDrag a part from “To assign” onto a machine queue; drag lines to reorder.\nWorker without a phone or phone off: Start, Pause and Finish are on every line; “Finish” sends the part to the next stage.';

  @override
  String get visiteSaisie =>
      'Enter here the times of workers without a phone: live (Start, Pause, Finish) or from the paper sheet (Start and end).\nEnter the date, start and end time and quantity done.\nAn unfinished job keeps the part in Manufacturing (unless “skip without time”).';

  @override
  String get visiteJournee =>
      'Presence: who started and ended their day on the phone.\nToday\'s stops: each PAUSE and its duration, totals by reason, worker and machine.\nChange day with the arrows.';

  @override
  String get visiteAchats =>
      'Each part waits for its material: enter the quantity bought (required) and supplier.\nClient-supplied material: the stage is skipped.\nA mistake? Step back cancels the purchase without deleting anything.';

  @override
  String get visiteControle =>
      'Inspect the quantity: all good → next stage.\nReject: reason required; the part goes back to Manufacturing and appears in Notifications.\nMissing time is flagged here.';

  @override
  String get visiteTarification =>
      'The suggested price comes from the real recorded times (method set in Settings).\nYou can change it: type the price of one part or of the whole quantity, the other is computed.\nThe customer margin wins over the general margin.';

  @override
  String get visiteLivraison =>
      'Ready parts grouped by customer: partial delivery possible, the delivery note is numbered by the Server.\nSearch and the customer filter apply to all four tabs.\n“Delivery notes” tab: each note shows if it is paid; “To collect”: record payments, even partial.';

  @override
  String get visiteArchive =>
      'Delivered and paid parts are here with their full history.\nSearch (Ctrl+K) finds a part by number, name or client.\nThe Excel export per company is in Settings → Backup.';

  @override
  String get visiteNotifications =>
      'Parts rejected at inspection, to reassign.\nClick “Assign” to choose a machine and worker for the rework.\nRework time is counted separately.';

  @override
  String get visiteParametres =>
      'Start with Company, Machines and Users (workers with a PIN).\nDevices: the QR code to scan with phones.\n“Load demo” in Company to try with a fictitious workshop.';

  @override
  String get minParPiece => 'min/part';

  @override
  String get minParPieceAide =>
      'Estimated time per part (optional): used to compare estimated vs real and for OEE.';

  @override
  String get tempsEstime => 'Estimated time';

  @override
  String get ecartEstime => 'Real vs estimated';

  @override
  String get trsTitre => 'Machine OEE';

  @override
  String get periodeJour => 'Day';

  @override
  String periodeJours(int n) {
    return '$n days';
  }

  @override
  String get trsFormules =>
      'Availability = run / (run + recorded stops) · Performance = Σ(qty done × estimated min per part) / run · Quality = (inspected − rejected) / inspected · OEE = A × P × Q (Q = 100 % if no inspection).';

  @override
  String get trsAucuneDonnee => 'No time entries in this period.';

  @override
  String get trsSansEstimation =>
      'Performance “—”: add estimated minutes per part in the routing (Preparation).';

  @override
  String get trsDisponibilite => 'Availability';

  @override
  String get trsPerformance => 'Performance';

  @override
  String get trsQualite => 'Quality';

  @override
  String get arrets => 'Stops';

  @override
  String get navDevis => 'Quotes';

  @override
  String get sousTitreDevis =>
      'Price suggested from the real times of parts already made.';

  @override
  String get visiteDevis =>
      'Pick the client, type the part name then “Calculate”: UsiFlow finds the latest identical parts and their real times.\nSuggested price = (time cost + material) per part × (1 + margin); you can change it.\nPrint the quote as PDF; once accepted it becomes an order in one click.';

  @override
  String get devisAide =>
      'The calculation uses recorded times, machine hourly rates (Settings → Machines), purchased material price and the margin (client, else pricing method).';

  @override
  String get nouveauDevis => 'New quote';

  @override
  String get aucunDevis => 'No quotes yet.';

  @override
  String get devisBrouillon => 'Draft';

  @override
  String get devisEnvoye => 'Sent';

  @override
  String get devisAccepte => 'Accepted';

  @override
  String get devisRefuse => 'Refused';

  @override
  String get devisMarquerEnvoye => 'Mark sent';

  @override
  String get devisMarquerAccepte => 'Mark accepted';

  @override
  String get devisMarquerRefuse => 'Mark refused';

  @override
  String get devisVersCommande => 'Create the order';

  @override
  String get devisConverti => 'Order created from the quote.';

  @override
  String get devisEnregistre => 'Quote saved.';

  @override
  String get ajouterLigne => 'Add a line';

  @override
  String get calculer => 'Calculate';

  @override
  String get jours => 'days';

  @override
  String get note => 'Note';

  @override
  String get marge => 'Margin';

  @override
  String get devisValidite => 'Validity';

  @override
  String devisValiditeJours(int n) {
    return '$n days';
  }

  @override
  String devisBase(int n) {
    return 'Average of $n part(s) already made';
  }

  @override
  String get devisCoutTemps => 'time';

  @override
  String get devisAucuneReference =>
      'No identical part already made with recorded times: enter the price.';

  @override
  String get devisTauxManquant =>
      'hourly rate missing on a machine (time cost incomplete)';

  @override
  String get devisTitre => 'QUOTE';

  @override
  String get devisProvisoire => 'Quote (number pending)';

  @override
  String get devisBonPourAccord => 'Approved by (client)';

  @override
  String get serieDevis => 'Quotes';

  @override
  String get rapportSemaineTitre => 'Weekly report';

  @override
  String get rapportSemaineBouton => 'Weekly report (PDF)';

  @override
  String get rapportCommandesRecues => 'Orders received';

  @override
  String get rapportPieces => 'parts';

  @override
  String get rapportPiecesLivrees => 'Parts delivered';

  @override
  String get rapportMontantLivre => 'Delivered amount (excl. tax)';

  @override
  String get rapportEncaisse => 'Collected';

  @override
  String get rapportTempsArret => 'Stop time';

  @override
  String get rapportArretsParMotif => 'Stops by reason';

  @override
  String get rapportMotif => 'Reason';

  @override
  String get rapportNombre => 'Count';

  @override
  String get rapportDuree => 'Duration';

  @override
  String rapportEnregistre(String chemin) {
    return 'Report saved: $chemin';
  }

  @override
  String get ongletLicence => 'Licence';

  @override
  String get licenceStatutEssai => 'Trial period';

  @override
  String get licenceStatutActive => 'Licence active';

  @override
  String get licenceStatutAlerte => 'Licence expiring soon';

  @override
  String get licenceStatutGrace => 'Licence expired: grace period';

  @override
  String get licenceStatutExpiree => 'Licence expired: read-only';

  @override
  String licenceJoursRestants(int n) {
    return '$n day(s) left';
  }

  @override
  String licenceGraceRestante(int n) {
    return 'Read-only in $n day(s)';
  }

  @override
  String licenceFinLe(String date) {
    return 'Valid until $date';
  }

  @override
  String licenceSociete(String nom) {
    return 'Company: $nom';
  }

  @override
  String get licenceLectureSeuleAide =>
      'You can view, print and export everything, and finish parts in progress. New orders and quotes are blocked until renewal.';

  @override
  String get licenceHorlogeReculee =>
      'This PC\'s clock is earlier than the last date seen: check the Windows date.';

  @override
  String get licenceCodeMachine => 'Machine code';

  @override
  String get licenceCodeMachineAide =>
      'Send this code with your payment receipt to receive your licence key.';

  @override
  String licencePrix(String prix) {
    return 'Price: $prix DA per year, everything unlimited (users, machines, devices).';
  }

  @override
  String get licenceCopier => 'Copy';

  @override
  String get licenceCopie => 'Copied';

  @override
  String get licenceImporter => 'Install licence';

  @override
  String get licenceCleChamp => 'Licence key (USF1…)';

  @override
  String get licenceFichier => 'Open a .lic file';

  @override
  String licenceInstallee(String date) {
    return 'Licence installed: valid until $date';
  }

  @override
  String get licenceErreurFormat =>
      'Unreadable key: copy it entirely (it starts with USF1).';

  @override
  String get licenceErreurSignature => 'Invalid key: signature does not match.';

  @override
  String get licenceErreurMachine =>
      'This key was made for another PC (different machine code).';

  @override
  String get licencePosteClient =>
      'The licence is installed on the Server. This device follows its status.';

  @override
  String get licenceEditeurTitre => 'Publisher: generate a licence';

  @override
  String get licenceEditeurAide =>
      'Only visible on the PC holding usiflow-editeur.key. Never give this file away.';

  @override
  String get licenceEditeurCodeClient => 'Customer machine code';

  @override
  String get licenceEditeurSociete => 'Customer company';

  @override
  String get licenceEditeurFin => 'Last valid day';

  @override
  String get licenceEditeurGenerer => 'Generate key';

  @override
  String licenceEditeurEnregistre(String chemin) {
    return 'File saved: $chemin';
  }

  @override
  String licenceBandeauEssai(int n) {
    return 'Trial: $n day(s) left';
  }

  @override
  String licenceBandeauAlerte(int n) {
    return 'Licence: $n day(s) left';
  }

  @override
  String licenceBandeauGrace(int n) {
    return 'Licence expired: read-only in $n day(s)';
  }

  @override
  String get licenceBandeauExpiree => 'Licence expired: read-only';

  @override
  String get licenceRenouveler => 'Renew';

  @override
  String get licenceBloque =>
      'Licence expired: creation blocked (Settings → Licence).';

  @override
  String get demoGrande => 'Large demo (load test)';

  @override
  String get demoGrandeAide =>
      '32 machines, 40 workers, 520 orders over 2 months: every stage filled up to the archive, machines running now. About 30 seconds to 2 minutes.';

  @override
  String get demoGrandeCharger => 'Load the large demo';

  @override
  String demoGrandeProgression(int fait, int total) {
    return 'Simulating the workshop: day $fait of $total';
  }

  @override
  String demoGrandeChargee(String comptes) {
    return 'Large demo loaded. All accounts: password demo1234 on PC, PIN 1111 on phone. Office: $comptes.';
  }

  @override
  String get factureTitre => 'Invoice';

  @override
  String get dateLivraison => 'Delivery date';

  @override
  String get tva => 'VAT';

  @override
  String get totalTtc => 'Total incl. tax';

  @override
  String get netAPayer => 'Net payable';

  @override
  String get erreurMontant => 'Invalid amount.';

  @override
  String get erreurDepasseReste =>
      'The amount exceeds what remains to pay on this delivery note.';

  @override
  String get erreurBlAnnule => 'This delivery note is cancelled.';

  @override
  String get erreurFactureServeur =>
      'Invoices are numbered by the Server: create it on the Server PC.';

  @override
  String get erreurBlSansPrix =>
      'This delivery note has no prices: set prices in Pricing.';

  @override
  String get modeEspeces => 'Cash';

  @override
  String get modeCcp => 'CCP';

  @override
  String get modeCheque => 'Cheque';

  @override
  String get modeVirement => 'Bank transfer';

  @override
  String get modeBaridiMob => 'BaridiMob';

  @override
  String piecesSoldeesAArchiver(int n) {
    return '$n paid part(s) waiting to be archived';
  }

  @override
  String get archiver => 'Archive';

  @override
  String resteAEncaisserTotal(String montant, int n) {
    return 'Left to collect: $montant ($n delivery notes)';
  }

  @override
  String get aPayerTtc => 'To pay (incl. tax)';

  @override
  String get dejaPaye => 'Paid';

  @override
  String get reste => 'Remaining';

  @override
  String get annulerPaiement => 'Cancel this payment';

  @override
  String get encaisser => 'Collect payment';

  @override
  String get paiementPartielAide =>
      'Partial payment allowed: the rest stays to collect.';

  @override
  String get modePaiement => 'Payment method';

  @override
  String get notePaiement => 'Cheque no., reference…';

  @override
  String paiementEnregistre(String montant) {
    return 'Payment of $montant recorded';
  }

  @override
  String get factureParametres => 'Invoice';

  @override
  String get tvaPct => 'VAT rate';

  @override
  String get tvaPctAide =>
      'Empty = invoice without VAT. Example: 19 (standard rate in Algeria).';

  @override
  String get mentionsFacture => 'Invoice footer notes';

  @override
  String get mentionsFactureAide =>
      'Payment terms, penalties, share capital… (optional).';

  @override
  String get ficheInconnue =>
      'Unknown card on this phone: wait for sync and try again.';

  @override
  String get ficheTerminee => 'This job is already finished.';

  @override
  String ficheAutreOuvrier(String nom) {
    return 'This card is assigned to $nom.';
  }

  @override
  String get qrFicheNonReconnu => 'This QR is not a UsiFlow job card.';

  @override
  String get copieExterneTitre => 'Copy to USB key / external disk';

  @override
  String get copieExterneAide =>
      'Plug in a USB key or external disk and choose it: UsiFlow creates the UsiFlow-Sauvegardes folder there with a fresh backup. Keep the key outside the workshop. Reminder after 7 days without a copy.';

  @override
  String get copierSurCle => 'Copy to a USB key…';

  @override
  String copieExterneFaite(String chemin) {
    return 'Copy saved: $chemin';
  }

  @override
  String derniereCopieExterne(String date) {
    return 'Last external copy: $date';
  }

  @override
  String get aucuneCopieExterne => 'No external copy yet.';

  @override
  String get rappelCopieExterne => 'USB copy due';

  @override
  String get rappelCopieExterneAide =>
      'No USB copy for 7 days or more: Settings → Backup.';

  @override
  String get sauvegardePosteAide =>
      'This workstation keeps a daily backup of its synced database in the Sauvegardes folder of its data. If the Server PC is lost: install UsiFlow in Server mode on another PC, put this workstation\'s latest copy in its Sauvegardes folder, then Restore.';

  @override
  String get ongletImpression => 'Printing';

  @override
  String get impressionVoirOnglet =>
      'Logo, stamp, notes, columns and invoice layout: Settings → Printing.';

  @override
  String get impReinitialiser => 'Back to original layout';

  @override
  String get impReinitialiserTitre => 'Back to the original layout?';

  @override
  String get impReinitialiserAide =>
      'This document goes back to the original UsiFlow layout (logo and stamp are kept). Save afterwards to apply.';

  @override
  String get impLogo => 'Workshop logo';

  @override
  String get impCachet => 'Stamp / scanned signature';

  @override
  String impImageTropLourde(int ko) {
    return 'Image too large: $ko KB maximum. Shrink it and try again.';
  }

  @override
  String get impImageIllisible =>
      'Unreadable image: choose a PNG or JPEG file.';

  @override
  String get impExemple => 'Print sample';

  @override
  String get impImprimerExemple => 'Print a sample';

  @override
  String get impNonEnregistre => 'Unsaved changes';

  @override
  String get impApercuExemple => 'Preview on sample data (nothing is saved)';

  @override
  String get impImagesCommunes => 'Images (all documents)';

  @override
  String get impImagesAide =>
      'PNG or JPEG, 400 KB maximum. The stamp prints under the workshop signature.';

  @override
  String get impChoisirImage => 'Choose…';

  @override
  String get impRetirerImage => 'Remove';

  @override
  String get impApparence => 'Appearance';

  @override
  String get impCouleur => 'Colour';

  @override
  String get impTaille => 'Text size';

  @override
  String get impTaillePetite => 'Small';

  @override
  String get impTailleNormale => 'Normal';

  @override
  String get impTailleGrande => 'Large';

  @override
  String get impAfficherLogo => 'Show logo';

  @override
  String get impPositionDebut => 'Start';

  @override
  String get impPositionCentre => 'Centre';

  @override
  String get impPositionFin => 'End';

  @override
  String get impHauteurLogo => 'Logo size';

  @override
  String get impPapier => 'Paper';

  @override
  String get impMarges => 'Margins';

  @override
  String get impLangue => 'Document language';

  @override
  String get impLangueAide =>
      '“User language”: the language of whoever prints.';

  @override
  String get impLangueUtilisateur => 'User language';

  @override
  String get impTextes => 'Texts';

  @override
  String get impTitre => 'Document title';

  @override
  String impTitreAide(String nom) {
    return 'Empty = “$nom”.';
  }

  @override
  String get impTexteEntete => 'Text under the workshop name';

  @override
  String get impTexteEnteteAide => 'E.g. business activity, slogan, approval.';

  @override
  String get impPiedPage => 'Footer';

  @override
  String get impPiedPageAide => 'Printed at the bottom of every page.';

  @override
  String get impMentions => 'Notes';

  @override
  String get impMentionsAide => 'Printed after the table (terms, warranty…).';

  @override
  String get impContenu => 'Content';

  @override
  String get impCoordonnees => 'Workshop address, phone and e-mail';

  @override
  String get impFiscal => 'Workshop NIF, NIS, RC, AI';

  @override
  String get impRib => 'RIB';

  @override
  String get impMontantLettres => 'Amount in words';

  @override
  String get impSignatures => 'Signature area';

  @override
  String get impAfficherCachet => 'Stamp under the workshop signature';

  @override
  String get impNumeroPage => 'Page number';

  @override
  String get impQr => 'QR code (phone scan)';

  @override
  String get impLegendeMotifs => 'Reason code legend';

  @override
  String get impLignesFiche => 'Rows to fill in';

  @override
  String get impColonnes => 'Table columns';

  @override
  String get impColonnesAide =>
      'Drag ⠿ to reorder, untick to hide, type another title if needed. Greyed columns are required.';

  @override
  String get impTitreColonne => 'Custom title (empty = standard)';

  @override
  String get demoGrandeRemplacer => 'Replace with the large demo';

  @override
  String autresMachines(int n) {
    return 'Other machines ($n)';
  }

  @override
  String operationNumero(int n, int total, String nom) {
    return 'Op. $n/$total · $nom';
  }

  @override
  String get operationsSuivantesAide =>
      'The next operation can be assigned as soon as this one has its whole quantity on machines: it can run at the same time (each finished piece moves to the next machine).';

  @override
  String get decisionRetouche => 'Rework';

  @override
  String get decisionRebut => 'Scrap';

  @override
  String rejetRetoucheAide(int n, int ok) {
    return '$ok accepted continue; $n go back to Fabrication for rework (shown in Notifications). The accepted ones can already be delivered.';
  }

  @override
  String rejetRebutAide(int n, int ok) {
    return '$ok accepted continue; $n scrapped, not remade. The part moves on when accepted + scrap = quantity.';
  }

  @override
  String controleRebut(int n) {
    return '$n scrapped, good ones continue';
  }

  @override
  String aRetoucherSur(int n, int total) {
    return '$n to rework (of $total)';
  }

  @override
  String erreurQuantiteFaite(int max) {
    return 'Quantity made too high: $max at most for this job.';
  }

  @override
  String get fermer => 'Close';

  @override
  String get enregistrerPdf => 'Save as PDF';

  @override
  String get pdfEnregistre => 'PDF saved.';

  @override
  String get droitTimbre => 'Stamp duty';

  @override
  String get totalAvecTimbre => 'Total to pay (cash)';

  @override
  String get timbreTitre => 'Stamp duty (cash payment)';

  @override
  String get timbrePct => 'Rate';

  @override
  String get timbreMin => 'Minimum';

  @override
  String get timbreMax => 'Maximum';

  @override
  String get timbreAide =>
      'Set according to the current finance law (empty = no stamp). Added to the invoice when the delivery note is paid in cash: stamp = incl. tax × rate / 100, within minimum and maximum, rounded to the dinar.';

  @override
  String impInfosManquantes(String liste) {
    return 'To complete in Settings → Company for official documents: $liste.';
  }

  @override
  String get impTvaNonReglee =>
      'VAT not set: the invoice shows “Net payable” without VAT. Set the rate in Settings → Company.';

  @override
  String pieceAvanceeVers(String numero, String etape) {
    return '$numero → $etape';
  }

  @override
  String pageEcran(int page, int total) {
    return 'Page $page / $total';
  }

  @override
  String get glisserPourRedimensionner =>
      'Drag to resize (double-click: original size)';

  @override
  String get colonnes => 'Columns';

  @override
  String colonnesMasquees(int n) {
    return 'Columns ($n hidden)';
  }

  @override
  String get disposition => 'Layout';

  @override
  String get reinitialiserDisposition => 'Reset layout';

  @override
  String get dispositionReinitialisee => 'Original layout restored';

  @override
  String get replierMenu => 'Collapse menu';

  @override
  String get deplierMenu => 'Expand menu';

  @override
  String get groupeGeneral => 'General';

  @override
  String get groupeBureau => 'Office';

  @override
  String get groupePreparation => 'Preparation';

  @override
  String get groupeProduction => 'Production';

  @override
  String get groupeCloture => 'Closing';

  @override
  String get fournisseursConnus => 'Suppliers already used';

  @override
  String quantiteProposee(String calcul) {
    return 'Suggested: $calcul';
  }

  @override
  String get utiliser => 'Use';

  @override
  String get precedent => 'Previous';

  @override
  String get suivant => 'Next';

  @override
  String get afficherMotDePasse => 'Show / hide password';

  @override
  String get ouvrirMenu => 'Open menu';

  @override
  String get moinsUn => 'Minus 1';

  @override
  String get plusUn => 'Plus 1';

  @override
  String get choisirMachineDabord =>
      'Choose a machine first: its qualified workers will appear here.';

  @override
  String get rechercherFiche => 'No., part, machine, worker…';

  @override
  String resteAAffecter(int reste, int total) {
    return '$reste / $total left without a machine';
  }

  @override
  String dejaSurMachines(int n) {
    return 'Already on $n machine(s)';
  }

  @override
  String get partagerAutreMachine => 'Split: + another machine';

  @override
  String get partagerAide =>
      'Same operation on several machines at once: pick machine, worker and quantity, then “+ another machine”.';

  @override
  String get partagerEgal => 'Split evenly';

  @override
  String totalPartage(int total, int reste) {
    return 'Total: $total / $reste';
  }

  @override
  String resteEnAttente(int n) {
    return '$n will stay in “To assign”';
  }

  @override
  String get retirerLigne => 'Remove this line';

  @override
  String get erreurDejaAffectee => 'The whole quantity already has a machine.';

  @override
  String get erreurQuantiteSansMachine =>
      'Quantity too large: more than what is left without a machine.';

  @override
  String get erreurMachineEnDouble => 'The same machine is chosen twice.';

  @override
  String get erreurProvenance =>
      'Enter the quantity taken from stock and/or bought.';

  @override
  String get matierePrete => 'Material ready';

  @override
  String get provenanceMatiere => 'Where the material comes from';

  @override
  String get provenanceAchat => 'Bought';

  @override
  String get provenanceStock => 'From stock';

  @override
  String get provenanceLesDeux => 'Stock + purchase';

  @override
  String get quantiteStock => 'Quantity taken from stock';

  @override
  String get valeurStock => 'Value of stock used';

  @override
  String get valeurStockAide => 'Optional. Counts in the part’s material cost.';

  @override
  String resteAAcheter(String calcul) {
    return 'Left to buy: $calcul';
  }

  @override
  String achatDetailStock(String q) {
    return 'Stock: $q';
  }

  @override
  String achatDetailAchat(String q) {
    return 'Bought: $q';
  }

  @override
  String get unite => 'Unit';

  @override
  String get erreurStockInsuffisant => 'Not enough in stock for this quantity.';

  @override
  String get erreurOperationPrecedente =>
      'The previous operation does not have its whole quantity on machines yet.';

  @override
  String get erreurStockDimension => 'Enter the size (e.g. Ø50, Flat 40×10).';

  @override
  String get erreurStockDoublon =>
      'This item already exists: add the quantity with “In”.';

  @override
  String get erreurStockInactif => 'Item deactivated.';

  @override
  String get navStock => 'Stock';

  @override
  String get sousTitreStock =>
      'Material in store: opening stock, leftovers and offcuts from orders';

  @override
  String get visiteStock =>
      'An item = a material at one size (C45 · Ø50). Quantity = sum of ins and outs.\n“In”: opening stock, leftover from a previous order, bought for stock.\nIn Purchasing, “From stock” takes the part’s material out; going back returns it.\n“Count”: enter what you count, the difference is recorded.';

  @override
  String get aucunArticleStock =>
      'No stock items. Add your material: bars, leftovers from previous orders, offcuts.';

  @override
  String get nouvelArticle => 'New item';

  @override
  String get modifierArticle => 'Edit item';

  @override
  String get dimension => 'Size';

  @override
  String get dimensionAide => 'E.g. Ø50, Flat 40×10, Tube 60×5, Plate 10 mm';

  @override
  String get emplacement => 'Location';

  @override
  String get disponible => 'Available';

  @override
  String get stockEntree => 'In';

  @override
  String get stockSortie => 'Out';

  @override
  String get stockInventaire => 'Count';

  @override
  String get stockMouvements => 'Movements';

  @override
  String get quantiteComptee => 'Counted quantity';

  @override
  String ecartInventaire(String ecart) {
    return 'Difference recorded: $ecart';
  }

  @override
  String get aucunEcart => 'No difference: nothing to correct.';

  @override
  String get origine => 'Origin';

  @override
  String get origineInitial => 'Opening stock';

  @override
  String get origineReste => 'Leftover / offcut from an order';

  @override
  String get origineAchat => 'Bought for stock';

  @override
  String get originePiece => 'Taken for a part';

  @override
  String get origineInventaire => 'Stock count';

  @override
  String get origineAnnulation => 'Returned (undo)';

  @override
  String get origineManuel => 'Other';

  @override
  String get afficherInactifs => 'Show deactivated items';

  @override
  String get rechercherStock => 'Material, size, location…';

  @override
  String get articleStock => 'Store item';

  @override
  String get articleNonSuivi => 'Not tracked in store';

  @override
  String disponibleStock(String q) {
    return 'Available: $q';
  }

  @override
  String get mettreResteEnStock => 'Leftover → stock';

  @override
  String resteDeLaPiece(String numero) {
    return 'Leftover from $numero';
  }

  @override
  String get articleExistantOuNouveau =>
      'Item (or create one in the Stock screen)';

  @override
  String enFluxPretes(int n, int total, String op) {
    return 'In flow: $n / $total ready ($op)';
  }

  @override
  String get enFluxAide =>
      'This operation can start while the previous one continues: each finished piece moves on here.';

  @override
  String get pretesSuivanteBouton => 'Pieces ready for next op.';

  @override
  String get combienPretes =>
      'How many pieces done so far (ready for the next operation)?';

  @override
  String pretesSignalees(int n) {
    return '$n ready for next';
  }

  @override
  String get pretesEnvoyees => 'Sent: the next machine sees these pieces.';

  @override
  String get actionPretesSuivante => 'Pieces ready for the next operation';

  @override
  String get actionStockEntree => 'Stock in';

  @override
  String get actionStockSortie => 'Stock out';

  @override
  String get motifAttenteIngenieur => 'Waiting for engineer (problem reported)';

  @override
  String get erreurPremiereNonValidee => 'Have the first piece checked first.';

  @override
  String get erreurPremiereEnAttente =>
      'First piece is being checked: wait for the answer.';

  @override
  String get erreurHorodatage =>
      'Impossible time (in the future, or before the previous punch).';

  @override
  String get erreurDejaControlee =>
      'Quality control has already decided: ask the manager (step back).';

  @override
  String get erreurControleNonTermine =>
      'Inspect the part first (Quality control page).';

  @override
  String get erreurLivraisonNonTerminee =>
      'Deliver the part first: create its delivery note (Delivery & payment page).';

  @override
  String get erreurPaiementNonTermine =>
      'Record the payment first (Delivery & payment page).';

  @override
  String get erreurMachineIdentique =>
      'Choose another machine or another worker.';

  @override
  String get erreurAccordObligatoire =>
      'Enter who accepted the deviation at the customer.';

  @override
  String get reglageBouton => 'SET-UP';

  @override
  String get reglageAide =>
      'Machine set-up (fixtures, tools, program): time counted separately.';

  @override
  String get enReglage => 'Set-up in progress';

  @override
  String get debutSerieBouton => 'START SERIES';

  @override
  String get jaiOublieDebut => 'I forgot START: I started at…';

  @override
  String get heureDeclaree => 'Declared time: the manager will check it.';

  @override
  String get premierePreteBouton => 'FIRST PIECE READY';

  @override
  String get premiereAFaireTexte =>
      'Make the first piece, then send it to quality control before the series.';

  @override
  String get premiereAttenteTexte =>
      'First piece at quality control: wait for the answer.';

  @override
  String get premiereRefuseeTexte =>
      'First piece rejected: fix it, then send a new first piece.';

  @override
  String get premiereEnvoyee => 'First piece sent to quality control.';

  @override
  String get piecesBonnes => 'Good pieces';

  @override
  String get piecesRatees => 'Scrapped parts';

  @override
  String get motifRebutLabel => 'Why? (broken tool, set-up error…)';

  @override
  String get signalerProbleme => 'Report a problem';

  @override
  String get problemeAide =>
      'Describe the problem: the office receives it and the machine is put on hold.';

  @override
  String get problemeEnvoye => 'Problem sent to the office.';

  @override
  String get finParErreur => 'Pressed END by mistake? Resume';

  @override
  String get finAnnulee => 'END cancelled: work resumes.';

  @override
  String get dernierTravailTermine => 'Last finished job';

  @override
  String get releveTitre => 'Shift handover: my colleagues’ machines';

  @override
  String get prendreReleve => 'Take over';

  @override
  String get releveCombien => 'How many pieces did the previous shift make?';

  @override
  String get relevePrise => 'Handover done: the job continues in your name.';

  @override
  String get jaiVu => 'Seen';

  @override
  String get notifReponse => 'Answer from the office';

  @override
  String get notifPlanModifie => 'Drawing changed';

  @override
  String get notifRetrait => 'Piece removed from your queue';

  @override
  String get notifTransfert => 'Job transferred';

  @override
  String get notifInterruption => 'Job interrupted for an urgent order';

  @override
  String get notifPremiere => 'First piece to check';

  @override
  String get notifPremiereValidee =>
      'First piece approved: continue the series';

  @override
  String get notifPremiereRefusee => 'First piece rejected';

  @override
  String get notifProbleme => 'Problem reported';

  @override
  String get notifRebutMachine =>
      'Pieces scrapped at the machine (plan material)';

  @override
  String get notifConflitSynchro => 'Conflict between devices (offline)';

  @override
  String get conflitTravailSurRetiree =>
      'The worker clocked this job offline after the office had removed it. Their time is kept: check whether another assignment now makes the same parts twice.';

  @override
  String get conflitFinAnnuleeRefusee =>
      '“FIN by mistake” pressed offline after inspection: refused, the FIN is kept. Use “Step back” if the part must go back to production.';

  @override
  String get conflitFinDoublon =>
      'Two FINs for the same job (phone and paper sheet). The phone’s one is kept, the other is cancelled (visible in the history).';

  @override
  String conflitTropPercu(String bl, String montant) {
    return 'Delivery note $bl paid twice from two offline computers: $montant DA extra, added to the customer’s credit.';
  }

  @override
  String horlogeDecalee(int minutes) {
    return 'Device clock is off by $minutes min: turn on “Automatic time”.';
  }

  @override
  String get codeAnnuleEssais =>
      'Code cancelled: too many wrong codes received. An unknown device may be trying to connect. Show a new code.';

  @override
  String get miseAJourRequise =>
      'The Server PC and this device don’t run the same UsiFlow version: update both. Nothing is lost meanwhile.';

  @override
  String get sauvegardeEndommagee =>
      'This backup is damaged (power cut while writing?): choose an older one.';

  @override
  String conflitDroitsRefuses(String qui, String quoi) {
    return 'Change refused by the Server: $qui does not have the “$quoi” right. Nothing was saved; grant it in Settings → Roles or redo it with the right account.';
  }

  @override
  String get droitPaiement => 'Record a payment';

  @override
  String get droitPrix => 'Set a price';

  @override
  String get droitFacture => 'Issue an invoice';

  @override
  String get disquePlein =>
      'Disk full: UsiFlow can no longer save anything. Free some space (photos, videos, Downloads, old copies), then try again. Nothing is lost.';

  @override
  String get disquePleinCourt => 'Disk full';

  @override
  String get sauvegardeEchoueeCourt => 'Backup failing';

  @override
  String get sauvegardeEchouee =>
      'The last automatic backup failed: open Settings → Backup and check the folder and free space.';

  @override
  String get erreurDepassePrecedente =>
      'More parts than the previous operation has given (finished or reported “ready”). Check the quantity, or ask the previous machine to report its ready parts.';

  @override
  String get depassePrecedenteConfirmer =>
      'The previous operation has not given that many parts yet. Declare anyway? The office will have to check.';

  @override
  String get declarerQuandMeme => 'Declare anyway';

  @override
  String conflitDepassePrecedente(String op, String prec, String n) {
    return '$op: $n part(s) declared beyond what $prec gave. The part stays in Machining: check in “Clockings to check” (confirm or correct the quantity).';
  }

  @override
  String get corrigerQuantite => 'Correct quantity';

  @override
  String excedentFlux(int n) {
    return '$n more than the previous operation';
  }

  @override
  String conflitSurplus(String piece, String n, String cible) {
    return '$piece: $n part(s) declared beyond the $cible ordered (an offline phone worked on a removed or cancelled job). Nothing is counted twice: check the last FIN in “Clockings to check”.';
  }

  @override
  String get erreurSynchroInterne =>
      'Sync impossible: error on this device (not the network). Restart the app; if it persists, call the supervisor.';

  @override
  String travailNonEnvoye(int n, int min) {
    return '$n action(s) not yet sent to the PC for $min min. Do not uninstall the app and move closer to the workshop Wi-Fi.';
  }

  @override
  String appareilPasSynchro(int h) {
    return 'not synced for $h h: its work may not have arrived';
  }

  @override
  String get exportExcelEchoueCourt => 'Excel not exported';

  @override
  String get exportExcelEchoue =>
      'Today\'s Excel export failed (folder missing or USB key removed?). Check the folder in Settings → Backup, then “Export now”.';

  @override
  String get erreurMachineAuTravail =>
      'A machine is still working on this part.';

  @override
  String get machineAuTravailConfirmer =>
      'A machine is still working on this part (START recorded). If you go back, its job is removed from the queue and the worker is warned; a FIN arriving later will be reported to the office. Go back anyway?';

  @override
  String get reculerQuandMeme => 'Go back anyway';

  @override
  String get matiereRevientAuStock =>
      'Material was taken from the store for this part. Does it go back to stock, or is it already cut / used?';

  @override
  String get matiereRemiseAuStock => 'It goes back to stock';

  @override
  String get matiereDejaUtilisee => 'Already cut / used';

  @override
  String synchroEnCours(int n) {
    return 'Receiving data… $n rows';
  }

  @override
  String get notifCommandeModifiee => 'Order changed';

  @override
  String get interrompreUrgence => 'Interrupt for urgent order…';

  @override
  String interrompreAide(int n) {
    return 'The rest ($n) goes back in the queue, right after the first waiting job.';
  }

  @override
  String get dejaFaites => 'Pieces already made';

  @override
  String get travailInterrompu =>
      'Job interrupted: the rest waits in the queue.';

  @override
  String get transferer => 'Transfer…';

  @override
  String get transfererTitre => 'Transfer the job';

  @override
  String get transfererAide =>
      'Started: the time is closed with the quantity made, the rest goes to the new worker.';

  @override
  String get versOuvrier => 'To worker';

  @override
  String get versMachine => 'On machine';

  @override
  String get transfertFait => 'Job transferred.';

  @override
  String get deplacerFile => 'Move the queue…';

  @override
  String get deplacerFileTitre => 'Move the queue to another machine';

  @override
  String get deplacerFileAide =>
      'Only jobs not yet started move. A started job is transferred.';

  @override
  String get memesOuvriers => 'Same workers';

  @override
  String fileDeplacee(int n) {
    return '$n jobs moved.';
  }

  @override
  String get annulerFinPc => 'Cancel END (mistake)';

  @override
  String get premieresAValider => 'First pieces to approve';

  @override
  String get controlesIntermediaires => 'Checks after an operation';

  @override
  String controleApresOp(String op) {
    return 'Check after $op';
  }

  @override
  String get refuser => 'Reject';

  @override
  String get premiereValideeMsg =>
      'First piece approved: the worker continues.';

  @override
  String get premiereRefuseeMsg => 'First piece rejected: the worker is told.';

  @override
  String get decisionRefaire => 'Scrap, remake';

  @override
  String get decisionDerogation => 'Customer deviation';

  @override
  String get derogationAccord => 'Accepted by (at the customer)';

  @override
  String rejetRefaireAide(int n) {
    return '$n scrapped pieces will be remade: production restarts for them from the first operation.';
  }

  @override
  String derogationAide(int n) {
    return '$n out-of-tolerance pieces accepted by the customer: counted as good, noted on the delivery note.';
  }

  @override
  String get passerEn100 => 'Switch the rest to 100 % check';

  @override
  String controleIntermediaireRetoucheAide(int n) {
    return '$n pieces go back for rework on the same machine; the next operation waits.';
  }

  @override
  String get controleFait => 'Check saved.';

  @override
  String sousDerogation(int n, String qui) {
    return 'of which $n under deviation ($qui)';
  }

  @override
  String get optPremiere => 'First piece';

  @override
  String get optPremiereAide =>
      'The inspector approves the first piece before the series.';

  @override
  String get optControleApres => 'Check after';

  @override
  String get optControleApresAide =>
      'Check after this operation, before the next one.';

  @override
  String get messagesAtelier => 'Shop-floor messages';

  @override
  String get aucunMessage => 'No message from the shop floor.';

  @override
  String get repondre => 'Answer';

  @override
  String get reponseLabel => 'Answer to the worker';

  @override
  String get reponseEnvoyee => 'Answer sent to the worker.';

  @override
  String get marquerVu => 'Seen';

  @override
  String get tuileMessages => 'Shop-floor messages';

  @override
  String get tuileAideMessages => 'Reported problems, scrapped pieces';

  @override
  String get tuileControlesAtelier => 'Shop-floor checks';

  @override
  String get tuileAideControlesAtelier =>
      'First pieces, checks after an operation';

  @override
  String get pointagesAVerifier => 'Punches to check';

  @override
  String get pointagesAVerifierAide =>
      'Outside working hours, or given from memory';

  @override
  String get aucunPointageAVerifier => 'No punch to check.';

  @override
  String get corrigerHeure => 'Correct the time';

  @override
  String get cEstJuste => 'It is right';

  @override
  String get pointageCorrige =>
      'Time corrected (the old one stays in the history).';

  @override
  String get travauxOuverts => 'Jobs left open (forgotten END?)';

  @override
  String get fermerALHeure => 'Close at…';

  @override
  String depuisLe(String h) {
    return 'since $h';
  }

  @override
  String typePointage(String t, String h) {
    return '$t at $h';
  }

  @override
  String get pointageReglage => 'Set-up';

  @override
  String get pointageReprise => 'Resume';

  @override
  String get pointagePause => 'Pause';

  @override
  String get pointageFin => 'End';

  @override
  String get pointageDebut => 'Start';

  @override
  String get noteFichePerdue => 'lost sheet';

  @override
  String get noteHeureDeclaree => 'declared time';

  @override
  String get fichePerdue => 'Sheet lost or unreadable: times from memory';

  @override
  String get fichePerdueAide => 'The times will be marked “to check”.';

  @override
  String get horairesTitre => 'Working hours';

  @override
  String get horairesAide =>
      'Time outside these hours (END forgotten in the evening, night work, day off) is marked “to check”.';

  @override
  String get heureDebut => 'Start';

  @override
  String get heureFin => 'End';

  @override
  String get pauseDejeuner => 'Lunch break (optional)';

  @override
  String get joursRepos => 'Days off';

  @override
  String get toleranceMinutes => 'Tolerance (min)';

  @override
  String get horairesEnregistres => 'Hours saved.';

  @override
  String get heureInvalide => 'Format HH:MM';

  @override
  String get actionReglage => 'Set-up started';

  @override
  String get actionFinAnnulee => 'END cancelled (mistake)';

  @override
  String get actionPremierePrete => 'First piece sent to check';

  @override
  String get actionPremiereValidee => 'First piece approved';

  @override
  String get actionPremiereRefusee => 'First piece rejected';

  @override
  String get actionInterruption => 'Interrupted for an urgent order';

  @override
  String get actionTransfert => 'Job transferred';

  @override
  String get actionReleve => 'Shift handover';

  @override
  String get actionProblemeSignale => 'Problem reported by the shop floor';

  @override
  String get actionProblemeTraite => 'Problem handled by the office';

  @override
  String get actionPointageCorrige => 'Punch time corrected';

  @override
  String get actionPointageValide => 'Punch checked';

  @override
  String get actionControleDerogation => 'Check: accepted under deviation';

  @override
  String get actionControleRebut => 'Check: scrap';

  @override
  String get actionControle100 => 'Check switched to 100 %';

  @override
  String get actionControleIntermediaire => 'Check after an operation';

  @override
  String get natureUsinage => 'Machining';

  @override
  String get natureTraitementThermique => 'Heat treatment';

  @override
  String get natureTraitementSurface => 'Surface treatment';

  @override
  String get natureRectification => 'Grinding';

  @override
  String get natureSoudure => 'Welding';

  @override
  String get naturePeinture => 'Painting';

  @override
  String get natureMontage => 'Assembly';

  @override
  String get natureAutre => 'Other';

  @override
  String get natureLabel => 'Operation type';

  @override
  String get dansAtelier => 'In-house';

  @override
  String get chezSousTraitant => 'Subcontracted';

  @override
  String get sousTraitantLabel => 'Subcontractor';

  @override
  String get ongletNaturesOperation => 'Operation types';

  @override
  String get naturesAide =>
      'Machining, heat treatment, surface treatment… For each type choose whether it is done in-house or outside by default (can be changed on each routing).';

  @override
  String get ajouterNature => 'Add a type';

  @override
  String get nouvelleNatureTitre => 'New operation type';

  @override
  String get dehorsParDefaut => 'Outside by default';

  @override
  String get sousTraitantHabituel => 'Usual subcontractor';

  @override
  String get naturesEnregistrees => 'Operation types saved.';

  @override
  String get navSousTraitance => 'Subcontracting';

  @override
  String get sousTitreSousTraitance =>
      'Operations done outside: sending, return, delays';

  @override
  String get visiteSousTraitance =>
      'Left: parts ready to go to a subcontractor (heat treatment, zinc plating…).\nSend: quantity, subcontractor, expected return date.\nRight: batches outside; red when the return is late.\nReceive: good and refused parts; refused ones are to be sent again.';

  @override
  String aEnvoyerTitre(int n) {
    return 'To send ($n)';
  }

  @override
  String chezSousTraitantsTitre(int n) {
    return 'At subcontractors ($n)';
  }

  @override
  String get rienAEnvoyer => 'No parts to send.';

  @override
  String get aucunEnvoi => 'No batch at a subcontractor.';

  @override
  String get envoyer => 'Send';

  @override
  String get envoyerTitre => 'Send to the subcontractor';

  @override
  String get retourPrevu => 'Expected return';

  @override
  String get numeroBon => 'Note number (optional)';

  @override
  String get coutDa => 'Cost (DZD)';

  @override
  String envoyablesTexte(int n) {
    return '$n parts ready to go';
  }

  @override
  String get envoiFait => 'Batch sent.';

  @override
  String get reception => 'Receive';

  @override
  String get receptionTitre => 'Return from the subcontractor';

  @override
  String get recuesBonnes => 'Received good';

  @override
  String get refuseesARenvoyer => 'Refused (to send again)';

  @override
  String get defautConstate => 'Defect found';

  @override
  String get receptionFaite => 'Receipt recorded.';

  @override
  String resteChezSousTraitant(int n) {
    return 'The rest ($n) stays at the subcontractor.';
  }

  @override
  String get annulerEnvoi => 'Cancel the sending';

  @override
  String get envoiAnnule => 'Sending cancelled.';

  @override
  String get retourEnRetard => 'Return is late';

  @override
  String partiLe(String d) {
    return 'sent on $d';
  }

  @override
  String retourLe(String d) {
    return 'expected back on $d';
  }

  @override
  String get erreurOperationExterne =>
      'This operation is done by a subcontractor: send it from the Subcontracting screen.';

  @override
  String get erreurFournisseurObligatoire => 'Enter the subcontractor.';

  @override
  String get tuileSousTraitance => 'Subcontracting';

  @override
  String get tuileAideSousTraitance => 'Batches to send or late returns';

  @override
  String etiquetteSousTraitance(String f) {
    return 'Subcontracted · $f';
  }

  @override
  String get actionSousTraitanceEnvoi => 'Sent to subcontractor';

  @override
  String get actionSousTraitanceReception => 'Back from subcontractor';

  @override
  String get actionSousTraitanceAnnulee => 'Subcontracting cancelled';

  @override
  String commandesFournisseurTitre(int n) {
    return 'Open supplier orders ($n)';
  }

  @override
  String get aucuneCommandeFournisseur => 'No order awaiting delivery.';

  @override
  String get besoinAAcheter => 'Item to buy (tooling…)';

  @override
  String get besoinExemple => 'e.g. CNMG 120408 insert, Ø8.5 drill';

  @override
  String get besoinNote => 'Need recorded in Purchasing';

  @override
  String get outillage => 'Tooling';

  @override
  String get aCommander => 'To order';

  @override
  String get commander => 'Order';

  @override
  String get commanderAuFournisseur => 'Order from supplier';

  @override
  String get commanderTitre => 'Supplier order';

  @override
  String get commandeEnvoyee => 'Order recorded';

  @override
  String get quantiteCommandee => 'Quantity ordered';

  @override
  String get dateLivraisonPrevue => 'Promised delivery';

  @override
  String recuSur(String q) {
    return 'received $q';
  }

  @override
  String prevuLe(String d) {
    return 'due $d';
  }

  @override
  String get livraisonEnRetard => 'LATE';

  @override
  String nonConformeTexte(String q, String motif) {
    return '$q non-conforming: $motif';
  }

  @override
  String get bcfAide => 'Tick lines of one supplier to make a purchase order';

  @override
  String get bcfUnSeulFournisseur => 'One purchase order = one supplier';

  @override
  String bcfBouton(int n) {
    return 'Purchase order ($n)';
  }

  @override
  String get bcfCree => 'Purchase order created';

  @override
  String get imprimerBcf => 'Print purchase order';

  @override
  String get bonCommandeFournisseur => 'Purchase order';

  @override
  String get annulerAchat => 'Cancel this line';

  @override
  String get achatAnnule => 'Line cancelled';

  @override
  String manqueMatiereTexte(
    String numero,
    String designation,
    String machine,
    String ouvrier,
    String heure,
  ) {
    return 'Material shortage: $numero · $designation — $machine ($ouvrier) since $heure';
  }

  @override
  String resteARecevoir(String q) {
    return '$q still due';
  }

  @override
  String get recuConforme => 'Received OK';

  @override
  String get recuNonConforme => 'Rejected (non-conforming)';

  @override
  String get nonConformeAide => 'The supplier must replace it: it stays due.';

  @override
  String resteAttendu(String q) {
    return 'Still expected: $q';
  }

  @override
  String get numeroCoulee => 'Heat number';

  @override
  String get numeroCertificat => 'Material certificate no.';

  @override
  String get lancerPartielTitre => 'Start with material received';

  @override
  String get lancerPartielAide =>
      'Only some pieces go to production; the others become assignable when the rest of the material is received.';

  @override
  String get piecesALancer => 'Pieces to start now';

  @override
  String piecesEnAttenteMatiere(int n) {
    return '$n piece(s) will wait for material';
  }

  @override
  String get lancer => 'Start';

  @override
  String get plusDActions => 'More actions';

  @override
  String lanceePartiellement(int n, int total) {
    return 'Started: $n / $total (material awaited)';
  }

  @override
  String get tuileAchatsRetard => 'Purchases to chase';

  @override
  String get histAchatBesoin => 'Need to buy recorded';

  @override
  String get histAchatCommande => 'Ordered from supplier';

  @override
  String get histAchatReception => 'Material received';

  @override
  String get histAchatReceptionNonConforme =>
      'Non-conforming material received';

  @override
  String get histAchatAnnule => 'Purchase line cancelled';

  @override
  String get histBcfCree => 'Supplier purchase order created';

  @override
  String get histLancementComplet => 'All material in: all pieces started';

  @override
  String get tuileAideAchatsRetard =>
      'Late deliveries, machines without material';

  @override
  String get reparation => 'Repair';

  @override
  String get reparationAide => 'Repair / modify a customer part';

  @override
  String get reparationAideDetail =>
      'Part brought by the customer: no material purchase. Add a photo of the part with the Plan button.';

  @override
  String get etatReception => 'Condition on receipt';

  @override
  String get erreurTravailEnCours =>
      'A machine is working on this part: finish or interrupt first.';

  @override
  String get erreurSousLeDejaFait =>
      'Less than what is already done or in progress.';

  @override
  String get erreurPieceTropAvancee =>
      'Part too far along for this change (inspected, delivered or cancelled).';

  @override
  String get prixConvenu => 'Agreed price / part';

  @override
  String prixConvenuGain(String cout, String ecart) {
    return 'Real cost $cout per part: gain $ecart per part';
  }

  @override
  String prixConvenuPerte(String cout, String ecart) {
    return 'Real cost $cout per part: LOSS $ecart per part';
  }

  @override
  String get erreurDevisDejaConverti => 'This quote is already an order.';

  @override
  String get erreurDevisPasModifiable =>
      'Quote replaced, refused or converted: make a new version.';

  @override
  String get motifSaisie => 'Reason';

  @override
  String get modifierCommande => 'Change quantity / due date / price';

  @override
  String get modifierCommandeAide =>
      'More parts: they go to “To assign” and a material need is noted in Purchasing. Fewer: machine queues are reduced. Workers concerned are notified.';

  @override
  String get modifierCommandeExemple =>
      'e.g. Customer goes from 50 to 80 (call of 15/12)';

  @override
  String get commandeModifiee => 'Order changed';

  @override
  String get delaiCommande => 'Order due date';

  @override
  String get delaiDeLaCommande => 'Order due date';

  @override
  String get delaiLigneAide => 'Due date for this line (otherwise the order’s)';

  @override
  String dejaFaitOuEnCours(int n) {
    return 'already done / in progress: $n';
  }

  @override
  String get annulerCommande => 'Cancel the order';

  @override
  String get annulerCommandeAide =>
      'Parts not started are cancelled; material taken from stock goes back and pending purchases are cancelled.';

  @override
  String get annulerCommandeFaites => 'For parts already made, choose:';

  @override
  String piecesFinies(int n) {
    return '$n finished';
  }

  @override
  String get sortLivrer => 'Customer takes them';

  @override
  String get sortStock => 'To stock';

  @override
  String get sortRebut => 'Scrap';

  @override
  String get commandeAnnulee => 'Order cancelled';

  @override
  String get commandeAnnuleeCourt => 'Cancelled';

  @override
  String get bcClient => 'Customer purchase order';

  @override
  String get bcClientCourt => 'PO';

  @override
  String get bcClientNumero => 'Customer PO no.';

  @override
  String get bcClientAide =>
      'Can be added later; printed on the delivery note and invoice';

  @override
  String get bcClientManquant => 'Customer PO missing';

  @override
  String get joindreBcClient => 'Attach the PO (PDF / photo)';

  @override
  String get bcClientJoint => 'PO attached';

  @override
  String get ouvrirBcClient => 'Open customer PO';

  @override
  String get commandeOuverte => 'Blanket order';

  @override
  String get commandeOuverteAide =>
      'Same part delivered in batches, each with its due date';

  @override
  String get ajouterTranche => 'Add a batch / line';

  @override
  String get reprendreLigne => 'Copy line (drawing, blank)';

  @override
  String get trancheAjoutee => 'Line added: validate it to start it';

  @override
  String get repeterEnTranches => 'Repeat in batches…';

  @override
  String get tranchesAide =>
      'The line is copied: one batch per due date (same quantity).';

  @override
  String get nombreTranches => 'Number of batches';

  @override
  String get joursEntreTranches => 'Days between batches';

  @override
  String get devisExpire => 'Expired';

  @override
  String get devisRemplace => 'Replaced';

  @override
  String get devisARelancer => 'Follow up';

  @override
  String get devisRelance => 'Customer followed up';

  @override
  String get devisRelanceFaite => 'Follow-up recorded';

  @override
  String get devisNouvelleVersion => 'New version';

  @override
  String get devisNouvelleVersionFaite => 'New version created (draft)';

  @override
  String get devisModifierLignes => 'Edit quantities and prices';

  @override
  String get refusPourquoi => 'Why did the customer refuse?';

  @override
  String get refusPrix => 'Price too high';

  @override
  String get refusDelai => 'Lead time too long';

  @override
  String get refusConcurrent => 'Went to a competitor';

  @override
  String get refusProjetAnnule => 'Project cancelled';

  @override
  String get refusSansReponse => 'No answer';

  @override
  String get refusAutre => 'Other';

  @override
  String get refusExemple => 'e.g. Competitor at 4,000 DA';

  @override
  String get conversionAide =>
      'Untick lines the customer does not take; change quantities if needed. The quote price becomes the agreed price.';

  @override
  String get tuileDevisARelancer => 'Quotes to follow up';

  @override
  String get tuileAideDevisARelancer => 'Sent with no answer for several days';

  @override
  String get joursRelanceDevis => 'Follow up an unanswered quote after (days)';

  @override
  String get histCommandeModifiee => 'Order changed';

  @override
  String get histCommandeAnnulee => 'Order cancelled';

  @override
  String get histPieceAnnulee => 'Line cancelled';

  @override
  String get histLigneAjoutee => 'Line added';

  @override
  String get histBcClient => 'Customer PO no.';

  @override
  String get droitLivrerSansPrix => 'Deliver without price (priced later)';

  @override
  String get acompte => 'Deposit';

  @override
  String get acompteAide =>
      'Money received before delivery. It becomes customer credit, deducted automatically from their next delivery notes.';

  @override
  String acompteEnregistre(String montant) {
    return 'Deposit of $montant recorded';
  }

  @override
  String get ajouterFraisDivers => 'Add sundry costs (transport, packing…)';

  @override
  String get fraisDiversLibelle => 'Sundry costs';

  @override
  String facturerRetouche(String min) {
    return 'Charge the rework ($min min)';
  }

  @override
  String get facturerRetoucheAide =>
      'By default, rework time is not charged to the customer (shop error).';

  @override
  String get annulerBl => 'Cancel the delivery note';

  @override
  String get annulerBlAide =>
      'The number stays, marked “cancelled”. Parts go back to “to deliver”. Its invoice is cancelled too. If payments exist, cancel them first.';

  @override
  String get blAnnule => 'CANCELLED';

  @override
  String blAnnuleOk(String bl) {
    return '$bl cancelled';
  }

  @override
  String get aucunClientARelancer => 'No customer owes money';

  @override
  String get chequeEcheance => 'Due date';

  @override
  String get chequeEncaisse => 'Cashed';

  @override
  String get chequeNonEncaisse => 'cheque not cashed yet';

  @override
  String get chequeRejete => 'Bounced';

  @override
  String chequesEnAttente(int n) {
    return 'Cheques to bank ($n)';
  }

  @override
  String get commandeFacultative => 'Order (optional)';

  @override
  String get credit => 'Credit';

  @override
  String get debit => 'Debit';

  @override
  String get solde => 'Balance';

  @override
  String get soldeDu => 'Balance due';

  @override
  String get soldeInitial => 'Opening balance';

  @override
  String get decisionRetour => 'Decision';

  @override
  String get encaissementGlobal => 'Lump-sum payment';

  @override
  String get encaissementGlobalAide =>
      'One payment for several delivery notes: oldest first. Any excess becomes customer credit.';

  @override
  String versementReparti(int n, String credit) {
    return 'Spread over $n notes; customer credit: $credit';
  }

  @override
  String get enregistrerQuandMeme => 'Save anyway';

  @override
  String get modifConcurrenteTitre => 'Changed in the meantime';

  @override
  String modifConcurrenteTexte(String qui, String heure) {
    return '$qui changed this part at $heure while this window was open. Your changes may overwrite theirs.';
  }

  @override
  String get erreurBlDejaFacture =>
      'Note already invoiced: the discount can no longer change.';

  @override
  String get erreurBlDejaPaye =>
      'Payments exist on this note: cancel them first.';

  @override
  String get erreurBlPrixManquant =>
      'A line has no price yet: set it in Pricing before invoicing.';

  @override
  String get erreurLivraisonSansPrix =>
      'Part has no price: the “Deliver without price” right is needed (ask the manager).';

  @override
  String get erreurPasUnCheque => 'This payment is not a pending cheque.';

  @override
  String get erreurRemise =>
      'Invalid discount (negative, larger than the note or than what remains after payments).';

  @override
  String get erreurRienARegler => 'Nothing left to settle on this note.';

  @override
  String get licenceCopierDemandeTransfert => 'Copy transfer request';

  @override
  String get licenceTransfertTitre => 'Licence from another PC';

  @override
  String get licenceTransfertAide =>
      'Data comes from another PC (new PC, restore). Send the transfer request to the publisher: they send a key for this PC, same end date. Install it below.';

  @override
  String licenceTransfertAlerte(int n) {
    return 'Licence from another PC: $n day(s) left to transfer it';
  }

  @override
  String licenceBandeauTransfert(int n) {
    return 'Licence to transfer: $n d';
  }

  @override
  String get modeAvoir => 'Credit note';

  @override
  String get modeCredit => 'Customer credit';

  @override
  String get modePerte => 'Written off';

  @override
  String get montantAvoir => 'Credit note amount';

  @override
  String get ongletClientsARelancer => 'Customers to chase';

  @override
  String get passerEnPerte => 'Bad debt';

  @override
  String passerEnPerteAide(String montant) {
    return 'The customer will not pay the remaining $montant: written off, the note is closed and its parts archived. Excluded from cash totals.';
  }

  @override
  String get piece => 'Part';

  @override
  String get quantiteRevenue => 'Quantity returned';

  @override
  String surLivrees(int n) {
    return 'of $n delivered on this note';
  }

  @override
  String get recuLe => 'received on';

  @override
  String get releveCompte => 'Statement of account';

  @override
  String get remise => 'Discount';

  @override
  String get remiseAide => '0 = no discount. Shown on the note and invoice.';

  @override
  String get remiseBl => 'Discount on the note';

  @override
  String get remiseEnregistree => 'Discount recorded';

  @override
  String get resteDu => 'Amount due';

  @override
  String get retourAvoir => 'Credit note (nothing remade)';

  @override
  String get retourAvoirAide =>
      'Deducted from what the customer owes; any excess becomes credit.';

  @override
  String get retourClient => 'Customer return';

  @override
  String get retourEnregistre => 'Customer return recorded';

  @override
  String get retourRefabrication => 'Remake the parts';

  @override
  String get retourRefabricationAide =>
      'Remade from the first operation, then redelivered without a new invoice.';

  @override
  String get retourRetouche => 'Rework';

  @override
  String get retourRetoucheAide =>
      'Back to Manufacturing (like an inspection reject), then inspection and redelivery without a new invoice.';

  @override
  String relivreesSansFacture(int n) {
    return '$n to redeliver without invoice';
  }

  @override
  String get sansPrix => 'no price';

  @override
  String get sansPrixAide =>
      'Price set later in Pricing; it is copied to this note before invoicing.';

  @override
  String get total => 'Total';

  @override
  String get totalBrut => 'Gross total';

  @override
  String get tranche0a30 => '0–30 d';

  @override
  String get tranche31a60 => '31–60 d';

  @override
  String get tranche61a90 => '61–90 d';

  @override
  String get trancheplus90 => '> 90 d';

  @override
  String utiliserCredit(String montant) {
    return 'Use credit ($montant)';
  }

  @override
  String get chequesAEncaisser => 'Cheques to cash';

  @override
  String get tuileAideChequesEchus => 'Cheques due, to take to the bank';

  @override
  String get histBlAnnule => 'Delivery note cancelled';

  @override
  String get histChequeEncaisse => 'Cheque cashed';

  @override
  String get histChequeRejete => 'Cheque bounced';

  @override
  String afficherPlus(int n) {
    return 'Show more ($n shown)';
  }

  @override
  String get devisSupprimerBrouillon => 'Delete draft';

  @override
  String devisSupprimerTitre(String numero) {
    return 'Delete quote $numero?';
  }

  @override
  String get devisSupprimerTexte =>
      'The quote is removed from the list. If it replaced an earlier version, that version becomes an editable draft again.';

  @override
  String get devisSupprime => 'Draft deleted';

  @override
  String get effacerRecherche => 'Clear search';

  @override
  String get effacerFiltre => 'Remove this filter';

  @override
  String get effacerFiltres => 'Clear filters';

  @override
  String get rechercherDansListe => 'Search the list…';

  @override
  String get filtreTous => 'All';

  @override
  String get filtreEnRetard => 'Late';

  @override
  String get aucunResultatFiltre =>
      'No results for this search or these filters';

  @override
  String get allerALaPiece => 'Go to the part';

  @override
  String get fichePieceTitre => 'Part sheet';

  @override
  String get alertesAide =>
      'Click a part to go to its place in the program. The calendar changes its due date.';

  @override
  String get changerDelai => 'Change due date';

  @override
  String delaiActuel(String date) {
    return 'Current due date: $date';
  }

  @override
  String nouveauDelai(String date) {
    return 'New due date: $date';
  }

  @override
  String get choisirNouvelleDate => 'Choose the new date';

  @override
  String get delaiCettePiece => 'This part only';

  @override
  String delaiTouteCommande(int n) {
    return 'Whole order ($n parts)';
  }

  @override
  String delaiAussiPropres(int n) {
    return 'Also for the $n lines that have their own due date';
  }

  @override
  String get pourquoi => 'Why?';

  @override
  String get raisonDelaiClient => 'Customer request';

  @override
  String get raisonDelaiMatiere => 'Material late';

  @override
  String get raisonDelaiAtelier => 'Workshop delay';

  @override
  String delaiChange(String numero, String date) {
    return '$numero: new due date $date';
  }

  @override
  String get notifBureauPause => 'The office paused this job';

  @override
  String get notifBureauFin => 'The office finished this job';

  @override
  String get premiereAuControle =>
      '1st part at inspection: wait for the answer';

  @override
  String get pcDemarrer => 'Start';

  @override
  String get pcReprendre => 'Resume';

  @override
  String get pcPause => 'Pause';

  @override
  String get pcTerminer => 'Finish';

  @override
  String get pcDebutEtFin => 'Start and end';

  @override
  String get pcDemarrerTitre => 'Start the job';

  @override
  String get pcReprendreTitre => 'Resume the job';

  @override
  String get pcPauseTitre => 'Pause the job';

  @override
  String get pcTerminerTitre => 'Finish the job';

  @override
  String pcFaitDemarrer(String numero) {
    return '$numero: time is running';
  }

  @override
  String pcFaitPause(String numero) {
    return '$numero: paused';
  }

  @override
  String pcFaitTerminer(String numero) {
    return '$numero: job finished';
  }

  @override
  String pcEnPauseDepuis(String heure) {
    return 'Paused since $heure';
  }

  @override
  String pcEnMarcheDepuis(String heure) {
    return 'Running since $heure';
  }

  @override
  String get pcQuand => 'At what time?';

  @override
  String get pcMaintenant => 'Now';

  @override
  String get pcAutreHeure => 'Other time';

  @override
  String get pcHeureFuture => 'This time has not come yet.';

  @override
  String pcHeureAvant(String heure) {
    return 'Choose a time after $heure (last entry).';
  }

  @override
  String get pcQuantiteBonne => 'Good parts made';

  @override
  String pcResteRevient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n parts not done: they go back to “To assign”.',
      one: '1 part not done: it goes back to “To assign”.',
    );
    return '$_temp0';
  }

  @override
  String get pcTerminerAide =>
      'Time stops. If it was the last operation, the part moves to the next stage.';

  @override
  String get finLeLendemain => 'the next day';

  @override
  String get rechercherTravail => 'No., part, client, worker…';

  @override
  String trouvees(int n) {
    return '$n found';
  }

  @override
  String get aucunDansCetteFile => 'Nothing here for this search';

  @override
  String suiviLimite(int n) {
    return 'The $n most urgent parts are shown. Use the search or filters for the others.';
  }

  @override
  String get etatNonPaye => 'Unpaid';

  @override
  String get etatPartiel => 'Partly paid';

  @override
  String get etatPaye => 'Paid';

  @override
  String get etatPerte => 'Written off';

  @override
  String get etatChequeAttente => 'Cheque pending';

  @override
  String resteAPayer(String montant) {
    return '$montant left';
  }

  @override
  String get rechercherLivraison => 'No., delivery note, customer…';

  @override
  String get toutLivrer => 'All';

  @override
  String get rienLivrer => 'None';

  @override
  String get allerEncaisser => 'Go to payment';

  @override
  String get prixParPiece => 'Price per part';

  @override
  String prixQuantiteTotale(int n) {
    return 'Price for all $n parts';
  }

  @override
  String get prixTotalHt => 'Total price excl. tax (DA)';

  @override
  String prixSoitTotal(String montant, int n) {
    return 'That is $montant excl. tax for $n parts';
  }

  @override
  String prixSoitUnitaire(String montant, int n) {
    return 'That is $montant excl. tax per part (× $n)';
  }

  @override
  String get rechercherAchat => 'Material, supplier, part, PO…';

  @override
  String get rechercherSousTraitance => 'No., customer, supplier…';

  @override
  String get rechercherDevis => 'No., customer, part…';

  @override
  String get actionPointageBureau => 'Time entered at the office (PC)';

  @override
  String get tempsNonSaisiListe =>
      'Parts skipped “without time”: their real cost is incomplete. Check their price in Pricing.';

  @override
  String get rechercheParametres => 'Name, role, machine…';

  @override
  String get historiqueVide => 'No movement yet.';

  @override
  String retirerTitre(String nom) {
    return 'Remove “$nom”?';
  }

  @override
  String get retirerArchive =>
      'Already used: it will be archived. Its history stays and you can reactivate it with “Show archived”.';

  @override
  String get retirerSupprime =>
      'Never used: it will be deleted. You have a few seconds to undo.';

  @override
  String desactiverAppareilTitre(String nom) {
    return 'Disable “$nom”?';
  }

  @override
  String get desactiverAppareilTexte =>
      'This device can no longer connect until you enable it again here.';

  @override
  String get pausePremiere => 'Break: start';

  @override
  String get pauseDerniere => 'Break: end';

  @override
  String get rechercherCourt => 'Search…';

  @override
  String get alertesAppareil => 'Alerts for this computer';

  @override
  String get deconnexionCourt => 'Sign out';

  @override
  String get formeRond => 'Round';

  @override
  String get formeCarre => 'Square';

  @override
  String get formeHexagone => 'Hexagon';

  @override
  String get formePlat => 'Flat';

  @override
  String get formeTube => 'Tube';

  @override
  String get formeTole => 'Sheet / plate';

  @override
  String get formeAutre => 'Other';

  @override
  String get coteDiametre => 'Diameter Ø (mm)';

  @override
  String get coteDiametreExt => 'Outer Ø (mm)';

  @override
  String get coteCote => 'Side (mm)';

  @override
  String get coteEntrePlats => 'Across flats (mm)';

  @override
  String get coteLargeur => 'Width (mm)';

  @override
  String get coteEpaisseur => 'Thickness (mm)';

  @override
  String get dimensionLibre => 'Size description';

  @override
  String get dimensionLibreAide => 'E.g. Angle 40×40×4, raw casting';

  @override
  String nombreDimensions(int n) {
    return '$n sizes';
  }

  @override
  String get sansMatiere => 'No material set';

  @override
  String get stockVide => 'Empty';

  @override
  String get toutesLesFormes => 'All shapes';

  @override
  String get formeStock => 'Shape';

  @override
  String get rechercherMatiere => 'Material, shape…';

  @override
  String get rechercherMachine => 'Machine name, type, worker…';

  @override
  String get anneePrecedente => 'Previous year';

  @override
  String get anneeSuivante => 'Next year';

  @override
  String touteLAnnee(String an) {
    return 'Whole year $an';
  }

  @override
  String get entreDeuxDates => 'From … to …';

  @override
  String get dateDeCommande => 'Order date';

  @override
  String get dateDuDevis => 'Quote date';

  @override
  String get dateDuBl => 'Delivery note date';

  @override
  String livreeLe(String date) {
    return 'Delivered $date';
  }

  @override
  String archiveeLe(String date) {
    return 'Archived $date';
  }

  @override
  String commandeeLe(String date) {
    return 'Ordered $date';
  }

  @override
  String get commandesEnCours => 'In progress';

  @override
  String get commandesTerminees => 'Finished';

  @override
  String get commandesToutes => 'All';

  @override
  String get chercherPartout => 'Search all orders';

  @override
  String get delaiPropre => 'Own deadline';

  @override
  String delaiPropreLe(String date) {
    return 'Deadline: $date';
  }

  @override
  String get enTranches => 'Repeat in batches';

  @override
  String get reparationCourt => 'Repair';

  @override
  String get sectionAAffecter => 'First operation';

  @override
  String get sectionOperationsSuivantes => 'Next operations';

  @override
  String affecterOp(int n) {
    return 'Assign Op. $n';
  }

  @override
  String affecterReste(int n) {
    return 'Assign the rest ($n)';
  }

  @override
  String affecterOpReste(String op, int n) {
    return 'Op. $op: the rest ($n)';
  }

  @override
  String get autresActions => 'Other actions';

  @override
  String get bienDemarrerTitre => 'Getting started';

  @override
  String get bienDemarrerAide =>
      'Follow these steps once. The card goes away when everything is done.';

  @override
  String get bienDemarrerEntreprise => 'Company: name, address, phone';

  @override
  String get bienDemarrerMachines => 'Add your machines';

  @override
  String get bienDemarrerUtilisateurs => 'Add users and their roles';

  @override
  String get bienDemarrerTelephone => 'Connect a phone (QR)';

  @override
  String get bienDemarrerCommande => 'Create the first order';

  @override
  String get bienDemarrerDemo => 'Try the demo first';

  @override
  String get bienDemarrerMasquer => 'Hide';

  @override
  String bienDemarrerFaites(int n) {
    return '$n of 5';
  }

  @override
  String get telSuivi => 'Tracking';

  @override
  String get telMonTravail => 'My work';

  @override
  String get telPlus => 'More';

  @override
  String get telLectureSeule =>
      'View only: ask the manager for the “Edit” right on this screen.';

  @override
  String get telSansEcran => 'Your account has no phone screen yet.';

  @override
  String get telSansEcranAide =>
      'The manager opens one on the PC: Settings → Users → Access.';

  @override
  String telHorsLigne(String h) {
    return 'PC unreachable. This is the list from $h.';
  }

  @override
  String get telHorsLigneVide =>
      'PC unreachable. This screen needs the workshop Wi-Fi.';

  @override
  String get telReponsePerdue =>
      'No answer from the PC. Tap again: the action will not be done twice.';

  @override
  String get telDroitRefuse =>
      'You no longer have this right. Ask the manager.';

  @override
  String get telDejaFait =>
      'The part has already moved on (done on the PC or another phone).';

  @override
  String get telMiseAJourPc => 'Update UsiFlow on the PC to use this screen.';

  @override
  String telEnRetard(int n) {
    return 'Late parts ($n)';
  }

  @override
  String get telAucunRetard => 'No late parts.';

  @override
  String get telMachineLibre => 'Idle';

  @override
  String get telRien => 'Nothing to do here for now.';

  @override
  String get telAffecterA => 'Assign to';

  @override
  String telReste(int n) {
    return '$n left';
  }

  @override
  String telAffectee(String numero, String ouvrier) {
    return '$numero assigned to $ouvrier';
  }

  @override
  String get telAucuneMachine => 'No available machine with a worker.';

  @override
  String get telCommentaire => 'Comment';

  @override
  String get telCommentaires => 'Comments';

  @override
  String get telCommentaireAjoute => 'Comment added';

  @override
  String get telPhoto => 'Photo';

  @override
  String get telPrendrePhoto => 'Take a photo';

  @override
  String get telChoisirPhoto => 'Choose from gallery';

  @override
  String get telPhotoAjoutee => 'Photo attached to the part';

  @override
  String get telPhotoDefaut => 'Photo of the defect';

  @override
  String get telPhotoPrete => 'Photo ready';

  @override
  String get telPhotoImpossible =>
      'Photo not possible. Allow the camera in the phone settings.';

  @override
  String get telControler => 'Inspect';

  @override
  String telAControler(int n) {
    return 'To inspect: $n';
  }

  @override
  String telPretes(int n) {
    return 'Ready: $n';
  }

  @override
  String get telLivrer => 'Deliver';

  @override
  String get telLivrerTitre => 'Record the delivery';

  @override
  String get telClientMasque => 'Client (name hidden)';

  @override
  String accesTitre(String nom) {
    return 'Access for $nom';
  }

  @override
  String get accesBouton => 'Access (PC and phone)';

  @override
  String get accesAide =>
      'The role gives the starting point. Here you set this person only. Every change is logged.';

  @override
  String get accesPc => 'On the PC';

  @override
  String get accesDroits => 'Special rights';

  @override
  String get accesTelephone => 'On the phone';

  @override
  String get accesTelephoneAide =>
      'Pricing, Payment and Quotes show prices: hidden from everyone until you open them here. A PIN code is also needed.';

  @override
  String get accesResponsable => 'The manager keeps every right on the PC.';

  @override
  String get niveauCache => 'Hidden';

  @override
  String get niveauVoir => 'View';

  @override
  String get niveauModifier => 'Edit';

  @override
  String get accesCommeRole => 'Back to the role';

  @override
  String accesEnregistre(String nom) {
    return 'Access for $nom saved';
  }

  @override
  String get accesRegle => 'Custom access';

  @override
  String get actionCommentaire => 'Comment';

  @override
  String get actionPhotoAjoutee => 'Photo added';

  @override
  String get telReconnecter =>
      'Your PIN changed or the session ended. Switch user, then enter your PIN.';

  @override
  String get telPinAbsent =>
      'This account has no PIN. The manager adds one on the PC: Settings → Users.';

  @override
  String get telConnexionPc =>
      'This account signs in through the PC: check the workshop Wi-Fi.';

  @override
  String get demoGrandePrete =>
      'Large demo loaded. To switch account: sign out, then tap an account.';

  @override
  String get demoAncienne =>
      'This demo comes from an older version: it lacks the office accounts or their phone screens. Reload it (your real data stays).';

  @override
  String get demoRecharger => 'Reload demo';

  @override
  String get telPreparer => 'Prepare routing';

  @override
  String get telModifierGamme => 'Edit routing';

  @override
  String get telEnvoyerSuite => 'Send to next stage';

  @override
  String telEnvoyee(String numero) {
    return '$numero sent to the next stage';
  }

  @override
  String get telSansGamme =>
      'No operation entered: the shop floor will not know what to do. Send anyway?';

  @override
  String get telPhotoPlan => 'Photo of the drawing';

  @override
  String get telPhotoPiece => 'Photo of the part';

  @override
  String get telPlanAjoute => 'Drawing added to the part';

  @override
  String get telModifiee =>
      'The part was changed on the PC or by a colleague while you were typing.';

  @override
  String telOperationN(int n) {
    return 'Operation $n';
  }

  @override
  String get telMatierePrete => 'Material ready';

  @override
  String get telMotifRetour => 'Why send it back?';

  @override
  String get telPlusOptions => 'More settings';

  @override
  String get telQueFaire => 'What to do?';

  @override
  String get loginChoisirNom => 'Choose my name from the list';

  @override
  String get loginChercherNom => 'Search a name…';

  @override
  String get demoIncomplete =>
      'Loading the demo stopped before the end: it is empty or incomplete. Reload it in one click.';

  @override
  String demoEchec(String erreur) {
    return 'The demo could not be loaded or removed: $erreur';
  }

  @override
  String get demoAvecTravail =>
      'Real orders exist: remove the demo so it does not mix with your work. Your orders will not be touched.';

  @override
  String get telPersonnes => 'People';

  @override
  String get telClientsMasques => 'Client names are hidden for this account.';

  @override
  String get telLicenceExpiree => 'Licence expired: no new orders or quotes.';

  @override
  String get telChoisirClient => 'Choose the client';

  @override
  String get telDateLivraison => 'Delivery date';

  @override
  String get telPourquoiDelai => 'Reason for the change';

  @override
  String get telChangerDelai => 'Change the due date';

  @override
  String get telEnregistrerEnvoyer => 'Save and send';

  @override
  String get telEnregistrerSeul => 'Save without sending';

  @override
  String telCommandeCreee(String numero) {
    return 'Order $numero created';
  }

  @override
  String telPieceN(int n) {
    return 'Part $n';
  }

  @override
  String get telReparation => 'Repair of a client part';

  @override
  String telStockEnregistre(String q) {
    return 'Stock saved: $q';
  }

  @override
  String get telQuantiteDepart => 'Starting quantity';

  @override
  String get telAvecSousTraitant => 'At subcontractors';

  @override
  String telPrixFixe(String numero) {
    return 'Price set for $numero';
  }

  @override
  String get telAucunPaiement => 'Everything is paid.';

  @override
  String telResteTotal(String montant) {
    return 'Left to collect: $montant';
  }

  @override
  String telPayeSur(String paye, String montant) {
    return 'Paid: $paye of $montant';
  }

  @override
  String get telEcheanceCheque => 'Cheque date';

  @override
  String get telCalculerPrix => 'Suggest the price';

  @override
  String telDevisCree(String numero) {
    return 'Quote $numero created';
  }

  @override
  String get telAPreparer => 'Ready to go';

  @override
  String get telPiecesDuClient => 'Already made for this client';

  @override
  String get telSansPin => 'No PIN code: cannot sign in on the phone yet.';

  @override
  String get telReglerAcces => 'Set access';

  @override
  String get accesMontrePrix => 'shows prices';

  @override
  String pcAMettreAJour(String pc, String ici) {
    return 'The PC still runs version $pc: install $ici on the PC too.';
  }

  @override
  String appareilAMettreAJour(String pc, String ici) {
    return 'The PC runs version $pc: update this device (version $ici).';
  }

  @override
  String tuileAAffecterDetail(int n, int total) {
    return '$n no machine · $total next operations';
  }

  @override
  String compteBl(int n) {
    return '$n DN';
  }

  @override
  String ratees(int n) {
    return '$n part(s)';
  }

  @override
  String erreurQuantiteMax(String piece, int n) {
    return '$piece: $n at most';
  }

  @override
  String prixRebutDeduit(int n, int total) {
    return '$n scrapped part(s), not delivered: the price is for the $total good ones.';
  }

  @override
  String get telChoisirOuvrier => 'Choose the operator';

  @override
  String get telAucunOuvrierAide =>
      'No operator is qualified for this machine. Choose another machine, or add it to an operator in Settings, on the PC.';

  @override
  String telBonjour(String nom) {
    return 'Hello $nom';
  }

  @override
  String telAutresRoles(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n other roles',
      one: '1 other role',
    );
    return '$_temp0';
  }

  @override
  String get telAccueil => 'Home';

  @override
  String get telMesEcrans => 'My screens';

  @override
  String get telMesEcransAide => 'Only what is open to you';

  @override
  String get telScanner => 'Scan';

  @override
  String get telConnecte => 'Connected';

  @override
  String telAEnvoyer(int n) {
    return '$n to send';
  }

  @override
  String get telChercherPiece => 'Search a part, a client…';

  @override
  String get telChercherPieceSeule => 'Search a part…';

  @override
  String get telAFaire => 'To do now';

  @override
  String get telToutFait => 'Nothing is waiting. All up to date.';

  @override
  String get telRetards => 'Late';

  @override
  String telPlusAncienne(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'oldest: $n days',
      one: 'oldest: 1 day',
    );
    return '$_temp0';
  }

  @override
  String get telTitreAffectation => 'To assign';

  @override
  String get telAideAffectation => 'ready, no machine';

  @override
  String get telTitrePreparation => 'To prepare';

  @override
  String get telAidePreparation => 'drawing, routing, stock';

  @override
  String get telTitreAchats => 'To buy';

  @override
  String get telAideAchats => 'missing material';

  @override
  String get telTitreControle => 'To inspect';

  @override
  String get telAideControle => 'finished by operators';

  @override
  String get telTitreLivraison => 'To deliver';

  @override
  String get telAideLivraison => 'inspected, ready';

  @override
  String get telTitreCommandes => 'Orders to confirm';

  @override
  String get telAideCommandes => 'not sent to the workshop yet';

  @override
  String get telTitreSousTraitance => 'Subcontracting';

  @override
  String get telAideSousTraitance => 'to send, or late return';

  @override
  String get telTitreTarification => 'Prices to set';

  @override
  String get telAideTarification => 'inspected, no price';

  @override
  String get telTitrePaiement => 'To collect';

  @override
  String get telAidePaiement => 'unpaid delivery notes';

  @override
  String get telAtelierMaintenant => 'Workshop right now';

  @override
  String get telEnMarche => 'running';

  @override
  String get telEnPauseMin => 'paused';

  @override
  String get telLibres => 'free';

  @override
  String get telEnPanne => 'down';

  @override
  String get telGroupeAtelier => 'Workshop';

  @override
  String get telGroupeCommandes => 'Orders and material';

  @override
  String get telGroupeArgent => 'Money';

  @override
  String get telGroupeReglages => 'Settings';

  @override
  String telRetardJours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get telAujourdhui => 'Today';

  @override
  String telDansJours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String telNbPieces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String get telPlanJoint => 'Drawing attached';

  @override
  String get telPiecesMot => 'parts';

  @override
  String telMinutes(int n) {
    return '$n min';
  }

  @override
  String get telParPiece => 'per part';

  @override
  String get telEnsuite => 'Next';

  @override
  String telMinutesTexte(String m) {
    return '$m min';
  }

  @override
  String demoMasqueeTravail(int n) {
    return 'Hidden: $n order(s) in progress. Demo mode comes back once they are finished or cancelled, so it never mixes with your work.';
  }

  @override
  String get pinSansTelephone => 'Empty: no phone, paper job sheet';

  @override
  String get receptionFournisseurTitre => 'Receive material';

  @override
  String auMaximum(int n) {
    return '$n at most';
  }

  @override
  String tropRecues(int recues, int envoyees) {
    return '$recues entered, but only $envoyees were sent';
  }

  @override
  String get remiseTropGrande =>
      'The discount is more than the delivery note total';

  @override
  String controleReste(int n, int m) {
    return '$n accepted, $m left to inspect';
  }

  @override
  String photoDu(String date) {
    return 'Photo of $date';
  }

  @override
  String voirPhotos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'View $n photos',
      one: 'View photo',
    );
    return '$_temp0';
  }
}
