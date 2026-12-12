// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'UsiFlow';

  @override
  String get actionEnregistrer => 'Enregistrer';

  @override
  String get actionAnnuler => 'Annuler';

  @override
  String get actionFermer => 'Fermer';

  @override
  String get actionModifier => 'Modifier';

  @override
  String get actionSupprimer => 'Supprimer';

  @override
  String get actionArchiver => 'Archiver';

  @override
  String get actionReactiver => 'Réactiver';

  @override
  String get actionAjouter => '+ Ajouter';

  @override
  String get actionContinuer => 'Continuer';

  @override
  String get actionRetour => 'Retour';

  @override
  String get actionReessayer => 'Réessayer';

  @override
  String get actionConfirmer => 'Confirmer';

  @override
  String get actionAnnulerToast => 'Annuler';

  @override
  String get champObligatoire => 'Champ obligatoire';

  @override
  String get marqueObligatoire => '* obligatoire';

  @override
  String get optionnel => 'optionnel';

  @override
  String get oui => 'Oui';

  @override
  String get non => 'Non';

  @override
  String get jamais => 'Jamais';

  @override
  String get langue => 'Langue';

  @override
  String get langueFr => 'Français';

  @override
  String get langueAr => 'العربية';

  @override
  String get langueEn => 'English';

  @override
  String erreurInattendue(String detail) {
    return 'Une erreur est survenue : $detail';
  }

  @override
  String get chargement => 'Chargement…';

  @override
  String get modeTitre => 'Comment cet appareil sera-t-il utilisé ?';

  @override
  String get modeSousTitre =>
      'Ce choix se fait une seule fois. Il peut être changé plus tard depuis Paramètres → Appareils.';

  @override
  String get modeServeur => 'Serveur (PC principal)';

  @override
  String get modeServeurDesc =>
      'Garde la base de données, les plans et la licence. Un seul Serveur par atelier ; les autres appareils s’y connectent par le réseau local, sans internet.';

  @override
  String get modePosteClient => 'Poste client (autre PC du bureau)';

  @override
  String get modePosteClientDesc =>
      'Se connecte au Serveur. Continue à fonctionner hors ligne avec une copie locale et envoie les actions au retour du réseau.';

  @override
  String get modeTelephone => 'Téléphone / tablette d’atelier';

  @override
  String get modeTelephoneDesc =>
      'Pour les ouvriers : connexion par PIN, gros boutons, fonctionne hors ligne.';

  @override
  String get modeUnSeulServeur =>
      'Attention : un seul Serveur par atelier. S’il en existe déjà un, choisissez « Poste client ».';

  @override
  String get assistantTitre => 'Premier démarrage du Serveur';

  @override
  String get assistantSousTitre =>
      'Deux informations suffisent pour commencer. Machines, ouvriers et clients s’ajoutent ensuite dans Paramètres.';

  @override
  String get assistantAtelier => 'Votre atelier';

  @override
  String get nomAtelier => 'Nom de l’atelier';

  @override
  String get assistantResponsable => 'Compte du responsable (administrateur)';

  @override
  String get assistantCreer => 'Créer et ouvrir UsiFlow';

  @override
  String get nom => 'Nom';

  @override
  String get nomComplet => 'Nom et prénom';

  @override
  String get identifiant => 'Identifiant (connexion PC)';

  @override
  String get motDePasse => 'Mot de passe';

  @override
  String get motDePasseConfirmation => 'Confirmer le mot de passe';

  @override
  String get motDePasseConserver => 'Laisser vide pour ne pas changer';

  @override
  String pin(int longueur) {
    return 'PIN téléphone ($longueur chiffres)';
  }

  @override
  String get fonction => 'Fonction (texte libre)';

  @override
  String get roles => 'Rôles';

  @override
  String get fichePapierDefaut => 'Fiche papier par défaut';

  @override
  String get fichePapierDefautAide =>
      'Ouvre l’impression de la fiche suiveuse à chaque affectation. N’empêche pas l’impression pour les autres.';

  @override
  String erreurMotDePasseCourt(int min) {
    return 'Au moins $min caractères.';
  }

  @override
  String get erreurMotsDePasseDifferents =>
      'Les deux mots de passe ne sont pas identiques.';

  @override
  String erreurPin(int longueur) {
    return 'Le PIN doit contenir exactement $longueur chiffres.';
  }

  @override
  String get erreurIdentifiantPris => 'Cet identifiant est déjà utilisé.';

  @override
  String get erreurAucunAcces =>
      'Il faut au moins un moyen de connexion : mot de passe (PC) ou PIN (téléphone).';

  @override
  String get erreurMotDePasseSansIdentifiant =>
      'Un mot de passe PC nécessite un identifiant.';

  @override
  String get erreurAucunRole => 'Choisissez au moins un rôle.';

  @override
  String get connexionServeurTitre => 'Connexion au Serveur';

  @override
  String get connexionServeurSousTitre =>
      'Le Serveur est le PC principal de l’atelier. Il doit être allumé et sur le même réseau (Wi-Fi ou câble).';

  @override
  String get adresseServeur => 'Adresse IP du Serveur';

  @override
  String get adresseServeurExemple => 'ex. 192.168.1.10';

  @override
  String get port => 'Port';

  @override
  String get nomAppareil => 'Nom de cet appareil';

  @override
  String get nomAppareilExemple => 'ex. Téléphone Tour CN 1';

  @override
  String get codeAppairage => 'Code d’appairage';

  @override
  String get codeAppairageAide =>
      'Affiché sur le Serveur : Paramètres → Appareils → Appairer un appareil.';

  @override
  String get testerConnexion => 'Tester la connexion';

  @override
  String serveurTrouve(String atelier) {
    return 'Serveur trouvé : $atelier';
  }

  @override
  String get serveurInjoignable =>
      'Serveur injoignable. Vérifiez l’adresse, le Wi-Fi et que UsiFlow est ouvert sur le Serveur.';

  @override
  String versionIncompatible(String serveur, String local) {
    return 'Versions différentes : mettez à jour UsiFlow sur cet appareil (Serveur : $serveur, appareil : $local).';
  }

  @override
  String get appairer => 'Appairer et synchroniser';

  @override
  String get codeInvalide =>
      'Code d’appairage invalide ou expiré. Générez-en un nouveau sur le Serveur.';

  @override
  String get appareilDesactive =>
      'Cet appareil a été désactivé par le responsable.';

  @override
  String get synchronisationEnCours => 'Synchronisation…';

  @override
  String synchronisationReussie(int lignes) {
    return '$lignes éléments reçus du Serveur.';
  }

  @override
  String get connexionTitre => 'Connexion';

  @override
  String get seConnecter => 'Se connecter';

  @override
  String get erreurIdentifiants => 'Identifiant ou mot de passe incorrect.';

  @override
  String erreurVerrouille(int minutes) {
    return 'Trop d’essais. Réessayez dans $minutes min ou demandez au responsable.';
  }

  @override
  String get erreurCompteArchive => 'Ce compte est archivé.';

  @override
  String erreurPinIncorrect(int restants) {
    return 'PIN incorrect. Encore $restants essai(s).';
  }

  @override
  String get quiEtesVous => 'Qui êtes-vous ?';

  @override
  String get dernier => 'Dernier';

  @override
  String get codePin => 'Code PIN';

  @override
  String get effacer => 'Effacer';

  @override
  String get ok => 'OK';

  @override
  String get aucunUtilisateurPin =>
      'Aucun utilisateur n’a de PIN. Le responsable l’ajoute dans Paramètres → Utilisateurs.';

  @override
  String get changerUtilisateur => 'Changer d’utilisateur';

  @override
  String get deconnexion => 'Se déconnecter';

  @override
  String get rechercher => 'Rechercher : n° commande, pièce, BL, société…';

  @override
  String get rechercheAucun => 'Aucun résultat.';

  @override
  String get rechercheAide =>
      'Résultats pendant la frappe · Entrée ouvre la fiche';

  @override
  String get nouvelleCommande => '+ Nouvelle commande';

  @override
  String serveurActif(int appareils) {
    return 'Serveur actif · $appareils appareil(s) appairé(s)';
  }

  @override
  String get posteConnecte => 'Connecté au Serveur';

  @override
  String get horsLigne => 'Hors ligne';

  @override
  String actionsEnAttente(int n) {
    return '$n action(s) en attente d’envoi';
  }

  @override
  String get toutEstEnvoye => 'Tout est envoyé';

  @override
  String get sauvegardeNonConfiguree => 'Sauvegarde : à configurer';

  @override
  String get moduleAVenirTitre => 'Module en construction';

  @override
  String get moduleAVenir =>
      'Cet écran arrive dans la prochaine phase de construction. La base de données est déjà prête pour lui.';

  @override
  String get accesRefuse => 'Vous n’avez pas accès à cet écran.';

  @override
  String get navTodo => 'À faire maintenant';

  @override
  String get sousTitreTodo => 'Jeudi · ce qui demande une action';

  @override
  String get navSuivi => 'Suivi des pièces';

  @override
  String get sousTitreSuivi => 'Toutes les pièces actives, par étape';

  @override
  String get navCommandes => 'Commandes';

  @override
  String get sousTitreCommandes => 'La société d’abord, puis la pièce';

  @override
  String get navAffectation => 'Affectation';

  @override
  String get sousTitreAffectation => 'Glissez une pièce vers une machine';

  @override
  String get navSaisie => 'Saisie fiche suiveuse';

  @override
  String get sousTitreSaisie =>
      'Fiche papier remplie à la machine, recopiée ici ensuite';

  @override
  String get navAchats => 'Achats';

  @override
  String get sousTitreAchats => 'Matières à acheter, groupées par matière';

  @override
  String get navControle => 'Contrôle';

  @override
  String get sousTitreControle =>
      'Pièces terminées, les plus anciennes et urgentes en premier';

  @override
  String get navTarification => 'Tarification';

  @override
  String get sousTitreTarification =>
      'Pièces acceptées au contrôle : calculer puis fixer le prix';

  @override
  String get navLivraison => 'Livraison & paiement';

  @override
  String get sousTitreLivraison =>
      'BL par client, puis paiements complets ou partiels';

  @override
  String get navArchive => 'Archive';

  @override
  String get sousTitreArchive => 'Pièces livrées et payées';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get sousTitreNotifications =>
      'Pièces rejetées à réaffecter, et alertes';

  @override
  String get navParametres => 'Paramètres';

  @override
  String get sousTitreParametres =>
      'Tout est modifiable, rien n’est figé dans le code';

  @override
  String get tuileAAffecter => 'À affecter';

  @override
  String get tuileAideAAffecter => 'Prêtes, sans machine';

  @override
  String get tuileRejetees => 'Rejetées';

  @override
  String get tuileAideRejetees => 'Retour du contrôle';

  @override
  String get tuileEnRetard => 'En retard';

  @override
  String get tuileAideEnRetard => 'Délai dépassé';

  @override
  String get tuileTempsAVerifier => 'Temps à vérifier';

  @override
  String get tuileAideTempsAVerifier => 'Non saisi ou hors horaires';

  @override
  String get tuileMatiereNonAchetee => 'Matière non achetée';

  @override
  String get tuileAideMatiereNonAchetee => 'En attente des Achats';

  @override
  String get tuileFichesNonRendues => 'Fiches non rendues';

  @override
  String get tuileAideFichesNonRendues => 'Imprimées, pas encore saisies';

  @override
  String get machines => 'Machines';

  @override
  String get aucuneMachine =>
      'Aucune machine pour l’instant. Elles s’ajoutent dans Paramètres → Machines.';

  @override
  String get machineActive => 'En service';

  @override
  String get machineEnPanne => 'En panne';

  @override
  String bienvenue(String nom) {
    return 'Bonjour $nom';
  }

  @override
  String get etapeCommande => 'Commande';

  @override
  String get etapeIngenieur => 'Préparation';

  @override
  String get etapeAchats => 'Achats matière';

  @override
  String get etapeFabrication => 'Fabrication';

  @override
  String get etapeControle => 'Contrôle';

  @override
  String get etapeTarification => 'Tarification';

  @override
  String get etapeLivraison => 'Livraison';

  @override
  String get etapePaiement => 'Paiement';

  @override
  String get etapeArchive => 'Archive';

  @override
  String get roleResponsable => 'Responsable';

  @override
  String get roleIngenieur => 'Ingénieur / Méthodes';

  @override
  String get roleAchats => 'Achats';

  @override
  String get roleOuvrier => 'Ouvrier';

  @override
  String get roleControle => 'Contrôle qualité';

  @override
  String get roleFacturation => 'Tarification / Facturation';

  @override
  String get roleLivraison => 'Livraison';

  @override
  String get droitAdmin => 'Tous les droits (administrateur)';

  @override
  String get droitVoirPrix => 'Voir les prix';

  @override
  String get droitVoirClients => 'Voir les clients';

  @override
  String get droitAffecter => 'Affecter';

  @override
  String get droitRetourArriere => 'Retour arrière';

  @override
  String get droitParametres => 'Paramètres';

  @override
  String get motifPanne => 'Panne';

  @override
  String get motifManqueMatiere => 'Manque matière';

  @override
  String get motifReglage => 'Réglage';

  @override
  String get motifAttenteControle => 'Attente contrôle';

  @override
  String get motifPause => 'Pause';

  @override
  String get motifCoupure => 'Coupure électrique';

  @override
  String get motifCoteHorsTolerance => 'Cote hors tolérance';

  @override
  String get motifEtatSurface => 'État de surface';

  @override
  String get motifConfirmeParErreur => 'Confirmé par erreur';

  @override
  String get motifErreurSaisie => 'Erreur de saisie';

  @override
  String get motifDemandeClient => 'Demande du client';

  @override
  String get motifAutre => 'Autre';

  @override
  String get prioriteUrgente => 'Urgente';

  @override
  String get prioriteNormale => 'Normale';

  @override
  String get prioriteBasse => 'Basse';

  @override
  String get ongletUtilisateurs => 'Utilisateurs';

  @override
  String get ongletRoles => 'Rôles';

  @override
  String get ongletAppareils => 'Appareils';

  @override
  String get ongletMachines => 'Machines';

  @override
  String get ongletEtapes => 'Étapes';

  @override
  String get ongletMotifs => 'Motifs';

  @override
  String get ongletTarification => 'Tarification';

  @override
  String get ongletNumerotation => 'Numérotation';

  @override
  String get ongletEntreprise => 'Entreprise';

  @override
  String get colNom => 'Nom';

  @override
  String get colFonction => 'Fonction';

  @override
  String get colRoles => 'Rôles';

  @override
  String get colConnexion => 'Connexion';

  @override
  String get colEtat => 'État';

  @override
  String get colType => 'Type';

  @override
  String get colDerniereSynchro => 'Dernière synchro';

  @override
  String get etatActif => 'Actif';

  @override
  String get etatArchive => 'Archivé';

  @override
  String get etatDesactive => 'Désactivé';

  @override
  String get connexionPc => 'PC';

  @override
  String get connexionPin => 'PIN';

  @override
  String get afficherArchives => 'Afficher les archivés';

  @override
  String get nouvelUtilisateur => 'Nouvel utilisateur';

  @override
  String get modifierUtilisateur => 'Modifier l’utilisateur';

  @override
  String get regleSuppression =>
      'Un utilisateur sans historique est supprimé ; avec historique il est archivé (ses pièces et temps restent à son nom).';

  @override
  String get dernierAdmin =>
      'Impossible : c’est le dernier responsable actif. Donnez d’abord le rôle Responsable à quelqu’un d’autre.';

  @override
  String get pasSoiMeme =>
      'Vous ne pouvez pas archiver ou supprimer votre propre compte.';

  @override
  String utilisateurEnregistre(String nom) {
    return 'Utilisateur enregistré : $nom';
  }

  @override
  String utilisateurSupprime(String nom) {
    return 'Utilisateur supprimé : $nom';
  }

  @override
  String utilisateurArchive(String nom) {
    return 'Utilisateur archivé : $nom';
  }

  @override
  String utilisateurReactive(String nom) {
    return 'Utilisateur réactivé : $nom';
  }

  @override
  String get aucunUtilisateur => 'Aucun utilisateur.';

  @override
  String get rolesAide =>
      'Les 7 rôles de base sont des modèles modifiables. La fonction affichée est libre ; les droits viennent du rôle.';

  @override
  String get nouveauRole => 'Nouveau rôle (nom libre)';

  @override
  String get creerRole => '+ Créer le rôle';

  @override
  String get nomRole => 'Nom du rôle';

  @override
  String get rolePersonnalise => 'personnalisé';

  @override
  String get roleSysteme =>
      'Tous les droits, non modifiables (le responsable doit toujours pouvoir tout gérer).';

  @override
  String get etapesVisibles => 'Voir les étapes';

  @override
  String get etapesConfirmables => 'Confirmer les étapes';

  @override
  String get droitsGlobaux => 'Droits';

  @override
  String roleUtilisePar(int n) {
    return 'Utilisé par $n utilisateur(s)';
  }

  @override
  String get roleEnregistre => 'Rôle enregistré';

  @override
  String get roleSupprime => 'Rôle supprimé';

  @override
  String get roleArchive => 'Rôle archivé (encore lié à un historique)';

  @override
  String get roleUtiliseImpossible =>
      'Ce rôle est encore attribué à des utilisateurs actifs.';

  @override
  String get appairerAppareil => 'Appairer un appareil';

  @override
  String codeAffiche(String code, int minutes) {
    return 'Code : $code · valable $minutes min';
  }

  @override
  String get codeAppairageExplication =>
      'Sur le téléphone ou le poste client, choisissez son mode puis saisissez l’adresse et ce code.';

  @override
  String get adresseCeServeur => 'Adresse de ce Serveur';

  @override
  String get aucunAppareil => 'Aucun appareil appairé.';

  @override
  String get typeTelephone => 'Téléphone';

  @override
  String get typePosteClient => 'Poste client';

  @override
  String get typePosteAdmin => 'Poste admin';

  @override
  String get typeServeur => 'Serveur';

  @override
  String get desactiverAppareil => 'Désactiver';

  @override
  String get activerAppareil => 'Activer';

  @override
  String get appareilDesactiveOk =>
      'Appareil désactivé : il ne pourra plus synchroniser.';

  @override
  String get modificationSurServeur =>
      'Lecture seule sur ce poste : les modifications se font sur le Serveur. L’envoi depuis les postes clients arrive avec le module de synchronisation complète.';

  @override
  String get synchroniserMaintenant => 'Synchroniser maintenant';

  @override
  String get pieceSuivante => 'PIÈCE SUIVANTE';

  @override
  String get aucunePiece => 'Aucune pièce dans votre file pour le moment.';

  @override
  String get aucunePieceAide =>
      'Le responsable affecte les pièces depuis le PC. Elles apparaîtront ici à la prochaine synchronisation.';

  @override
  String get scannerFiche => 'Scanner une fiche (QR)';

  @override
  String get connecteAuPc => 'Connecté au PC';

  @override
  String get actionDesactiver => 'Désactiver';

  @override
  String get actionFusionner => 'Fusionner avec…';

  @override
  String get actionRenommer => 'Renommer';

  @override
  String get monter => 'Monter';

  @override
  String get descendre => 'Descendre';

  @override
  String get libelle => 'Libellé';

  @override
  String get telephone => 'Téléphone';

  @override
  String get email => 'E-mail';

  @override
  String get adresse => 'Adresse';

  @override
  String get erreurNombre => 'Nombre invalide';

  @override
  String get erreurValeurNegative => 'La valeur ne peut pas être négative';

  @override
  String get ongletClients => 'Clients';

  @override
  String get modificationPartielleSurPoste =>
      'Sur ce poste, vous pouvez modifier Machines, Clients, Étapes et Motifs. Utilisateurs, Rôles et Appareils se modifient sur le Serveur.';

  @override
  String get nouvelleMachine => 'Nouvelle machine';

  @override
  String get modifierMachine => 'Modifier la machine';

  @override
  String get aideMachines =>
      'Chaque machine a ses ouvriers habilités : seuls eux pourront y être affectés. Une machine déjà utilisée est archivée, jamais effacée.';

  @override
  String get nomMachine => 'Nom de la machine';

  @override
  String get nomMachineAide =>
      'Tel que les ouvriers l’appellent (ex. Tour CN 1)';

  @override
  String get typeMachine => 'Type';

  @override
  String get typeMachineAide => 'Choisissez ou tapez votre propre type';

  @override
  String get typesMachineSuggeres =>
      'Tour CN|Tour conventionnel|Centre d’usinage|Fraiseuse CN|Fraiseuse conventionnelle|Rectifieuse|Perceuse|Électroérosion';

  @override
  String get commandeNumerique => 'Commande numérique';

  @override
  String get commandeNumeriqueAide => 'Ex. Fanuc 0i-TF. Vide = conventionnelle';

  @override
  String get tauxHoraire => 'Taux horaire';

  @override
  String get tauxHoraireAide =>
      'Sert au calcul du prix. Aucune valeur par défaut.';

  @override
  String get tauxNonSaisi => 'Taux non saisi';

  @override
  String tauxParHeure(String taux) {
    return '$taux DA/h';
  }

  @override
  String get ouvriersMachine => 'Ouvriers habilités';

  @override
  String get ouvriersMachineAide =>
      'Les ouvriers qui savent travailler sur cette machine.';

  @override
  String get aucunOuvrierMachine => 'Aucun ouvrier habilité';

  @override
  String get declarerPanne => 'Déclarer en panne';

  @override
  String get remettreEnService => 'Remettre en service';

  @override
  String machineEnregistree(String nom) {
    return 'Machine « $nom » enregistrée';
  }

  @override
  String machineDeclareeEnPanne(String nom) {
    return '« $nom » déclarée en panne';
  }

  @override
  String machineRemiseEnService(String nom) {
    return '« $nom » remise en service';
  }

  @override
  String machineSupprimee(String nom) {
    return 'Machine « $nom » supprimée (jamais utilisée)';
  }

  @override
  String machineArchivee(String nom) {
    return 'Machine « $nom » archivée (son historique est conservé)';
  }

  @override
  String get erreurMachineNomPris => 'Une machine porte déjà ce nom';

  @override
  String get machinesOuvrier => 'Machines de cet ouvrier';

  @override
  String get machinesOuvrierAide =>
      'Cochez les machines sur lesquelles il peut travailler.';

  @override
  String get machinesOuvrierAucune =>
      'Aucune machine : ajoutez-les dans l’onglet Machines.';

  @override
  String get nouveauClient => 'Nouveau client';

  @override
  String get modifierClient => 'Modifier le client';

  @override
  String get aideClients =>
      'Informations fiscales facultatives. Un client avec des commandes est archivé, jamais effacé. Doublon (« SARL X » et « X ») : utilisez Fusionner.';

  @override
  String get aucunClient => 'Aucun client.';

  @override
  String get rechercherClient => 'Société, téléphone, NIF…';

  @override
  String get societe => 'Société';

  @override
  String get margePropre => 'Marge propre à ce client';

  @override
  String get margePropreAide => 'Vide = marge de la méthode de tarification';

  @override
  String margeClient(String pct) {
    return 'Marge $pct %';
  }

  @override
  String get infosFiscales => 'Informations fiscales';

  @override
  String get infosFiscalesAide =>
      'Facultatives : remplies seulement si vous faites des factures officielles.';

  @override
  String get articleImposition => 'Article d’imposition';

  @override
  String get contacts => 'Contacts';

  @override
  String get ajouterContact => 'Ajouter un contact';

  @override
  String get aucunContact => 'Aucun contact (facultatif).';

  @override
  String nombreCommandes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n commandes',
      one: '1 commande',
      zero: 'Aucune commande',
    );
    return '$_temp0';
  }

  @override
  String clientEnregistre(String nom) {
    return 'Client « $nom » enregistré';
  }

  @override
  String clientSupprime(String nom) {
    return 'Client « $nom » supprimé (aucun document)';
  }

  @override
  String clientArchive(String nom) {
    return 'Client « $nom » archivé (ses documents sont conservés)';
  }

  @override
  String get erreurClientDoublon =>
      'Ce client existe déjà (même nom). Modifiez-le ou utilisez Fusionner.';

  @override
  String get erreurFusionIdentique => 'Choisissez un autre client';

  @override
  String fusionnerTitre(String nom) {
    return 'Fusionner « $nom » avec…';
  }

  @override
  String get fusionnerAide =>
      'Ses commandes, contacts, pièces et paiements passent au client choisi. Il disparaît des listes mais reste dans l’historique.';

  @override
  String clientsFusionnes(String source, String cible) {
    return '« $source » fusionné dans « $cible »';
  }

  @override
  String get aideEtapes =>
      'Renommez, réordonnez ou n’utilisez pas une étape selon votre atelier. Commande, Fabrication et Contrôle sont verrouillées. Étape non obligatoire = peut être sautée pour une pièce.';

  @override
  String get etapeVerrouillee =>
      'Étape verrouillée : toujours utilisée et obligatoire';

  @override
  String get etapeUtilisee => 'Utilisée';

  @override
  String get etapeObligatoire => 'Obligatoire';

  @override
  String get renommerEtape => 'Renommer l’étape';

  @override
  String get renommerEtapeAide =>
      'Laissez vide pour revenir au nom traduit d’origine.';

  @override
  String get erreurEtapeVerrouillee => 'Cette étape est verrouillée';

  @override
  String get erreurOrdreEtapes =>
      'Ordre impossible : Commande reste en premier, Archive en dernier, Fabrication avant Contrôle.';

  @override
  String get aideMotifs =>
      'Ces listes sont proposées à l’ouvrier (pause), au contrôleur (rejet), au retour arrière et à l’annulation. Un motif désactivé n’est plus proposé mais reste dans l’historique.';

  @override
  String get typeMotifPause => 'Pause';

  @override
  String get typeMotifRejet => 'Rejet';

  @override
  String get typeMotifRetour => 'Retour arrière';

  @override
  String get typeMotifAnnulation => 'Annulation';

  @override
  String get nouveauMotif => 'Nouveau motif…';

  @override
  String get aucunMotif => 'Aucun motif dans cette liste.';

  @override
  String get motifDesactive => 'Désactivé : n’est plus proposé';

  @override
  String get renommerMotif => 'Renommer le motif';

  @override
  String get renommerMotifAide =>
      'Laissez vide pour revenir au libellé traduit d’origine.';

  @override
  String get erreurMotifDoublon => 'Ce motif existe déjà';

  @override
  String get badgeMetier => 'Votre métier dans UsiFlow (selon vos rôles)';
}
