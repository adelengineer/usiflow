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
  String get santeOnglet => 'Santé et assistance';

  @override
  String get santeTitre => 'Contrôle de santé';

  @override
  String get santeAide =>
      'Fait à chaque démarrage. UsiFlow prévient ici et en haut de l\'écran avant qu\'un problème n\'arrête le travail.';

  @override
  String get santeRefaire => 'Vérifier maintenant';

  @override
  String get santeEnCours => 'Vérification en cours…';

  @override
  String get santeBase => 'Base de données';

  @override
  String get santeBaseOk => 'Intacte';

  @override
  String get santeBaseInconnue =>
      'Pas encore vérifiée. Réessayez dans un instant.';

  @override
  String get santeBaseKo =>
      'La base est endommagée. Arrêtez la saisie, puis restaurez la dernière sauvegarde dans Paramètres → Sauvegarde sur le PC Serveur.';

  @override
  String get santeBaseKoClient =>
      'Les données de cet appareil sont endommagées. Arrêtez la saisie sur cet appareil et prévenez le responsable. Le PC Serveur n\'est pas concerné.';

  @override
  String get santeBaseKoCourt => 'Base endommagée';

  @override
  String get santeEspace => 'Place libre sur le disque';

  @override
  String santeEspaceLibre(String taille) {
    return '$taille libres';
  }

  @override
  String get santeEspaceInconnu => 'Taille inconnue sur cet appareil';

  @override
  String santeEspaceFaible(String taille) {
    return 'Il ne reste que $taille sur le disque. Supprimez des fichiers inutiles : sans place, UsiFlow ne peut plus enregistrer ni sauvegarder.';
  }

  @override
  String get santeEspaceCourt => 'Disque presque plein';

  @override
  String get santeSauvegarde => 'Dernière sauvegarde';

  @override
  String get santeSauvegardeAucune =>
      'Aucune pour l\'instant. La première se fait toute seule, une minute après le démarrage.';

  @override
  String get rapportTitre => 'Rapport d\'erreur';

  @override
  String get rapportBouton => 'Envoyer un rapport d\'erreur';

  @override
  String get rapportCarteAide =>
      'Un problème dans UsiFlow ? Ce bouton réunit les détails techniques dans un seul fichier à envoyer à votre support.';

  @override
  String get rapportDescription => 'Que s\'est-il passé ?';

  @override
  String get rapportConfidentialite =>
      'Le fichier ne contient ni nom de client, ni prix, ni plan, ni clé de licence, ni mot de passe. Il contient le texte que vous écrivez ci-dessus. Rien ne part sans vous.';

  @override
  String get rapportVoir => 'Voir le contenu';

  @override
  String get rapportCreer => 'Créer le fichier';

  @override
  String get rapportPartager => 'Partager le fichier';

  @override
  String rapportPret(String nom) {
    return 'Fichier prêt : $nom. Joignez-le à votre message au support (WhatsApp ou email).';
  }

  @override
  String get rapportOuvrirDossier => 'Ouvrir le dossier';

  @override
  String rapportEchec(String detail) {
    return 'Le fichier n\'a pas pu être créé : $detail';
  }

  @override
  String get secoursTitre => 'UsiFlow ne peut pas ouvrir ses données';

  @override
  String get secoursEndommagee =>
      'La base est endommagée (coupure de courant, disque qui s\'abîme…). Vos sauvegardes sont à part : choisissez la plus récente.';

  @override
  String get secoursEndommageeClient =>
      'Les données de cet appareil sont endommagées. Le travail déjà envoyé au PC Serveur n\'est pas perdu. Créez un rapport et contactez votre support.';

  @override
  String get secoursAutre =>
      'Fermez UsiFlow puis rouvrez-le. Si le message revient, créez un rapport et contactez votre support. N\'effacez rien.';

  @override
  String secoursAucuneCopie(String dossier) {
    return 'Aucune sauvegarde trouvée dans : $dossier';
  }

  @override
  String get secoursAutreDossier => 'Chercher dans un autre dossier';

  @override
  String get secoursPerte =>
      'Ce qui a été saisi après cette copie sera à refaire, sauf ce que les téléphones et les postes peuvent rendre. La base actuelle est gardée à côté.';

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
      'Les deux mots de passe sont différents.';

  @override
  String erreurPin(int longueur) {
    return 'Le PIN doit contenir exactement $longueur chiffres.';
  }

  @override
  String get erreurIdentifiantPris => 'Cet identifiant est déjà utilisé.';

  @override
  String get erreurAucunAcces =>
      'Il faut un mot de passe (PC) ou un PIN (téléphone). Seul un ouvrier sans téléphone peut s\'en passer.';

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
  String get rechercher => 'N°, pièce, BL, société…';

  @override
  String get rechercheAucun => 'Aucun résultat.';

  @override
  String get rechercheAide =>
      'Entrée ou clic : aller à la pièce · ⓘ : ouvrir sa fiche';

  @override
  String get nouvelleCommande => 'Nouvelle commande';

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
  String get sousTitreTodo => 'Ce qui demande une action maintenant';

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
      'Démarrer, arrêter ou recopier le temps d\'un ouvrier sans téléphone';

  @override
  String get navAchats => 'Achats';

  @override
  String get sousTitreAchats => 'Matières à acheter, pièce par pièce';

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
  String get nouveauRole => 'Nouveau rôle';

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
      'Le responsable affecte les pièces. Elles apparaîtront ici à la prochaine synchronisation.';

  @override
  String get scannerFiche => 'Scanner une fiche';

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

  @override
  String get navPreparation => 'Préparation';

  @override
  String get sousTitrePreparation => 'Gamme, brut et matière de chaque pièce';

  @override
  String get erreurEtapeIntrouvable => 'Étape introuvable';

  @override
  String get erreurDejaDerniere => 'La pièce est déjà à la dernière étape';

  @override
  String get erreurDejaPremiere => 'La pièce est déjà à la première étape';

  @override
  String get erreurMotifObligatoire => 'Le motif est obligatoire';

  @override
  String get erreurQuantite => 'Quantité invalide';

  @override
  String get erreurAchatObligatoire =>
      'Saisissez d’abord la quantité de matière achetée';

  @override
  String get erreurFabricationNonTerminee =>
      'Toutes les opérations ne sont pas terminées (sur PC : « Passer sans temps »)';

  @override
  String get erreurPrixObligatoire => 'Fixez d’abord le prix';

  @override
  String get erreurMachineEnPanne => 'Cette machine est en panne';

  @override
  String get erreurOuvrierNonHabilite =>
      'Cet ouvrier n’est pas habilité sur cette machine';

  @override
  String get erreurAffectationTerminee =>
      'Ce travail est déjà terminé ou retiré';

  @override
  String get erreurPasEnCours => 'Ce travail n’est pas en cours';

  @override
  String get erreurDejaEnCours => 'Ce travail est déjà en cours';

  @override
  String get erreurLivraisonServeurSeul =>
      'Le bon de livraison se crée sur le Serveur (numérotation unique)';

  @override
  String get erreurRienALivrer => 'Aucune quantité à livrer';

  @override
  String get erreurHeures => 'L’heure de fin doit être après l’heure de début';

  @override
  String get erreurCommandeSansClient => 'Choisissez le client';

  @override
  String get erreurCommandeSansLigne => 'Ajoutez au moins une pièce';

  @override
  String get erreurDelai =>
      'Le délai ne peut pas être avant la date de commande';

  @override
  String get erreurDelaiManquant => 'Choisissez le délai de livraison';

  @override
  String get erreurMatiereNomPris => 'Une matière porte déjà ce nom';

  @override
  String get erreurNumeroDescendant =>
      'Le numéro doit être plus grand que le dernier utilisé (on ne réutilise jamais un numéro)';

  @override
  String get motifObligatoireAide =>
      'Choisissez un motif ou écrivez-le : il reste dans l’historique.';

  @override
  String get precision => 'Précision';

  @override
  String get retourArriere => 'Retour arrière';

  @override
  String get retourFait => 'Pièce renvoyée à l’étape précédente';

  @override
  String get matiereClientCourt => 'Matière client';

  @override
  String get tempsNonSaisi => 'Temps non saisi';

  @override
  String get quantite => 'Quantité';

  @override
  String get quantiteFaite => 'Quantité faite';

  @override
  String get quantiteAcceptee => 'Acceptée';

  @override
  String get quantiteLivree => 'Livrée';

  @override
  String get delai => 'Délai';

  @override
  String get reference => 'Référence';

  @override
  String get brut => 'Brut';

  @override
  String get brutAide => 'Ex. Rond Ø40 × 120, 42CrMo4';

  @override
  String get tempsReel => 'Temps réel';

  @override
  String minutes(String m) {
    return '$m min';
  }

  @override
  String get historique => 'Historique';

  @override
  String get systeme => 'Système';

  @override
  String get numero => 'N°';

  @override
  String get colonneEtape => 'Étape';

  @override
  String get designation => 'Désignation';

  @override
  String get prioriteLibelle => 'Priorité';

  @override
  String get rechercherPiece => 'N°, pièce, client…';

  @override
  String pieceAvancee(String numero) {
    return '$numero → étape suivante';
  }

  @override
  String get etapeSuivante => 'Étape suivante';

  @override
  String get aucunePieceEtape => 'Aucune pièce à cette étape.';

  @override
  String get aucunePieceActive =>
      'Aucune pièce en cours. Créez une commande pour commencer.';

  @override
  String get valider => 'Valider';

  @override
  String get enregistre => 'Enregistré';

  @override
  String get aucune => 'Aucune';

  @override
  String get indifferent => 'Indifférent';

  @override
  String get actionPreparation => 'Gamme préparée';

  @override
  String get actionAffectation => 'Affectée à une machine';

  @override
  String get actionAffectationRetouche => 'Affectée pour retouche';

  @override
  String get actionFinPointage => 'Travail terminé (pointage)';

  @override
  String get actionControleConforme => 'Contrôle conforme';

  @override
  String get actionControleRejet => 'Contrôle : rejet';

  @override
  String get actionLivraison => 'Livrée (BL)';

  @override
  String get rechercherCommande => 'N°, client, BC, pièce…';

  @override
  String get aucuneCommande =>
      'Aucune commande. Cliquez sur « Nouvelle commande ».';

  @override
  String get numeroProvisoire => 'N° provisoire';

  @override
  String nombrePieces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pièces',
      one: '1 pièce',
      zero: 'aucune pièce',
    );
    return '$_temp0';
  }

  @override
  String get commandeTerminee => 'Terminée';

  @override
  String commandeValidee(String numero) {
    return 'Commande $numero validée';
  }

  @override
  String validerCommande(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Valider $n pièces',
      one: 'Valider 1 pièce',
    );
    return '$_temp0';
  }

  @override
  String get commandeCreee => 'Commande créée';

  @override
  String get contact => 'Contact';

  @override
  String get matiereClient => 'Matière fournie par le client';

  @override
  String get matiereClientAide => 'L’étape Achats sera sautée';

  @override
  String get etapeSociete => '1. Société';

  @override
  String get etapePieces => '2. Pièces';

  @override
  String get ajouterPiece => 'Ajouter une pièce';

  @override
  String get creerCommande => 'Créer la commande';

  @override
  String get suggestionsClient =>
      'Les pièces déjà faites pour ce client sont proposées';

  @override
  String get aidePreparation =>
      'Décrivez les opérations dans l’ordre (ex. Tournage, Fraisage) et le brut. Le répartiteur choisira la machine de chaque opération.';

  @override
  String get gamme => 'Gamme';

  @override
  String get gammeEnregistree => 'Gamme enregistrée';

  @override
  String get matiere => 'Matière';

  @override
  String get operations => 'Opérations';

  @override
  String get operationsAide =>
      'Une ligne par opération. Vide = une seule opération « Usinage ».';

  @override
  String get operationExemple => 'Ex. Tournage ébauche';

  @override
  String get ajouterOperation => 'Ajouter une opération';

  @override
  String get operationTerminee => 'Terminée';

  @override
  String get operationEnCours => 'En cours';

  @override
  String get operationParDefaut => 'Usinage';

  @override
  String get aideAchats =>
      'Saisissez la quantité réellement achetée : elle sert au coût réel.';

  @override
  String get aucunAchat => 'Aucune matière à acheter.';

  @override
  String get matiereAchetee => 'Matière achetée';

  @override
  String get quantiteAchetee => 'Quantité achetée';

  @override
  String get uniteKg => 'kg';

  @override
  String get uniteM => 'm';

  @override
  String get unitePiece => 'pièce';

  @override
  String get fournisseur => 'Fournisseur';

  @override
  String get prixAchatTotal => 'Prix total payé';

  @override
  String get prixAchatAide => 'Facultatif';

  @override
  String get aideControle =>
      'Contrôle à 100 % ou par échantillon. Une quantité rejetée renvoie la pièce en Fabrication pour retouche (motif obligatoire).';

  @override
  String get aucunControle => 'Aucune pièce à contrôler.';

  @override
  String get controler => 'Contrôler';

  @override
  String get controle100 => '100 %';

  @override
  String get controleEchantillon => 'Échantillon';

  @override
  String get quantiteControlee => 'Quantité contrôlée';

  @override
  String get quantiteRejetee => 'Quantité rejetée';

  @override
  String get motifRejet => 'Motif du rejet';

  @override
  String get rejetRetourFabrication =>
      'La pièce retournera en Fabrication et apparaîtra dans Notifications pour être réaffectée.';

  @override
  String get rejeter => 'Rejeter';

  @override
  String get controleConforme => 'Contrôle enregistré : conforme';

  @override
  String get controleRejete =>
      'Rejet enregistré : la pièce retourne en Fabrication';

  @override
  String faiteAcceptee(int faite, int acceptee) {
    return 'Faites : $faite · Acceptées : $acceptee';
  }

  @override
  String get aideTarification =>
      'Le prix unitaire est décidé par vous. Le temps réel pointé est affiché pour vous aider.';

  @override
  String get fixerPrix => 'Fixer le prix';

  @override
  String get prixUnitaire => 'Prix unitaire HT (DA)';

  @override
  String get prixUnitaireDa => 'Prix par pièce (DA)';

  @override
  String get prixUnitaireAide => 'Hors taxes';

  @override
  String get prixNonSaisi => 'Prix non saisi';

  @override
  String get aucuneArchive => 'Aucune pièce archivée.';

  @override
  String aAffecterTitre(int n) {
    return 'À affecter ($n)';
  }

  @override
  String piecesRejetees(int n) {
    return 'Pièces rejetées à réaffecter ($n)';
  }

  @override
  String get rienAAffecter => 'Tout est affecté.';

  @override
  String get aucuneRejetee => 'Aucune pièce rejetée.';

  @override
  String get rejetee => 'Rejetée';

  @override
  String get affecter => 'Affecter';

  @override
  String get affectationFaite => 'Pièce mise dans la file de la machine';

  @override
  String get machine => 'Machine';

  @override
  String get ouvrier => 'Ouvrier';

  @override
  String get enPremier => 'En premier';

  @override
  String get enPremierAide => 'Passe devant la file (urgence)';

  @override
  String get fileVide => 'File vide';

  @override
  String get enCours => 'En cours';

  @override
  String get enPause => 'En pause';

  @override
  String get enFile => 'En file';

  @override
  String get retouche => 'Retouche';

  @override
  String get retirerDeLaFile => 'Retirer de la file';

  @override
  String get aideSaisie =>
      'Pour un ouvrier sans téléphone (ou téléphone éteint) : démarrez, mettez en pause ou terminez son travail ici, ou recopiez sa fiche papier avec « Début et fin ». Le temps est compté pour l\'ouvrier.';

  @override
  String fichesASaisir(int n) {
    return 'Travaux sur les machines ($n)';
  }

  @override
  String get aucuneFiche => 'Aucun travail en file.';

  @override
  String get saisirFiche => 'Saisir la fiche';

  @override
  String get pointeSurTelephone => 'Pointé sur téléphone';

  @override
  String get ficheSaisie => 'Fiche saisie';

  @override
  String get debut => 'Début';

  @override
  String get fin => 'Fin';

  @override
  String get passerSansTemps => 'Passer sans temps';

  @override
  String get passerSansTempsAide =>
      'Pour une pièce terminée dont le temps n’a pas été pointé : elle passe au Contrôle, marquée « temps non saisi ».';

  @override
  String get sansTempsAvertissement =>
      'Le temps réel de cette pièce sera inconnu : les rapports de temps et le coût réel seront faux pour elle. Cette action est enregistrée dans l’historique.';

  @override
  String get jaiCompris => 'J’ai compris';

  @override
  String get ongletALivrer => 'À livrer';

  @override
  String get ongletBons => 'Bons de livraison';

  @override
  String get ongletAEncaisser => 'À encaisser';

  @override
  String get rienALivrer => 'Rien à livrer pour le moment.';

  @override
  String get blSurServeur =>
      'Les bons de livraison se créent sur le Serveur (numérotation unique). Ici, vous pouvez les consulter.';

  @override
  String disponibleSur(int dispo, int total) {
    return '$dispo prêtes / $total';
  }

  @override
  String get aLivrer => 'À livrer';

  @override
  String get recuPar => 'Reçu par';

  @override
  String get creerBl => 'Créer le BL';

  @override
  String blCree(String numero) {
    return 'Bon de livraison $numero créé';
  }

  @override
  String get aucunBl => 'Aucun bon de livraison.';

  @override
  String get rienAEncaisser => 'Rien à encaisser.';

  @override
  String get marquerPayee => 'Payée';

  @override
  String marqueePayee(String numero) {
    return '$numero payée → archivée';
  }

  @override
  String ensuite(int n) {
    return 'ENSUITE ($n)';
  }

  @override
  String get pasCommence => 'Pas commencé';

  @override
  String get debutBouton => 'DÉBUT';

  @override
  String get repriseBouton => 'REPRISE';

  @override
  String get pauseBouton => 'PAUSE';

  @override
  String get finBouton => 'FIN';

  @override
  String get pourquoiPause => 'Pourquoi la pause ?';

  @override
  String get combienFaites => 'Combien de pièces bonnes ?';

  @override
  String get travailTermine => 'Travail terminé';

  @override
  String get vueKanban => 'Kanban';

  @override
  String get vueTableau => 'Tableau';

  @override
  String get ongletMatieres => 'Matières';

  @override
  String get aideEntreprise =>
      'Ces informations apparaîtront sur les bons de livraison et factures. Tout est facultatif.';

  @override
  String get aideNumerotation =>
      'Les numéros sont donnés par le Serveur seulement. Si vous aviez déjà une numérotation (carnet, ancien logiciel), indiquez le dernier numéro utilisé cette année : on continue après. On ne peut jamais redescendre.';

  @override
  String get serieCommandes => 'Commandes';

  @override
  String get serieBl => 'Bons de livraison';

  @override
  String get serieFactures => 'Factures';

  @override
  String prochainNumero(String numero) {
    return 'Prochain : $numero';
  }

  @override
  String get prefixe => 'Préfixe';

  @override
  String get reprendreNumerotation => 'Reprendre une numérotation';

  @override
  String get dernierNumeroUtilise => 'Dernier numéro utilisé cette année';

  @override
  String get dernierNumeroAide => 'Ex. 154 → la prochaine sera 155';

  @override
  String get aideMatieres =>
      'Vos nuances et leur dernier prix connu (DA par kg ou par mètre). Aucun prix par défaut. Une matière désactivée reste dans l’historique.';

  @override
  String get nouvelleMatiere => 'Nouvelle matière';

  @override
  String get modifierMatiere => 'Modifier la matière';

  @override
  String get aucuneMatiere => 'Aucune matière.';

  @override
  String get nomMatiere => 'Nuance';

  @override
  String get nomMatiereAide => 'Ex. 42CrMo4, C45, Inox 304L, AlMg3';

  @override
  String get forme => 'Forme';

  @override
  String get formeAide => 'Ex. rond, plat, tube, hexagone';

  @override
  String get ficheSuiveuse => 'Fiche suiveuse';

  @override
  String get bonLivraison => 'Bon de livraison';

  @override
  String get date => 'Date';

  @override
  String get motifCode => 'Motif (code)';

  @override
  String get quantiteOk => 'Qté OK';

  @override
  String get signature => 'Signature';

  @override
  String get ficheAideImpression =>
      'À remplir à chaque arrêt et à la fin. À rendre au bureau pour saisie avant le contrôle.';

  @override
  String get client => 'Client';

  @override
  String get montant => 'Montant (DA)';

  @override
  String get totalHt => 'Total HT';

  @override
  String get signatureAtelier => 'Signature et cachet de l’atelier';

  @override
  String get signatureClient => 'Reçu par (nom, signature)';

  @override
  String fichesImprimees(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fiches imprimées : à saisir au retour',
      one: '1 fiche imprimée : à saisir au retour',
    );
    return '$_temp0';
  }

  @override
  String erreurImpression(String detail) {
    return 'Impression impossible : $detail';
  }

  @override
  String get imprimer => 'Imprimer';

  @override
  String get imprimerFiche => 'Imprimer la fiche';

  @override
  String get imprimerFiles => 'Imprimer les fiches de cette machine';

  @override
  String get imprimerToutes => 'Imprimer toutes les fiches';

  @override
  String get ficheImprimee => 'Fiche imprimée, à saisir';

  @override
  String get aideMethodeTarif =>
      'Le prix final est toujours décidé par une personne. Si vous activez le calcul, UsiFlow propose un prix à partir de VOS taux et de VOS achats. Chaque modification crée une nouvelle version : les prix déjà faits gardent la leur.';

  @override
  String get proposerPrix => 'Proposer un prix calculé';

  @override
  String get proposerPrixAide => 'Désactivé = prix entièrement saisi à la main';

  @override
  String get elementTemps => 'Temps machine';

  @override
  String get elementTempsAide =>
      'Temps réel pointé × taux horaire de chaque machine (Paramètres → Machines)';

  @override
  String get elementMatiere => 'Matière';

  @override
  String get elementMatiereAide => 'Prix payés saisis dans Achats';

  @override
  String get elementExterieur => 'Frais extérieurs (sous-traitance)';

  @override
  String get margeParDefaut => 'Marge par défaut';

  @override
  String get margeParDefautAide =>
      'Vide = 0 %. La marge propre d’un client (Paramètres → Clients) la remplace.';

  @override
  String get formuleTarif =>
      'Prix proposé par pièce = (Σ minutes ÷ 60 × taux DA/h + matière DA + frais extérieurs DA) × (1 + marge %) ÷ quantité';

  @override
  String get aucuneMethodeTarif =>
      'Aucune méthode de calcul : le prix est saisi à la main (Paramètres → Tarification).';

  @override
  String margeLibelle(String pct) {
    return 'Marge $pct %';
  }

  @override
  String totalPieces(int n) {
    return 'Total ($n pièces)';
  }

  @override
  String get prixPropose => 'Prix proposé par pièce';

  @override
  String get manqueTaux =>
      'Une machine utilisée n’a pas de taux horaire : son temps n’est pas compté.';

  @override
  String get manqueTemps =>
      'Temps non saisi pour cette pièce : le coût temps est incomplet.';

  @override
  String get manquePrixMatiere =>
      'Un achat n’a pas de prix : le coût matière est incomplet.';

  @override
  String get ongletSauvegarde => 'Sauvegarde';

  @override
  String get aideSauvegarde =>
      'Le Serveur se sauvegarde tout seul une fois par jour dans ce dossier (un 2e disque est conseillé). Copiez aussi régulièrement ce dossier sur une clé USB.';

  @override
  String get sauvegardeSurServeur => 'La sauvegarde se règle sur le Serveur.';

  @override
  String get sauvegardeAncienne =>
      'Aucune sauvegarde depuis plus de 48 h : cliquez sur « Sauvegarder maintenant » et vérifiez le dossier.';

  @override
  String derniereSauvegarde(String date) {
    return 'Dernière sauvegarde : $date';
  }

  @override
  String get dossierSauvegarde => 'Dossier des sauvegardes';

  @override
  String get dossierSauvegardeAide =>
      'Ex. D:\\UsiFlow-Sauvegardes (autre disque que Windows)';

  @override
  String get sauvegardesConservees => 'Nombre gardé';

  @override
  String get sauvegarderMaintenant => 'Sauvegarder maintenant';

  @override
  String sauvegardeFaite(String nom) {
    return 'Sauvegarde faite : $nom';
  }

  @override
  String erreurSauvegarde(String detail) {
    return 'Sauvegarde impossible : $detail';
  }

  @override
  String get aucuneSauvegarde => 'Aucune sauvegarde pour le moment.';

  @override
  String get restaurer => 'Restaurer';

  @override
  String restaurerTitre(String nom) {
    return 'Restaurer $nom ?';
  }

  @override
  String get restaurerAvertissement =>
      'Tout ce qui a été fait après cette sauvegarde sera perdu sur le Serveur. La base actuelle est gardée à côté (« avant-restauration »). Les numéros déjà donnés ne seront jamais réutilisés.';

  @override
  String get restaurationPrete => 'Restauration prête';

  @override
  String get restaurationPreteAide =>
      'UsiFlow va se fermer. Relancez-le : la sauvegarde sera restaurée avant l’ouverture.';

  @override
  String get fermerUsiflow => 'Fermer UsiFlow';

  @override
  String get erreurIpVide =>
      'Saisissez l’adresse IP du Serveur (affichée sur le PC Serveur : Paramètres → Appareils).';

  @override
  String get erreurIpInvalide =>
      'Adresse IP invalide : 4 nombres de 0 à 255 (ex. 192.168.1.10). Recopiez celle affichée sur le PC Serveur.';

  @override
  String get erreurNomAppareilVide =>
      'Donnez un nom à cet appareil (ex. Téléphone tour 1).';

  @override
  String get erreurCodeSixChiffres =>
      'Le code d’appairage a 6 chiffres (affiché 10 minutes sur le PC Serveur).';

  @override
  String get adresseADistance => 'À distance (NetBird)';

  @override
  String get accesDistance => 'Accès à distance';

  @override
  String get accesDistanceInactif =>
      'Pour un téléphone hors de l’atelier (4G, autre Wi-Fi) : réseau privé NetBird, gratuit.';

  @override
  String accesDistanceActif(String adresse) {
    return 'Actif. Adresse à donner aux appareils éloignés : $adresse';
  }

  @override
  String get commentFaire => 'Comment faire ?';

  @override
  String get guideNetbirdIntro =>
      'NetBird crée un réseau privé chiffré entre ce PC et les téléphones éloignés, comme s’ils étaient dans l’atelier. Aucun port à ouvrir, fonctionne aussi en 4G.';

  @override
  String get guideNetbird1 =>
      'Créez un compte gratuit sur app.netbird.io (avec Google ou un e-mail).';

  @override
  String get guideNetbird2 =>
      'Sur CE PC Serveur : téléchargez NetBird depuis netbird.io/download, installez-le et connectez-vous avec ce compte. Laissez-le démarrer avec Windows.';

  @override
  String get guideNetbird3 =>
      'Sur chaque téléphone éloigné : installez « NetBird » depuis le Play Store et connectez-vous au même compte (ou invitez la personne depuis app.netbird.io → Users).';

  @override
  String get guideNetbird4 =>
      'Revenez ici : l’adresse « À distance » (100.x.x.x) apparaît en vert. Sur le téléphone, saisissez CETTE adresse avec le code à 6 chiffres. Elle marche aussi dans l’atelier.';

  @override
  String get guideNetbird5 =>
      'NetBird doit rester allumé sur le PC et sur le téléphone. Sinon, le téléphone travaille hors ligne et envoie tout au retour.';

  @override
  String get guideNetbirdNote =>
      'Formule gratuite NetBird : 5 utilisateurs, 100 appareils (tarifs publiés par NetBird en décembre 2026, à vérifier sur netbird.io/pricing). Seuls les appareils de votre compte peuvent joindre le Serveur.';

  @override
  String get adresseServeurDistanceAide =>
      'Hors de l’atelier : utilisez l’adresse « À distance » 100.x.x.x (NetBird).';

  @override
  String get motDePasseOublie => 'Mot de passe oublié ?';

  @override
  String get recuperationTitre => 'Récupérer un compte administrateur';

  @override
  String get recuperationExplication =>
      'Pour prouver que vous avez accès à ce PC Serveur, UsiFlow a écrit un code à 8 chiffres dans un fichier de son dossier de données. Ouvrez ce fichier et tapez le code ci-dessous (valable 15 min).';

  @override
  String get ouvrirDossier => 'Ouvrir le dossier';

  @override
  String get codeRecuperation => 'Code à 8 chiffres';

  @override
  String get verifier => 'Vérifier';

  @override
  String get recuperationChoisirCompte =>
      'Choisissez le compte administrateur et son nouveau mot de passe.';

  @override
  String get nouveauMotDePasse => 'Nouveau mot de passe';

  @override
  String get confirmerMotDePasse => 'Confirmer le mot de passe';

  @override
  String get erreurCodeRecuperation => 'Code incorrect.';

  @override
  String get erreurCodeExpire =>
      'Code expiré ou annulé. Un nouveau code a été écrit dans le fichier.';

  @override
  String recuperationReussie(String identifiant) {
    return 'Mot de passe changé. Connectez-vous avec l’identifiant « $identifiant ».';
  }

  @override
  String get recuperationAucunAdmin =>
      'Aucun administrateur actif trouvé dans la base.';

  @override
  String get recuperationPosteClient =>
      'Le mot de passe se récupère sur le PC Serveur.';

  @override
  String get ajouterPlan => 'Ajouter le plan';

  @override
  String get voirPlan => 'Voir le plan';

  @override
  String get remplacerPlan => 'Remplacer (nouvel indice)';

  @override
  String planIndice(String indice) {
    return 'Plan · indice $indice';
  }

  @override
  String planEnregistre(String indice) {
    return 'Plan enregistré (indice $indice).';
  }

  @override
  String get erreurFormatPlan =>
      'Format non pris en charge : PDF, image (JPG, PNG…) ou CAO (DXF, DWG, STEP, IGES, STL, SolidWorks…).';

  @override
  String erreurPlanTropGros(int max) {
    return 'Fichier trop gros (maximum $max Mo).';
  }

  @override
  String get chargementPlan => 'Chargement du plan…';

  @override
  String get erreurPlanServeur =>
      'Plan non disponible : Serveur injoignable. Réessayez quand vous êtes sur le Wi-Fi de l’atelier.';

  @override
  String get erreurPlanIntrouvable => 'Fichier du plan introuvable sur ce PC.';

  @override
  String get actionPlanAjoute => 'Plan ajouté';

  @override
  String get actionPlanRemplace => 'Plan remplacé (nouvel indice)';

  @override
  String get scannerQr => 'Scanner le QR';

  @override
  String get scannerQrServeur => 'Scanner le QR du Serveur';

  @override
  String get scannerQrConsigne =>
      'Visez le QR affiché sur le PC Serveur : Paramètres → Appareils → Appairer un appareil.';

  @override
  String get scannerQrAide =>
      'Ou scannez ce QR avec le téléphone : adresse et code remplis seuls.';

  @override
  String get qrNonReconnu => 'Ce QR n’est pas un QR d’appairage UsiFlow.';

  @override
  String get qrLuSuite => 'Tapez le nom de l’appareil puis « Appairer ».';

  @override
  String get rechercheServeur => 'Recherche du Serveur sur le Wi-Fi…';

  @override
  String get aucunServeurTrouve =>
      'Serveur non trouvé automatiquement : scannez le QR ou tapez l’adresse.';

  @override
  String get serveursTrouves => 'Serveur trouvé sur le Wi-Fi :';

  @override
  String get rechercherANouveau => 'Rechercher';

  @override
  String get pointAccesPc => 'Point d’accès du PC (sans routeur)';

  @override
  String get pointAccesInactif =>
      'Pas de routeur ? Ce PC peut créer lui-même le Wi-Fi de l’atelier pour les téléphones.';

  @override
  String pointAccesActif(String adresse) {
    return 'Actif : les téléphones connectés au Wi-Fi du PC utilisent $adresse.';
  }

  @override
  String get ouvrirReglagesWindows => 'Ouvrir le réglage Windows';

  @override
  String get guidePointAccesIntro =>
      'Windows peut transformer ce PC en point d’accès Wi-Fi (« Point d’accès mobile ») : les téléphones s’y connectent directement, sans routeur.';

  @override
  String get guidePointAcces1 =>
      'Cliquez « Ouvrir le réglage Windows » (Paramètres → Réseau et Internet → Point d’accès mobile).';

  @override
  String get guidePointAcces2 =>
      'Notez le nom du réseau et le mot de passe (bouton « Modifier » pour les changer), puis activez le point d’accès.';

  @override
  String get guidePointAcces3 =>
      'Sur chaque téléphone : connectez le Wi-Fi à ce réseau.';

  @override
  String get guidePointAcces4 =>
      'Dans UsiFlow sur le téléphone : le Serveur est trouvé seul (ou scannez le QR). Adresse habituelle : 192.168.137.1.';

  @override
  String get guidePointAccesNote =>
      'Limites : 8 appareils par défaut (Windows), carte Wi-Fi nécessaire dans le PC, portée plus courte qu’un routeur. Windows peut demander que le PC soit relié à un réseau pour activer le point d’accès.';

  @override
  String fichierCaoAjoute(String nom) {
    return 'Fichier CAO joint : $nom';
  }

  @override
  String get fichierCaoSurPc =>
      'Fichier CAO : à ouvrir sur un PC (SolidWorks, AutoCAD, logiciel FAO…).';

  @override
  String get ouvrirAvecLogiciel => 'Ouvrir avec le logiciel du PC';

  @override
  String get fichiersJoints => 'Plans et fichiers';

  @override
  String get ajouterFichier => 'Ajouter (PDF, photo, CAO)';

  @override
  String get actionFichierCaoAjoute => 'Fichier CAO joint';

  @override
  String get exportExcelTitre => 'Export Excel par société';

  @override
  String get exportExcelAide =>
      'Un dossier par société : son fichier Excel (commandes, état, livraisons, paiements) et ses plans / fichiers CAO liés. Mis à jour chaque jour, lisible même sans UsiFlow.';

  @override
  String get dossierExport => 'Dossier des données Excel';

  @override
  String get exporterMaintenant => 'Exporter maintenant';

  @override
  String get changerDossier => 'Changer de dossier';

  @override
  String get exportJamais => 'Pas encore exporté.';

  @override
  String dernierExport(String date) {
    return 'Dernier export : $date';
  }

  @override
  String exportFait(int classeurs, int fichiers) {
    return 'Export terminé : $classeurs fichier(s) Excel, $fichiers plan(s) / fichier(s) copié(s).';
  }

  @override
  String exportFichiersOuverts(int n) {
    return '$n fichier(s) Excel ouvert(s) : fermez Excel puis exportez à nouveau.';
  }

  @override
  String get navJournee => 'Journée';

  @override
  String get sousTitreJournee =>
      'Présence des ouvriers et arrêts du jour avec leurs motifs.';

  @override
  String get jourPrecedent => 'Jour précédent';

  @override
  String get jourSuivant => 'Jour suivant';

  @override
  String get aujourdhui => 'Aujourd\'hui';

  @override
  String get presenceTitre => 'Présence';

  @override
  String presentsCompte(int n) {
    return '$n présent(s)';
  }

  @override
  String get aucunePresence => 'Personne n\'a commencé sa journée.';

  @override
  String presentDepuis(String heure) {
    return 'Présent depuis $heure';
  }

  @override
  String get arretsDuJour => 'Arrêts du jour';

  @override
  String totalArrets(String duree) {
    return 'Total $duree';
  }

  @override
  String get aucunArret => 'Aucun arrêt ce jour-là.';

  @override
  String get parMotif => 'Par motif';

  @override
  String get parOuvrier => 'Par ouvrier';

  @override
  String get parMachine => 'Par machine';

  @override
  String get detailArrets => 'Détail';

  @override
  String get motifInconnu => 'Motif inconnu';

  @override
  String get debutJournee => 'Début de journée';

  @override
  String get finJournee => 'Fin de journée';

  @override
  String get finJourneeQuestion => 'Terminer votre journée ?';

  @override
  String get bonneJournee => 'Bonne journée !';

  @override
  String get aDemain => 'À demain !';

  @override
  String get erreurJourneeTravailEnCours =>
      'Un travail est en cours : appuyez d\'abord sur PAUSE ou FIN.';

  @override
  String get erreurJourneeDejaCommencee => 'Votre journée est déjà commencée.';

  @override
  String get erreurJourneePasCommencee => 'Votre journée n\'est pas commencée.';

  @override
  String get alertesDelaiTitre => 'Alertes de délai';

  @override
  String enRetardCompte(int n) {
    return '$n en retard';
  }

  @override
  String bientotCompte(int n) {
    return '$n bientôt';
  }

  @override
  String bientotTitre(int n) {
    return 'Délai dans moins de $n jour(s)';
  }

  @override
  String nouvellePieceEnRetard(String piece) {
    return 'Pièce en retard : $piece';
  }

  @override
  String get joursAlerteDelai => 'Prévenir avant le délai (jours)';

  @override
  String get joursAlerteDelaiAide => '0 = seulement quand le délai est dépassé';

  @override
  String get enMarche => 'En marche';

  @override
  String get machineLibre => 'Libre';

  @override
  String get travailCommence => 'C\'est parti !';

  @override
  String get glisserIci => 'Déposer ici pour affecter';

  @override
  String get prevenirClient => 'Prévenir le client (WhatsApp)';

  @override
  String get modeleWhatsApp => 'Message WhatsApp type';

  @override
  String get aucunTelephoneClient =>
      'Aucun numéro enregistré pour ce client : tapez-le (ajoutez-le aussi dans Paramètres → Clients).';

  @override
  String get numeroInvalide => 'Numéro invalide';

  @override
  String get message => 'Message';

  @override
  String get whatsAppAide =>
      'WhatsApp s\'ouvre avec le message prêt : vérifiez puis appuyez sur Envoyer.';

  @override
  String get ouvrirWhatsApp => 'Ouvrir WhatsApp';

  @override
  String get whatsAppIndisponible =>
      'Impossible d\'ouvrir WhatsApp ni le navigateur sur cet appareil.';

  @override
  String get modeleWhatsAppDefaut =>
      'Bonjour [client],\nVos pièces sont prêtes :\n[pieces]\nVous pouvez passer les récupérer.\n[atelier]';

  @override
  String get modeleWhatsAppAide =>
      'Vide = message par défaut. Champs remplacés : [client], [pieces], [atelier].';

  @override
  String get modeDemo => 'Mode Démo';

  @override
  String get demoAide =>
      'Charge un atelier fictif (clients, machines, ouvriers, pièces à toutes les étapes, pointages) pour tout essayer sans rien saisir. Numéros DEMO-… : votre numérotation n\'est pas touchée.';

  @override
  String demoChargeeAide(String comptes, String pin) {
    return 'Données de démo présentes. Tous les comptes : mot de passe demo1234 sur PC, PIN $pin sur téléphone. Bureau : $comptes. Retirez la démo avant de travailler pour de vrai.';
  }

  @override
  String get demoSuffixe => 'démo';

  @override
  String get demoCharger => 'Charger la démo';

  @override
  String get demoChargee =>
      'Démo chargée : ouvrez À faire, Affectation, Suivi et Journée.';

  @override
  String get demoRetirer => 'Retirer la démo';

  @override
  String get demoRetirerQuestion =>
      'Toutes les données de démonstration seront retirées (vos vraies données restent).';

  @override
  String get demoRetiree => 'Démo retirée.';

  @override
  String get ecranAtelier => 'Écran atelier (TV)';

  @override
  String get machinesArretees => 'arrêtées';

  @override
  String enFileCompte(int n) {
    return '$n en file';
  }

  @override
  String get aucuneAlerteDelai => 'Aucune pièce en retard.';

  @override
  String get visiteTitre => 'Comment utiliser cet écran';

  @override
  String get visiteCompris => 'Compris';

  @override
  String get visiteRevoir => 'Aide de cet écran';

  @override
  String get visiteTodo =>
      'Chaque tuile compte ce qui attend une action : cliquez dessus pour y aller.\nLes machines changent de couleur en direct : vert en marche, orange en pause, rouge en panne.\n« Écran atelier (TV) » affiche tout en grand sur un écran de l\'atelier.';

  @override
  String get visiteSuivi =>
      'Kanban ou Tableau : votre choix est retenu.\nGlissez une carte vers la colonne suivante pour avancer la pièce, vers la précédente pour un retour arrière (motif demandé).\nCliquez une pièce pour voir sa fiche, son plan et son historique.';

  @override
  String get visiteCommandes =>
      'Nouvelle commande : Ctrl+N. Choisissez le client, ses anciennes pièces sont proposées.\nUne commande peut avoir plusieurs lignes (pièces) avec quantité, délai et priorité.\n« Valider » envoie les pièces à l\'étape suivante.';

  @override
  String get visitePreparation =>
      'Ajoutez le plan (PDF, photo ou fichier CAO) : il sera visible à toutes les étapes et sur le téléphone.\nIndiquez les opérations (gamme) et le type de machine.\nLe brut (dimensions de la matière) aide les Achats.';

  @override
  String get visiteAffectation =>
      'En haut : recherche et filtres (client, machine, en retard) sur la liste et sur toutes les files.\nGlissez une pièce de « À affecter » sur la file d\'une machine ; glissez les lignes pour changer l\'ordre.\nOuvrier sans téléphone ou téléphone éteint : Démarrer, Pause et Terminer sont sur chaque ligne ; « Terminer » passe la pièce à l\'étape suivante.';

  @override
  String get visiteSaisie =>
      'Ici on saisit les temps des ouvriers sans téléphone : en direct (Démarrer, Pause, Terminer) ou d\'après la fiche papier (Début et fin).\nEntrez la date, l\'heure de début et de fin et la quantité faite.\nUn travail non terminé bloque la pièce en Fabrication (sauf « passer sans temps »).';

  @override
  String get visiteJournee =>
      'Présence : qui a commencé et terminé sa journée sur le téléphone.\nArrêts du jour : chaque PAUSE et sa durée, totaux par motif, ouvrier et machine.\nChangez de jour avec les flèches.';

  @override
  String get visiteAchats =>
      'Chaque pièce attend sa matière : indiquez la quantité achetée (obligatoire) et le fournisseur.\nMatière fournie par le client : l\'étape est sautée.\nUne erreur ? Le retour arrière annule l\'achat sans rien effacer.';

  @override
  String get visiteControle =>
      'Contrôlez la quantité : tout bon → étape suivante.\nRejet : motif obligatoire ; la pièce revient en Fabrication et apparaît dans Notifications.\nUn temps non saisi est signalé ici.';

  @override
  String get visiteTarification =>
      'Le prix proposé vient des temps réels pointés (méthode réglable dans Paramètres).\nVous pouvez le modifier : tapez le prix d\'une pièce ou le prix de toute la quantité, l\'autre est calculé.\nLa marge du client l\'emporte sur la marge générale.';

  @override
  String get visiteLivraison =>
      'Pièces prêtes groupées par client : livraison partielle possible, le BL est numéroté par le Serveur.\nLa recherche et le filtre client valent pour les quatre onglets.\nOnglet « BL » : chaque bon montre s\'il est payé ; « À encaisser » : enregistrez les paiements, même partiels.';

  @override
  String get visiteArchive =>
      'Les pièces livrées et payées sont ici, avec tout leur historique.\nLa recherche (Ctrl+K) retrouve une pièce par numéro, désignation ou client.\nL\'export Excel par société est dans Paramètres → Sauvegarde.';

  @override
  String get visiteNotifications =>
      'Pièces rejetées au contrôle, à réaffecter.\nCliquez « Affecter » pour choisir une machine et un ouvrier pour la retouche.\nLe temps de retouche est compté à part.';

  @override
  String get visiteParametres =>
      'Commencez par Entreprise, Machines et Utilisateurs (ouvriers avec PIN).\nAppareils : le QR à scanner avec les téléphones.\n« Charger la démo » dans Entreprise pour essayer avec un atelier fictif.';

  @override
  String get minParPiece => 'min/pièce';

  @override
  String get minParPieceAide =>
      'Temps estimé par pièce (optionnel) : sert à comparer estimé et réel et au TRS.';

  @override
  String get tempsEstime => 'Temps estimé';

  @override
  String get ecartEstime => 'Écart réel / estimé';

  @override
  String get trsTitre => 'TRS des machines';

  @override
  String get periodeJour => 'Jour';

  @override
  String periodeJours(int n) {
    return '$n jours';
  }

  @override
  String get trsFormules =>
      'Disponibilité = marche / (marche + arrêts pointés) · Performance = Σ(quantité faite × min estimées par pièce) / marche · Qualité = (contrôlées − rejetées) / contrôlées · TRS = D × P × Q (Q = 100 % si aucun contrôle).';

  @override
  String get trsAucuneDonnee => 'Aucun pointage sur cette période.';

  @override
  String get trsSansEstimation =>
      'Performance « — » : ajoutez les minutes estimées par pièce dans la gamme (Préparation).';

  @override
  String get trsDisponibilite => 'Disponibilité';

  @override
  String get trsPerformance => 'Performance';

  @override
  String get trsQualite => 'Qualité';

  @override
  String get arrets => 'Arrêts';

  @override
  String get navDevis => 'Devis';

  @override
  String get sousTitreDevis =>
      'Prix proposé à partir des temps réels des pièces déjà faites.';

  @override
  String get visiteDevis =>
      'Choisissez le client, tapez la désignation puis « Calculer » : UsiFlow cherche les dernières pièces identiques et leurs temps réels.\nLe prix proposé = (coût du temps + matière) par pièce × (1 + marge) ; vous pouvez le modifier.\nImprimez le devis en PDF ; accepté, il devient une commande en un clic.';

  @override
  String get devisAide =>
      'Le calcul utilise les temps pointés, le taux horaire des machines (Paramètres → Machines), le prix de la matière achetée et la marge (client, sinon méthode de tarification).';

  @override
  String get nouveauDevis => 'Nouveau devis';

  @override
  String get aucunDevis => 'Aucun devis pour le moment.';

  @override
  String get devisBrouillon => 'Brouillon';

  @override
  String get devisEnvoye => 'Envoyé';

  @override
  String get devisAccepte => 'Accepté';

  @override
  String get devisRefuse => 'Refusé';

  @override
  String get devisMarquerEnvoye => 'Marquer envoyé';

  @override
  String get devisMarquerAccepte => 'Marquer accepté';

  @override
  String get devisMarquerRefuse => 'Marquer refusé';

  @override
  String get devisVersCommande => 'Créer la commande';

  @override
  String get devisConverti => 'Commande créée depuis le devis.';

  @override
  String get devisEnregistre => 'Devis enregistré.';

  @override
  String get ajouterLigne => 'Ajouter une ligne';

  @override
  String get calculer => 'Calculer';

  @override
  String get jours => 'jours';

  @override
  String get note => 'Note';

  @override
  String get marge => 'Marge';

  @override
  String get devisValidite => 'Validité';

  @override
  String devisValiditeJours(int n) {
    return '$n jours';
  }

  @override
  String devisBase(int n) {
    return 'Moyenne de $n pièce(s) déjà faite(s)';
  }

  @override
  String get devisCoutTemps => 'temps';

  @override
  String get devisAucuneReference =>
      'Aucune pièce identique déjà faite avec des temps pointés : saisissez le prix.';

  @override
  String get devisTauxManquant =>
      'taux horaire manquant sur une machine (coût du temps incomplet)';

  @override
  String get devisTitre => 'DEVIS';

  @override
  String get devisProvisoire => 'Devis (numéro à venir)';

  @override
  String get devisBonPourAccord => 'Bon pour accord (client)';

  @override
  String get serieDevis => 'Devis';

  @override
  String get rapportSemaineTitre => 'Rapport de la semaine';

  @override
  String get rapportSemaineBouton => 'Rapport de la semaine (PDF)';

  @override
  String get rapportCommandesRecues => 'Commandes reçues';

  @override
  String get rapportPieces => 'pièces';

  @override
  String get rapportPiecesLivrees => 'Pièces livrées';

  @override
  String get rapportMontantLivre => 'Montant livré HT';

  @override
  String get rapportEncaisse => 'Encaissé';

  @override
  String get rapportTempsArret => 'Temps d\'arrêt';

  @override
  String get rapportArretsParMotif => 'Arrêts par motif';

  @override
  String get rapportMotif => 'Motif';

  @override
  String get rapportNombre => 'Nombre';

  @override
  String get rapportDuree => 'Durée';

  @override
  String rapportEnregistre(String chemin) {
    return 'Rapport enregistré : $chemin';
  }

  @override
  String get ongletLicence => 'Licence';

  @override
  String get licenceStatutEssai => 'Période d\'essai';

  @override
  String get licenceStatutActive => 'Licence active';

  @override
  String get licenceStatutAlerte => 'Licence bientôt expirée';

  @override
  String get licenceStatutGrace => 'Licence expirée : délai de grâce';

  @override
  String get licenceStatutExpiree => 'Licence expirée : lecture seule';

  @override
  String licenceJoursRestants(int n) {
    return '$n jour(s) restant(s)';
  }

  @override
  String licenceGraceRestante(int n) {
    return 'Lecture seule dans $n jour(s)';
  }

  @override
  String licenceFinLe(String date) {
    return 'Valable jusqu\'au $date';
  }

  @override
  String licenceSociete(String nom) {
    return 'Société : $nom';
  }

  @override
  String get licenceLectureSeuleAide =>
      'Vous pouvez tout consulter, imprimer et exporter, et finir les pièces en cours. Les nouvelles commandes et les nouveaux devis sont bloqués jusqu\'au renouvellement.';

  @override
  String get licenceHorlogeReculee =>
      'L\'heure de ce PC est antérieure à la dernière date vue : vérifiez la date de Windows.';

  @override
  String get licenceCodeMachine => 'Code machine';

  @override
  String get licenceCodeMachineAide =>
      'Envoyez ce code avec votre reçu de paiement pour recevoir votre clé de licence.';

  @override
  String licencePrix(String prix) {
    return 'Prix : $prix DA par an, tout illimité (utilisateurs, machines, appareils).';
  }

  @override
  String get licenceCopier => 'Copier';

  @override
  String get licenceCopie => 'Copié';

  @override
  String get licenceImporter => 'Installer la licence';

  @override
  String get licenceCleChamp => 'Clé de licence (USF1…)';

  @override
  String get licenceFichier => 'Ouvrir un fichier .lic';

  @override
  String licenceInstallee(String date) {
    return 'Licence installée : valable jusqu\'au $date';
  }

  @override
  String get licenceErreurFormat =>
      'Clé illisible : copiez-la en entier (elle commence par USF1).';

  @override
  String get licenceErreurSignature =>
      'Clé invalide : la signature ne correspond pas.';

  @override
  String get licenceErreurMachine =>
      'Cette clé a été faite pour un autre PC (code machine différent).';

  @override
  String get licencePosteClient =>
      'La licence est installée sur le Serveur. Ce poste suit son état.';

  @override
  String get licenceEditeurTitre => 'Éditeur : générer une licence';

  @override
  String get licenceEditeurAide =>
      'Visible seulement sur le PC qui contient le fichier usiflow-editeur.key. Ne donnez jamais ce fichier.';

  @override
  String get licenceEditeurCodeClient => 'Code machine du client';

  @override
  String get licenceEditeurSociete => 'Société du client';

  @override
  String get licenceEditeurFin => 'Dernier jour valable';

  @override
  String get licenceEditeurGenerer => 'Générer la clé';

  @override
  String licenceEditeurEnregistre(String chemin) {
    return 'Fichier enregistré : $chemin';
  }

  @override
  String licenceBandeauEssai(int n) {
    return 'Essai : $n jour(s) restant(s)';
  }

  @override
  String licenceBandeauAlerte(int n) {
    return 'Licence : $n jour(s) restant(s)';
  }

  @override
  String licenceBandeauGrace(int n) {
    return 'Licence expirée : lecture seule dans $n jour(s)';
  }

  @override
  String get licenceBandeauExpiree => 'Licence expirée : lecture seule';

  @override
  String get licenceRenouveler => 'Renouveler';

  @override
  String get licenceBloque =>
      'Licence expirée : création bloquée (Paramètres → Licence).';

  @override
  String get demoGrande => 'Grande démo (test de charge)';

  @override
  String get demoGrandeAide =>
      '32 machines, 40 ouvriers, 520 commandes sur 2 mois : toutes les étapes remplies jusqu\'à l\'archive, machines en marche maintenant. Environ 30 secondes à 2 minutes.';

  @override
  String get demoGrandeCharger => 'Charger la grande démo';

  @override
  String demoGrandeProgression(int fait, int total) {
    return 'Simulation de l\'atelier : jour $fait sur $total';
  }

  @override
  String demoGrandeChargee(String comptes) {
    return 'Grande démo chargée. Tous les comptes : mot de passe demo1234 sur PC, PIN 1111 sur téléphone. Bureau : $comptes.';
  }

  @override
  String get factureTitre => 'Facture';

  @override
  String get dateLivraison => 'Date de livraison';

  @override
  String get tva => 'TVA';

  @override
  String get totalTtc => 'Total TTC';

  @override
  String get netAPayer => 'Net à payer';

  @override
  String get erreurMontant => 'Montant invalide.';

  @override
  String get erreurDepasseReste =>
      'Le montant dépasse le reste à payer de ce BL.';

  @override
  String get erreurBlAnnule => 'Ce BL est annulé.';

  @override
  String get erreurFactureServeur =>
      'La facture est numérotée par le Serveur : créez-la sur le PC Serveur.';

  @override
  String get erreurBlSansPrix =>
      'Ce BL n\'a pas de prix : fixez les prix à la Tarification.';

  @override
  String get modeEspeces => 'Espèces';

  @override
  String get modeCcp => 'CCP';

  @override
  String get modeCheque => 'Chèque';

  @override
  String get modeVirement => 'Virement';

  @override
  String get modeBaridiMob => 'BaridiMob';

  @override
  String piecesSoldeesAArchiver(int n) {
    return '$n pièce(s) déjà payée(s) en attente d\'archivage';
  }

  @override
  String get archiver => 'Archiver';

  @override
  String resteAEncaisserTotal(String montant, int n) {
    return 'Reste à encaisser : $montant ($n BL)';
  }

  @override
  String get aPayerTtc => 'À payer (TTC)';

  @override
  String get dejaPaye => 'Payé';

  @override
  String get reste => 'Reste';

  @override
  String get annulerPaiement => 'Annuler ce paiement';

  @override
  String get encaisser => 'Encaisser';

  @override
  String get paiementPartielAide =>
      'Paiement partiel possible : le reste reste à encaisser.';

  @override
  String get modePaiement => 'Mode de paiement';

  @override
  String get notePaiement => 'N° de chèque, référence…';

  @override
  String paiementEnregistre(String montant) {
    return 'Paiement de $montant enregistré';
  }

  @override
  String get factureParametres => 'Facture';

  @override
  String get tvaPct => 'Taux de TVA';

  @override
  String get tvaPctAide =>
      'Vide = facture sans TVA. Exemple : 19 (taux normal en Algérie).';

  @override
  String get mentionsFacture => 'Mentions en bas de facture';

  @override
  String get mentionsFactureAide =>
      'Conditions de paiement, pénalités, capital social… (facultatif).';

  @override
  String get ficheInconnue =>
      'Fiche inconnue sur ce téléphone : attendez la synchronisation puis réessayez.';

  @override
  String get ficheTerminee => 'Ce travail est déjà terminé.';

  @override
  String ficheAutreOuvrier(String nom) {
    return 'Cette fiche est affectée à $nom.';
  }

  @override
  String get qrFicheNonReconnu =>
      'Ce QR n\'est pas une fiche suiveuse UsiFlow.';

  @override
  String get copieExterneTitre => 'Copie sur clé USB / disque externe';

  @override
  String get copieExterneAide =>
      'Branchez une clé USB ou un disque externe puis choisissez-le : UsiFlow y crée le dossier UsiFlow-Sauvegardes avec une sauvegarde fraîche. Rangez la clé hors de l\'atelier. Rappel après 7 jours sans copie.';

  @override
  String get copierSurCle => 'Copier sur une clé USB…';

  @override
  String copieExterneFaite(String chemin) {
    return 'Copie enregistrée : $chemin';
  }

  @override
  String derniereCopieExterne(String date) {
    return 'Dernière copie externe : $date';
  }

  @override
  String get aucuneCopieExterne => 'Aucune copie externe pour l\'instant.';

  @override
  String get rappelCopieExterne => 'Copie USB à faire';

  @override
  String get rappelCopieExterneAide =>
      'Aucune copie sur clé USB depuis 7 jours ou plus : Paramètres → Sauvegarde.';

  @override
  String get sauvegardePosteAide =>
      'Ce poste garde chaque jour une copie de secours de sa base synchronisée, dans le dossier Sauvegardes de ses données. Si le PC Serveur est perdu : installez UsiFlow en mode Serveur sur un autre PC, mettez la dernière copie de ce poste dans son dossier Sauvegardes, puis Restaurer.';

  @override
  String get ongletImpression => 'Impression';

  @override
  String get impressionVoirOnglet =>
      'Logo, cachet, mentions, colonnes et mise en page de la facture : Paramètres → Impression.';

  @override
  String get impReinitialiser => 'Revenir au modèle d\'origine';

  @override
  String get impReinitialiserTitre => 'Revenir au modèle d\'origine ?';

  @override
  String get impReinitialiserAide =>
      'Les réglages de ce document reviennent à la mise en page UsiFlow d\'origine (le logo et le cachet sont gardés). Enregistrez ensuite pour appliquer.';

  @override
  String get impLogo => 'Logo de l\'atelier';

  @override
  String get impCachet => 'Cachet / signature scannée';

  @override
  String impImageTropLourde(int ko) {
    return 'Image trop lourde : $ko Ko au maximum. Réduisez-la puis réessayez.';
  }

  @override
  String get impImageIllisible =>
      'Image illisible : choisissez un fichier PNG ou JPEG.';

  @override
  String get impExemple => 'Exemple d\'impression';

  @override
  String get impImprimerExemple => 'Imprimer un exemple';

  @override
  String get impNonEnregistre => 'Modifications non enregistrées';

  @override
  String get impApercuExemple =>
      'Aperçu sur des données d\'exemple (rien n\'est enregistré)';

  @override
  String get impImagesCommunes => 'Images (pour tous les documents)';

  @override
  String get impImagesAide =>
      'PNG ou JPEG, 400 Ko au maximum. Le cachet s\'imprime sous « Signature de l\'atelier ».';

  @override
  String get impChoisirImage => 'Choisir…';

  @override
  String get impRetirerImage => 'Retirer';

  @override
  String get impApparence => 'Apparence';

  @override
  String get impCouleur => 'Couleur';

  @override
  String get impTaille => 'Taille du texte';

  @override
  String get impTaillePetite => 'Petite';

  @override
  String get impTailleNormale => 'Normale';

  @override
  String get impTailleGrande => 'Grande';

  @override
  String get impAfficherLogo => 'Afficher le logo';

  @override
  String get impPositionDebut => 'Début';

  @override
  String get impPositionCentre => 'Centre';

  @override
  String get impPositionFin => 'Fin';

  @override
  String get impHauteurLogo => 'Taille du logo';

  @override
  String get impPapier => 'Papier';

  @override
  String get impMarges => 'Marges';

  @override
  String get impLangue => 'Langue du document';

  @override
  String get impLangueAide =>
      '« Langue de l\'utilisateur » : celle de la personne qui imprime.';

  @override
  String get impLangueUtilisateur => 'Langue de l\'utilisateur';

  @override
  String get impTextes => 'Textes';

  @override
  String get impTitre => 'Titre du document';

  @override
  String impTitreAide(String nom) {
    return 'Vide = « $nom ».';
  }

  @override
  String get impTexteEntete => 'Texte sous le nom de l\'atelier';

  @override
  String get impTexteEnteteAide => 'Ex. activité, slogan, agrément.';

  @override
  String get impPiedPage => 'Pied de page';

  @override
  String get impPiedPageAide => 'Imprimé en bas de chaque page.';

  @override
  String get impMentions => 'Mentions';

  @override
  String get impMentionsAide =>
      'Imprimées après le tableau (conditions, garantie…).';

  @override
  String get impContenu => 'Contenu';

  @override
  String get impCoordonnees => 'Adresse, téléphone et e-mail de l\'atelier';

  @override
  String get impFiscal => 'NIF, NIS, RC, AI de l\'atelier';

  @override
  String get impRib => 'RIB';

  @override
  String get impMontantLettres => 'Montant en lettres';

  @override
  String get impSignatures => 'Zone des signatures';

  @override
  String get impAfficherCachet => 'Cachet sous la signature de l\'atelier';

  @override
  String get impNumeroPage => 'Numéro de page';

  @override
  String get impQr => 'Code QR (scan sur le téléphone)';

  @override
  String get impLegendeMotifs => 'Légende des codes de motif';

  @override
  String get impLignesFiche => 'Lignes à remplir';

  @override
  String get impColonnes => 'Colonnes du tableau';

  @override
  String get impColonnesAide =>
      'Glissez ⠿ pour changer l\'ordre, décochez pour masquer, écrivez un autre titre si besoin. Les colonnes grisées sont obligatoires.';

  @override
  String get impTitreColonne => 'Titre personnalisé (vide = standard)';

  @override
  String get demoGrandeRemplacer => 'Remplacer par la grande démo';

  @override
  String autresMachines(int n) {
    return 'Autres machines ($n)';
  }

  @override
  String operationNumero(int n, int total, String nom) {
    return 'Op. $n/$total · $nom';
  }

  @override
  String get operationsSuivantesAide =>
      'L’opération suivante s’affecte dès que celle-ci a toute sa quantité sur des machines : elle peut tourner en même temps (chaque pièce finie passe à la machine suivante).';

  @override
  String get decisionRetouche => 'Retouche';

  @override
  String get decisionRebut => 'Rebut';

  @override
  String rejetRetoucheAide(int n, int ok) {
    return '$ok acceptée(s) continuent ; $n retourne(nt) en Fabrication pour retouche (visible dans Notifications). Les acceptées peuvent déjà être livrées.';
  }

  @override
  String rejetRebutAide(int n, int ok) {
    return '$ok acceptée(s) continuent ; $n mise(s) au rebut, pas refaite(s). La pièce avance quand acceptées + rebut = quantité.';
  }

  @override
  String controleRebut(int n) {
    return '$n au rebut, les bonnes continuent';
  }

  @override
  String aRetoucherSur(int n, int total) {
    return '$n à retoucher (sur $total)';
  }

  @override
  String erreurQuantiteFaite(int max) {
    return 'Quantité faite trop grande : au maximum $max pour ce travail.';
  }

  @override
  String get fermer => 'Fermer';

  @override
  String get enregistrerPdf => 'Enregistrer en PDF';

  @override
  String get pdfEnregistre => 'PDF enregistré.';

  @override
  String get droitTimbre => 'Droit de timbre';

  @override
  String get totalAvecTimbre => 'Total à payer (espèces)';

  @override
  String get timbreTitre => 'Droit de timbre (paiement en espèces)';

  @override
  String get timbrePct => 'Taux';

  @override
  String get timbreMin => 'Minimum';

  @override
  String get timbreMax => 'Maximum';

  @override
  String get timbreAide =>
      'À régler selon la loi de finances en vigueur (vide = pas de timbre). Ajouté sur la facture quand le BL est payé en espèces : timbre = TTC × taux / 100, borné par le minimum et le maximum, arrondi au dinar.';

  @override
  String impInfosManquantes(String liste) {
    return 'À compléter dans Paramètres → Entreprise pour des documents officiels : $liste.';
  }

  @override
  String get impTvaNonReglee =>
      'TVA non réglée : la facture affiche « Net à payer » sans TVA. Réglez le taux dans Paramètres → Entreprise.';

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
      'Glisser pour agrandir ou réduire (double-clic : taille d\'origine)';

  @override
  String get colonnes => 'Colonnes';

  @override
  String colonnesMasquees(int n) {
    return 'Colonnes ($n masquées)';
  }

  @override
  String get disposition => 'Disposition';

  @override
  String get reinitialiserDisposition => 'Réinitialiser la disposition';

  @override
  String get dispositionReinitialisee => 'Disposition d\'origine rétablie';

  @override
  String get replierMenu => 'Replier le menu';

  @override
  String get deplierMenu => 'Déplier le menu';

  @override
  String get groupeGeneral => 'Général';

  @override
  String get groupeBureau => 'Bureau';

  @override
  String get groupePreparation => 'Préparation';

  @override
  String get groupeProduction => 'Production';

  @override
  String get groupeCloture => 'Clôture';

  @override
  String get fournisseursConnus => 'Fournisseurs déjà utilisés';

  @override
  String quantiteProposee(String calcul) {
    return 'Proposé : $calcul';
  }

  @override
  String get utiliser => 'Utiliser';

  @override
  String get precedent => 'Précédent';

  @override
  String get suivant => 'Suivant';

  @override
  String get afficherMotDePasse => 'Afficher / masquer le mot de passe';

  @override
  String get ouvrirMenu => 'Ouvrir le menu';

  @override
  String get moinsUn => 'Moins 1';

  @override
  String get plusUn => 'Plus 1';

  @override
  String get choisirMachineDabord =>
      'Choisissez d’abord une machine : ses ouvriers habilités apparaîtront ici.';

  @override
  String get rechercherFiche => 'N°, pièce, machine, ouvrier…';

  @override
  String resteAAffecter(int reste, int total) {
    return 'Reste $reste / $total sans machine';
  }

  @override
  String dejaSurMachines(int n) {
    return 'Déjà sur $n machine(s)';
  }

  @override
  String get partagerAutreMachine => 'Partager : + une autre machine';

  @override
  String get partagerAide =>
      'Même opération sur plusieurs machines en même temps : choisissez machine, ouvrier et quantité, puis « + une autre machine ».';

  @override
  String get partagerEgal => 'Partager également';

  @override
  String totalPartage(int total, int reste) {
    return 'Total : $total / $reste';
  }

  @override
  String resteEnAttente(int n) {
    return '$n resteront dans « À affecter »';
  }

  @override
  String get retirerLigne => 'Retirer cette ligne';

  @override
  String get erreurDejaAffectee => 'Toute la quantité a déjà une machine.';

  @override
  String get erreurQuantiteSansMachine =>
      'Quantité trop grande : plus que ce qui reste sans machine.';

  @override
  String get erreurMachineEnDouble => 'La même machine est choisie deux fois.';

  @override
  String get erreurProvenance =>
      'Indiquez la quantité prise du stock et/ou achetée.';

  @override
  String get matierePrete => 'Matière prête';

  @override
  String get provenanceMatiere => 'Provenance de la matière';

  @override
  String get provenanceAchat => 'Achetée';

  @override
  String get provenanceStock => 'Du stock';

  @override
  String get provenanceLesDeux => 'Stock + achat';

  @override
  String get quantiteStock => 'Quantité prise du stock';

  @override
  String get valeurStock => 'Valeur du stock utilisé';

  @override
  String get valeurStockAide =>
      'Optionnel. Compte dans le coût matière de la pièce.';

  @override
  String resteAAcheter(String calcul) {
    return 'Reste à acheter : $calcul';
  }

  @override
  String achatDetailStock(String q) {
    return 'Stock : $q';
  }

  @override
  String achatDetailAchat(String q) {
    return 'Acheté : $q';
  }

  @override
  String get unite => 'Unité';

  @override
  String get erreurStockInsuffisant =>
      'Pas assez en stock pour cette quantité.';

  @override
  String get erreurOperationPrecedente =>
      'L’opération précédente n’a pas encore toute sa quantité sur des machines.';

  @override
  String get erreurStockDimension =>
      'Indiquez la dimension (ex. Ø50, Plat 40×10).';

  @override
  String get erreurStockDoublon =>
      'Cet article existe déjà : ajoutez la quantité avec « Entrée ».';

  @override
  String get erreurStockInactif => 'Article désactivé.';

  @override
  String get navStock => 'Stock';

  @override
  String get sousTitreStock =>
      'Matière en magasin : stock de départ, restes et chutes des commandes';

  @override
  String get visiteStock =>
      'Un article = une matière à une dimension (C45 · Ø50). La quantité = somme des entrées et sorties.\n« Entrée » : stock de départ, reste d’une commande précédente, achat pour le stock.\nAux Achats, « Du stock » fait sortir la matière de la pièce ; un retour arrière la remet.\n« Inventaire » : saisissez ce que vous comptez, l’écart est enregistré.';

  @override
  String get aucunArticleStock =>
      'Aucun article en stock. Ajoutez votre matière : barres, restes des commandes précédentes, chutes.';

  @override
  String get nouvelArticle => 'Nouvel article';

  @override
  String get modifierArticle => 'Modifier l’article';

  @override
  String get dimension => 'Dimension';

  @override
  String get dimensionAide => 'Ex. Ø50, Plat 40×10, Tube 60×5, Tôle ép. 10';

  @override
  String get emplacement => 'Emplacement';

  @override
  String get disponible => 'Disponible';

  @override
  String get stockEntree => 'Entrée';

  @override
  String get stockSortie => 'Sortie';

  @override
  String get stockInventaire => 'Inventaire';

  @override
  String get stockMouvements => 'Mouvements';

  @override
  String get quantiteComptee => 'Quantité comptée';

  @override
  String ecartInventaire(String ecart) {
    return 'Écart enregistré : $ecart';
  }

  @override
  String get aucunEcart => 'Aucun écart : rien à corriger.';

  @override
  String get origine => 'Origine';

  @override
  String get origineInitial => 'Stock de départ';

  @override
  String get origineReste => 'Reste / chute d’une commande';

  @override
  String get origineAchat => 'Acheté pour le stock';

  @override
  String get originePiece => 'Sortie pour une pièce';

  @override
  String get origineInventaire => 'Inventaire';

  @override
  String get origineAnnulation => 'Retour (annulation)';

  @override
  String get origineManuel => 'Autre';

  @override
  String get afficherInactifs => 'Afficher les articles désactivés';

  @override
  String get rechercherStock => 'Matière, taille, lieu…';

  @override
  String get articleStock => 'Article du magasin';

  @override
  String get articleNonSuivi => 'Non suivi au magasin';

  @override
  String disponibleStock(String q) {
    return 'Disponible : $q';
  }

  @override
  String get mettreResteEnStock => 'Reste → stock';

  @override
  String resteDeLaPiece(String numero) {
    return 'Reste de $numero';
  }

  @override
  String get articleExistantOuNouveau =>
      'Article (ou créez-en un dans l’écran Stock)';

  @override
  String enFluxPretes(int n, int total, String op) {
    return 'En flux : $n / $total prêtes ($op)';
  }

  @override
  String get enFluxAide =>
      'Cette opération peut commencer pendant que la précédente continue : chaque pièce finie passe ici.';

  @override
  String get pretesSuivanteBouton => 'Pièces prêtes pour l’op. suivante';

  @override
  String get combienPretes =>
      'Combien de pièces faites jusqu’ici (prêtes pour l’opération suivante) ?';

  @override
  String pretesSignalees(int n) {
    return '$n prêtes pour la suite';
  }

  @override
  String get pretesEnvoyees => 'Signalé : la machine suivante voit ces pièces.';

  @override
  String get actionPretesSuivante => 'Pièces prêtes pour l’opération suivante';

  @override
  String get actionStockEntree => 'Entrée en stock';

  @override
  String get actionStockSortie => 'Sortie de stock';

  @override
  String get motifAttenteIngenieur => 'Attente ingénieur (problème signalé)';

  @override
  String get erreurPremiereNonValidee =>
      'Faites d’abord contrôler la 1ère pièce.';

  @override
  String get erreurPremiereEnAttente =>
      '1ère pièce au contrôle : attendez la réponse.';

  @override
  String get erreurHorodatage =>
      'Heure impossible (dans le futur, ou avant le pointage précédent).';

  @override
  String get erreurDejaControlee =>
      'Le contrôle a déjà décidé : demandez au responsable (retour arrière).';

  @override
  String get erreurControleNonTermine =>
      'Contrôlez d’abord la pièce (page Contrôle).';

  @override
  String get erreurLivraisonNonTerminee =>
      'Livrez d’abord la pièce : créez son BL (page Livraison & paiement).';

  @override
  String get erreurPaiementNonTermine =>
      'Encaissez d’abord le BL (page Livraison & paiement).';

  @override
  String get erreurMachineIdentique =>
      'Choisissez une autre machine ou un autre ouvrier.';

  @override
  String get erreurAccordObligatoire =>
      'Indiquez qui a accepté la dérogation chez le client.';

  @override
  String get reglageBouton => 'RÉGLAGE';

  @override
  String get reglageAide =>
      'Mise en route (montage, outils, programme) : temps compté à part.';

  @override
  String get enReglage => 'Réglage en cours';

  @override
  String get debutSerieBouton => 'DÉBUT SÉRIE';

  @override
  String get jaiOublieDebut => 'J’ai oublié DÉBUT : j’ai commencé à…';

  @override
  String get heureDeclaree => 'Heure déclarée : le responsable la vérifiera.';

  @override
  String get premierePreteBouton => '1ÈRE PIÈCE PRÊTE';

  @override
  String get premiereAFaireTexte =>
      'Faites la 1ère pièce, puis envoyez-la au contrôle avant la série.';

  @override
  String get premiereAttenteTexte =>
      '1ère pièce au contrôle : attendez la réponse.';

  @override
  String get premiereRefuseeTexte =>
      '1ère pièce refusée : corrigez, puis renvoyez une 1ère pièce.';

  @override
  String get premiereEnvoyee => '1ère pièce envoyée au contrôle.';

  @override
  String get piecesBonnes => 'Pièces bonnes';

  @override
  String get piecesRatees => 'Pièces ratées';

  @override
  String get motifRebutLabel => 'Pourquoi ? (outil cassé, erreur de réglage…)';

  @override
  String get signalerProbleme => 'Signaler un problème';

  @override
  String get problemeAide =>
      'Décrivez le problème : le bureau le reçoit, et la machine passe en attente.';

  @override
  String get problemeEnvoye => 'Problème envoyé au bureau.';

  @override
  String get finParErreur => 'FIN par erreur ? Reprendre';

  @override
  String get finAnnulee => 'FIN annulée : le travail reprend.';

  @override
  String get dernierTravailTermine => 'Dernier travail terminé';

  @override
  String get releveTitre => 'Relève : machines de mes collègues';

  @override
  String get prendreReleve => 'Prendre la relève';

  @override
  String get releveCombien =>
      'Combien de pièces l’équipe précédente a-t-elle faites ?';

  @override
  String get relevePrise => 'Relève prise : le travail continue à votre nom.';

  @override
  String get jaiVu => 'J’ai vu';

  @override
  String get notifReponse => 'Réponse du bureau';

  @override
  String get notifPlanModifie => 'Plan modifié';

  @override
  String get notifRetrait => 'Pièce retirée de votre file';

  @override
  String get notifTransfert => 'Travail transféré';

  @override
  String get notifInterruption => 'Travail interrompu pour une urgence';

  @override
  String get notifPremiere => '1ère pièce à contrôler';

  @override
  String get notifPremiereValidee => '1ère pièce validée : continuez la série';

  @override
  String get notifPremiereRefusee => '1ère pièce refusée';

  @override
  String get notifProbleme => 'Problème signalé';

  @override
  String get notifRebutMachine =>
      'Pièces ratées à la machine (matière à prévoir)';

  @override
  String get notifConflitSynchro => 'Conflit entre appareils (hors ligne)';

  @override
  String get conflitTravailSurRetiree =>
      'L’ouvrier a pointé ce travail hors ligne alors que le bureau l’avait retiré. Son temps est gardé : vérifiez si une autre affectation fait maintenant les mêmes pièces en double.';

  @override
  String get conflitFinAnnuleeRefusee =>
      '« FIN par erreur » faite hors ligne après le contrôle : refusée, la FIN est gardée. Utilisez « Retour arrière » si la pièce doit revenir en fabrication.';

  @override
  String get conflitFinDoublon =>
      'Deux FIN pour le même travail (téléphone et fiche papier). Celle du téléphone est gardée, l’autre est annulée (visible dans l’historique).';

  @override
  String conflitTropPercu(String bl, String montant) {
    return 'BL $bl payé deux fois depuis deux postes hors ligne : $montant DA en trop, mis au crédit du client.';
  }

  @override
  String horlogeDecalee(int minutes) {
    return 'Heure de l’appareil décalée de $minutes min : activez « Heure automatique ».';
  }

  @override
  String get codeAnnuleEssais =>
      'Code annulé : trop de codes faux reçus. Un appareil inconnu essaie peut-être de se connecter. Affichez un nouveau code.';

  @override
  String get miseAJourRequise =>
      'Le PC Serveur et cet appareil n’ont pas la même version d’UsiFlow : mettez à jour les deux. Rien n’est perdu en attendant.';

  @override
  String get sauvegardeEndommagee =>
      'Cette copie est abîmée (coupure pendant l’écriture ?) : choisissez une copie plus ancienne.';

  @override
  String conflitDroitsRefuses(String qui, String quoi) {
    return 'Modification refusée par le Serveur : $qui n’a pas le droit « $quoi ». Rien n’a été enregistré ; donnez-lui le droit dans Paramètres → Rôles ou refaites-la avec le bon compte.';
  }

  @override
  String get droitPaiement => 'Encaisser un paiement';

  @override
  String get droitPrix => 'Fixer un prix';

  @override
  String get droitFacture => 'Faire une facture';

  @override
  String get disquePlein =>
      'Disque plein : UsiFlow ne peut plus rien enregistrer. Libérez de la place (photos, vidéos, Téléchargements, anciennes copies), puis réessayez. Rien n’est perdu.';

  @override
  String get disquePleinCourt => 'Disque plein';

  @override
  String get sauvegardeEchoueeCourt => 'Sauvegarde en panne';

  @override
  String get sauvegardeEchouee =>
      'La dernière sauvegarde automatique a échoué : ouvrez Paramètres → Sauvegarde et vérifiez le dossier et la place libre.';

  @override
  String get erreurDepassePrecedente =>
      'Plus de pièces que l’opération précédente n’en a données (faites ou signalées « prêtes »). Vérifiez la quantité, ou demandez au poste précédent de signaler ses pièces prêtes.';

  @override
  String get depassePrecedenteConfirmer =>
      'L’opération précédente n’a pas encore donné autant de pièces. Déclarer quand même ? Le bureau devra vérifier.';

  @override
  String get declarerQuandMeme => 'Déclarer quand même';

  @override
  String conflitDepassePrecedente(String op, String prec, String n) {
    return '$op : $n pièce(s) déclarée(s) de plus que ce que $prec a donné. La pièce reste en Fabrication : vérifiez dans « Pointages à vérifier » (valider ou corriger la quantité).';
  }

  @override
  String get corrigerQuantite => 'Corriger la quantité';

  @override
  String excedentFlux(int n) {
    return '$n de plus que l’opération précédente';
  }

  @override
  String conflitSurplus(String piece, String n, String cible) {
    return '$piece : $n pièce(s) déclarée(s) en plus des $cible demandées (un téléphone hors ligne a travaillé sur un travail retiré ou annulé). Rien n\'est compté deux fois : vérifiez la dernière FIN dans « Pointages à vérifier ».';
  }

  @override
  String get erreurSynchroInterne =>
      'Synchronisation impossible : erreur sur cet appareil (pas le réseau). Redémarrez l\'application ; si cela continue, appelez le responsable.';

  @override
  String travailNonEnvoye(int n, int min) {
    return '$n action(s) pas encore envoyée(s) au PC depuis $min min. Ne désinstallez pas l\'application et rapprochez-vous du Wi-Fi de l\'atelier.';
  }

  @override
  String appareilPasSynchro(int h) {
    return 'pas synchronisé depuis $h h : son travail n\'est peut-être pas arrivé';
  }

  @override
  String get exportExcelEchoueCourt => 'Excel non exporté';

  @override
  String get exportExcelEchoue =>
      'L\'export Excel du jour a échoué (dossier introuvable ou clé USB retirée ?). Vérifiez le dossier dans Paramètres → Sauvegarde, puis « Exporter maintenant ».';

  @override
  String get erreurMachineAuTravail =>
      'Une machine travaille encore sur cette pièce.';

  @override
  String get machineAuTravailConfirmer =>
      'Une machine travaille encore sur cette pièce (DÉBUT pointé). Si vous reculez, son travail est retiré de la file et l\'ouvrier est prévenu ; une FIN qui arriverait ensuite sera signalée au bureau. Reculer quand même ?';

  @override
  String get reculerQuandMeme => 'Reculer quand même';

  @override
  String get matiereRevientAuStock =>
      'De la matière a été prise du magasin pour cette pièce. Revient-elle au stock, ou est-elle déjà coupée / usinée ?';

  @override
  String get matiereRemiseAuStock => 'Elle revient au stock';

  @override
  String get matiereDejaUtilisee => 'Déjà coupée / utilisée';

  @override
  String synchroEnCours(int n) {
    return 'Réception des données… $n lignes';
  }

  @override
  String get notifCommandeModifiee => 'Commande modifiée';

  @override
  String get interrompreUrgence => 'Interrompre pour urgence…';

  @override
  String interrompreAide(int n) {
    return 'Le reste ($n) revient dans la file, juste après le premier travail en attente.';
  }

  @override
  String get dejaFaites => 'Pièces déjà faites';

  @override
  String get travailInterrompu =>
      'Travail interrompu : le reste attend dans la file.';

  @override
  String get transferer => 'Transférer…';

  @override
  String get transfererTitre => 'Transférer le travail';

  @override
  String get transfererAide =>
      'Commencé : le temps est fermé avec la quantité faite, le reste part chez le nouvel ouvrier.';

  @override
  String get versOuvrier => 'Vers l’ouvrier';

  @override
  String get versMachine => 'Sur la machine';

  @override
  String get transfertFait => 'Travail transféré.';

  @override
  String get deplacerFile => 'Déplacer la file…';

  @override
  String get deplacerFileTitre => 'Déplacer la file vers une autre machine';

  @override
  String get deplacerFileAide =>
      'Seuls les travaux pas encore commencés bougent. Un travail commencé se transfère.';

  @override
  String get memesOuvriers => 'Mêmes ouvriers';

  @override
  String fileDeplacee(int n) {
    return '$n travaux déplacés.';
  }

  @override
  String get annulerFinPc => 'Annuler la FIN (erreur)';

  @override
  String get premieresAValider => '1ères pièces à valider';

  @override
  String get controlesIntermediaires => 'Contrôles après une opération';

  @override
  String controleApresOp(String op) {
    return 'Contrôle après $op';
  }

  @override
  String get refuser => 'Refuser';

  @override
  String get premiereValideeMsg => '1ère pièce validée : l’ouvrier continue.';

  @override
  String get premiereRefuseeMsg =>
      '1ère pièce refusée : l’ouvrier est prévenu.';

  @override
  String get decisionRefaire => 'Rebut à refaire';

  @override
  String get decisionDerogation => 'Dérogation client';

  @override
  String get derogationAccord => 'Accepté par (chez le client)';

  @override
  String rejetRefaireAide(int n) {
    return '$n pièces perdues seront refaites : la fabrication repart pour elles depuis la 1ère opération.';
  }

  @override
  String derogationAide(int n) {
    return '$n pièces hors tolérance acceptées par le client : comptées comme bonnes, notées sur le BL.';
  }

  @override
  String get passerEn100 => 'Passer le reste en contrôle 100 %';

  @override
  String controleIntermediaireRetoucheAide(int n) {
    return '$n pièces repartent en retouche sur la même machine ; l’opération suivante attend.';
  }

  @override
  String get controleFait => 'Contrôle enregistré.';

  @override
  String sousDerogation(int n, String qui) {
    return 'dont $n sous dérogation ($qui)';
  }

  @override
  String get optPremiere => '1ère pièce';

  @override
  String get optPremiereAide =>
      'Le contrôleur valide la 1ère pièce avant la série.';

  @override
  String get optControleApres => 'Contrôle après';

  @override
  String get optControleApresAide =>
      'Contrôle après cette opération, avant la suivante.';

  @override
  String get messagesAtelier => 'Messages de l’atelier';

  @override
  String get aucunMessage => 'Aucun message de l’atelier.';

  @override
  String get repondre => 'Répondre';

  @override
  String get reponseLabel => 'Réponse à l’ouvrier';

  @override
  String get reponseEnvoyee => 'Réponse envoyée à l’ouvrier.';

  @override
  String get marquerVu => 'Vu';

  @override
  String get tuileMessages => 'Messages de l’atelier';

  @override
  String get tuileAideMessages => 'Problèmes signalés, pièces ratées';

  @override
  String get tuileControlesAtelier => 'Contrôles en atelier';

  @override
  String get tuileAideControlesAtelier =>
      '1ères pièces, contrôles après une opération';

  @override
  String get pointagesAVerifier => 'Pointages à vérifier';

  @override
  String get pointagesAVerifierAide =>
      'Hors horaires, ou heure donnée de mémoire';

  @override
  String get aucunPointageAVerifier => 'Aucun pointage à vérifier.';

  @override
  String get corrigerHeure => 'Corriger l’heure';

  @override
  String get cEstJuste => 'C’est juste';

  @override
  String get pointageCorrige =>
      'Heure corrigée (l’ancienne reste dans l’historique).';

  @override
  String get travauxOuverts => 'Travaux restés ouverts (FIN oubliée ?)';

  @override
  String get fermerALHeure => 'Fermer à l’heure…';

  @override
  String depuisLe(String h) {
    return 'depuis $h';
  }

  @override
  String typePointage(String t, String h) {
    return '$t à $h';
  }

  @override
  String get pointageReglage => 'Réglage';

  @override
  String get pointageReprise => 'Reprise';

  @override
  String get pointagePause => 'Pause';

  @override
  String get pointageFin => 'Fin';

  @override
  String get pointageDebut => 'Début';

  @override
  String get noteFichePerdue => 'fiche perdue';

  @override
  String get noteHeureDeclaree => 'heure déclarée';

  @override
  String get fichePerdue =>
      'Fiche perdue ou illisible : heures données de mémoire';

  @override
  String get fichePerdueAide => 'Les temps seront marqués « à vérifier ».';

  @override
  String get horairesTitre => 'Horaires de travail';

  @override
  String get horairesAide =>
      'Un temps qui sort de ces horaires (FIN oubliée le soir, travail la nuit ou un jour de repos) est marqué « à vérifier ».';

  @override
  String get heureDebut => 'Début';

  @override
  String get heureFin => 'Fin';

  @override
  String get pauseDejeuner => 'Pause déjeuner (facultative)';

  @override
  String get joursRepos => 'Jours de repos';

  @override
  String get toleranceMinutes => 'Tolérance (min)';

  @override
  String get horairesEnregistres => 'Horaires enregistrés.';

  @override
  String get heureInvalide => 'Format HH:MM';

  @override
  String get actionReglage => 'Réglage commencé';

  @override
  String get actionFinAnnulee => 'FIN annulée (erreur)';

  @override
  String get actionPremierePrete => '1ère pièce envoyée au contrôle';

  @override
  String get actionPremiereValidee => '1ère pièce validée';

  @override
  String get actionPremiereRefusee => '1ère pièce refusée';

  @override
  String get actionInterruption => 'Interrompu pour une urgence';

  @override
  String get actionTransfert => 'Travail transféré';

  @override
  String get actionReleve => 'Relève d’équipe';

  @override
  String get actionProblemeSignale => 'Problème signalé par l’atelier';

  @override
  String get actionProblemeTraite => 'Problème traité par le bureau';

  @override
  String get actionPointageCorrige => 'Heure de pointage corrigée';

  @override
  String get actionPointageValide => 'Pointage vérifié';

  @override
  String get actionControleDerogation => 'Contrôle : accepté sous dérogation';

  @override
  String get actionControleRebut => 'Contrôle : rebut';

  @override
  String get actionControle100 => 'Contrôle passé à 100 %';

  @override
  String get actionControleIntermediaire => 'Contrôle après une opération';

  @override
  String get natureUsinage => 'Usinage';

  @override
  String get natureTraitementThermique => 'Traitement thermique';

  @override
  String get natureTraitementSurface => 'Traitement de surface';

  @override
  String get natureRectification => 'Rectification';

  @override
  String get natureSoudure => 'Soudure';

  @override
  String get naturePeinture => 'Peinture';

  @override
  String get natureMontage => 'Montage';

  @override
  String get natureAutre => 'Autre';

  @override
  String get natureLabel => 'Type d’opération';

  @override
  String get dansAtelier => 'Atelier';

  @override
  String get chezSousTraitant => 'Sous-traitance';

  @override
  String get sousTraitantLabel => 'Sous-traitant';

  @override
  String get ongletNaturesOperation => 'Types d’opération';

  @override
  String get naturesAide =>
      'Usinage, traitement thermique, traitement de surface… Choisissez pour chaque type s’il est fait dans l’atelier ou dehors par défaut (modifiable sur chaque gamme).';

  @override
  String get ajouterNature => 'Ajouter un type';

  @override
  String get nouvelleNatureTitre => 'Nouveau type d’opération';

  @override
  String get dehorsParDefaut => 'Dehors par défaut';

  @override
  String get sousTraitantHabituel => 'Sous-traitant habituel';

  @override
  String get naturesEnregistrees => 'Types d’opération enregistrés.';

  @override
  String get navSousTraitance => 'Sous-traitance';

  @override
  String get sousTitreSousTraitance =>
      'Opérations faites dehors : envoi, retour, retards';

  @override
  String get visiteSousTraitance =>
      'À gauche : les pièces prêtes à partir chez un sous-traitant (traitement thermique, zingage…).\nEnvoyer : quantité, sous-traitant, date de retour prévue.\nÀ droite : les lots dehors ; en rouge, le retour est en retard.\nRéception : pièces bonnes et refusées ; les refusées sont à renvoyer.';

  @override
  String aEnvoyerTitre(int n) {
    return 'À envoyer ($n)';
  }

  @override
  String chezSousTraitantsTitre(int n) {
    return 'Chez les sous-traitants ($n)';
  }

  @override
  String get rienAEnvoyer => 'Aucune pièce à envoyer.';

  @override
  String get aucunEnvoi => 'Aucun lot chez un sous-traitant.';

  @override
  String get envoyer => 'Envoyer';

  @override
  String get envoyerTitre => 'Envoyer chez le sous-traitant';

  @override
  String get retourPrevu => 'Retour prévu';

  @override
  String get numeroBon => 'N° de bon (facultatif)';

  @override
  String get coutDa => 'Coût (DA)';

  @override
  String envoyablesTexte(int n) {
    return '$n pièces prêtes à partir';
  }

  @override
  String get envoiFait => 'Lot envoyé.';

  @override
  String get reception => 'Réception';

  @override
  String get receptionTitre => 'Retour du sous-traitant';

  @override
  String get recuesBonnes => 'Reçues bonnes';

  @override
  String get refuseesARenvoyer => 'Refusées (à renvoyer)';

  @override
  String get defautConstate => 'Défaut constaté';

  @override
  String get receptionFaite => 'Réception enregistrée.';

  @override
  String resteChezSousTraitant(int n) {
    return 'Le reste ($n) reste chez le sous-traitant.';
  }

  @override
  String get annulerEnvoi => 'Annuler l’envoi';

  @override
  String get envoiAnnule => 'Envoi annulé.';

  @override
  String get retourEnRetard => 'Retour en retard';

  @override
  String partiLe(String d) {
    return 'parti le $d';
  }

  @override
  String retourLe(String d) {
    return 'retour prévu le $d';
  }

  @override
  String get erreurOperationExterne =>
      'Cette opération est faite chez un sous-traitant : envoyez-la depuis l’écran Sous-traitance.';

  @override
  String get erreurFournisseurObligatoire => 'Indiquez le sous-traitant.';

  @override
  String get tuileSousTraitance => 'Sous-traitance';

  @override
  String get tuileAideSousTraitance => 'Lots à envoyer ou retours en retard';

  @override
  String etiquetteSousTraitance(String f) {
    return 'Sous-traitance · $f';
  }

  @override
  String get actionSousTraitanceEnvoi => 'Envoyée en sous-traitance';

  @override
  String get actionSousTraitanceReception => 'Retour de sous-traitance';

  @override
  String get actionSousTraitanceAnnulee => 'Envoi en sous-traitance annulé';

  @override
  String commandesFournisseurTitre(int n) {
    return 'Commandes fournisseur en cours ($n)';
  }

  @override
  String get aucuneCommandeFournisseur =>
      'Aucune commande en attente de livraison.';

  @override
  String get besoinAAcheter => 'Besoin à acheter (outillage…)';

  @override
  String get besoinExemple => 'ex. Plaquette CNMG 120408, foret Ø8,5';

  @override
  String get besoinNote => 'Besoin noté aux Achats';

  @override
  String get outillage => 'Outillage';

  @override
  String get aCommander => 'À commander';

  @override
  String get commander => 'Commander';

  @override
  String get commanderAuFournisseur => 'Commander au fournisseur';

  @override
  String get commanderTitre => 'Commande au fournisseur';

  @override
  String get commandeEnvoyee => 'Commande enregistrée';

  @override
  String get quantiteCommandee => 'Quantité commandée';

  @override
  String get dateLivraisonPrevue => 'Livraison promise le';

  @override
  String recuSur(String q) {
    return 'reçu $q';
  }

  @override
  String prevuLe(String d) {
    return 'prévu le $d';
  }

  @override
  String get livraisonEnRetard => 'EN RETARD';

  @override
  String nonConformeTexte(String q, String motif) {
    return '$q non conforme : $motif';
  }

  @override
  String get bcfAide =>
      'Cochez des lignes d’un même fournisseur pour faire un bon de commande';

  @override
  String get bcfUnSeulFournisseur => 'Un bon de commande = un seul fournisseur';

  @override
  String bcfBouton(int n) {
    return 'Bon de commande ($n)';
  }

  @override
  String get bcfCree => 'Bon de commande créé';

  @override
  String get imprimerBcf => 'Imprimer le bon de commande';

  @override
  String get bonCommandeFournisseur => 'Bon de commande';

  @override
  String get annulerAchat => 'Annuler cette ligne';

  @override
  String get achatAnnule => 'Ligne annulée';

  @override
  String manqueMatiereTexte(
    String numero,
    String designation,
    String machine,
    String ouvrier,
    String heure,
  ) {
    return 'Manque matière : $numero · $designation — $machine ($ouvrier) depuis $heure';
  }

  @override
  String resteARecevoir(String q) {
    return 'reste à recevoir $q';
  }

  @override
  String get recuConforme => 'Reçu conforme';

  @override
  String get recuNonConforme => 'Refusé (non conforme)';

  @override
  String get nonConformeAide =>
      'Le fournisseur doit la remplacer : elle reste à recevoir.';

  @override
  String resteAttendu(String q) {
    return 'Encore attendu : $q';
  }

  @override
  String get numeroCoulee => 'N° de coulée';

  @override
  String get numeroCertificat => 'N° de certificat matière';

  @override
  String get lancerPartielTitre => 'Lancer avec la matière reçue';

  @override
  String get lancerPartielAide =>
      'Une partie seulement part en Fabrication ; les autres pièces s’affectent dès que le reste de la matière est reçu.';

  @override
  String get piecesALancer => 'Pièces à lancer maintenant';

  @override
  String piecesEnAttenteMatiere(int n) {
    return '$n pièce(s) attendront la matière';
  }

  @override
  String get lancer => 'Lancer';

  @override
  String get plusDActions => 'Plus d’actions';

  @override
  String lanceePartiellement(int n, int total) {
    return 'Lancée : $n / $total (matière attendue)';
  }

  @override
  String get tuileAchatsRetard => 'Achats à relancer';

  @override
  String get histAchatBesoin => 'Besoin à acheter noté';

  @override
  String get histAchatCommande => 'Commandé au fournisseur';

  @override
  String get histAchatReception => 'Matière reçue';

  @override
  String get histAchatReceptionNonConforme => 'Matière reçue non conforme';

  @override
  String get histAchatAnnule => 'Ligne d’achat annulée';

  @override
  String get histBcfCree => 'Bon de commande fournisseur créé';

  @override
  String get histLancementComplet =>
      'Toute la matière est là : toutes les pièces sont lancées';

  @override
  String get tuileAideAchatsRetard =>
      'Livraisons en retard, machines sans matière';

  @override
  String get reparation => 'Réparation';

  @override
  String get reparationAide =>
      'Réparation / modification d’une pièce du client';

  @override
  String get reparationAideDetail =>
      'Pièce apportée par le client : pas d’achat de matière. Ajoutez une photo de la pièce avec le bouton Plan.';

  @override
  String get etatReception => 'État à la réception';

  @override
  String get erreurTravailEnCours =>
      'Une machine travaille sur cette pièce : terminez ou interrompez d’abord.';

  @override
  String get erreurSousLeDejaFait =>
      'Moins que ce qui est déjà fait ou en cours.';

  @override
  String get erreurPieceTropAvancee =>
      'Pièce trop avancée pour ce changement (contrôlée, livrée ou annulée).';

  @override
  String get prixConvenu => 'Prix convenu / pièce';

  @override
  String prixConvenuGain(String cout, String ecart) {
    return 'Coût réel $cout par pièce : gain $ecart par pièce';
  }

  @override
  String prixConvenuPerte(String cout, String ecart) {
    return 'Coût réel $cout par pièce : PERTE $ecart par pièce';
  }

  @override
  String get erreurDevisDejaConverti =>
      'Ce devis est déjà devenu une commande.';

  @override
  String get erreurDevisPasModifiable =>
      'Devis remplacé, refusé ou déjà converti : faites une nouvelle version.';

  @override
  String get motifSaisie => 'Motif';

  @override
  String get modifierCommande => 'Modifier quantité / délai / prix';

  @override
  String get modifierCommandeAide =>
      'Plus de pièces : elles arrivent dans « À affecter » et un besoin de matière est noté aux Achats. Moins : la file des machines est réduite. Les ouvriers concernés sont prévenus.';

  @override
  String get modifierCommandeExemple =>
      'ex. Le client passe de 50 à 80 (appel du 15/12)';

  @override
  String get commandeModifiee => 'Commande modifiée';

  @override
  String get delaiCommande => 'Délai de la commande';

  @override
  String get delaiDeLaCommande => 'Délai de la commande';

  @override
  String get delaiLigneAide =>
      'Délai propre à cette ligne (sinon celui de la commande)';

  @override
  String dejaFaitOuEnCours(int n) {
    return 'déjà fait / en cours : $n';
  }

  @override
  String get annulerCommande => 'Annuler la commande';

  @override
  String get annulerCommandeAide =>
      'Les pièces pas commencées sont annulées ; la matière prise au magasin y revient et les achats en attente sont annulés.';

  @override
  String get annulerCommandeFaites =>
      'Pour les pièces déjà faites, choisissez :';

  @override
  String piecesFinies(int n) {
    return '$n finie(s)';
  }

  @override
  String get sortLivrer => 'Le client les prend';

  @override
  String get sortStock => 'Au magasin';

  @override
  String get sortRebut => 'Rebut';

  @override
  String get commandeAnnulee => 'Commande annulée';

  @override
  String get commandeAnnuleeCourt => 'Annulée';

  @override
  String get bcClient => 'Bon de commande du client';

  @override
  String get bcClientCourt => 'BC';

  @override
  String get bcClientNumero => 'N° BC client';

  @override
  String get bcClientAide =>
      'Peut être ajouté plus tard ; imprimé sur le BL et la facture';

  @override
  String get bcClientManquant => 'BC client manquant';

  @override
  String get joindreBcClient => 'Joindre le BC (PDF / photo)';

  @override
  String get bcClientJoint => 'BC joint';

  @override
  String get ouvrirBcClient => 'Ouvrir le BC du client';

  @override
  String get commandeOuverte => 'Commande ouverte';

  @override
  String get commandeOuverteAide =>
      'Même pièce livrée par tranches, chaque tranche avec son délai';

  @override
  String get ajouterTranche => 'Ajouter une tranche / ligne';

  @override
  String get reprendreLigne =>
      'Reprendre la ligne (plan, brut, gamme de départ)';

  @override
  String get trancheAjoutee => 'Ligne ajoutée : validez-la pour la lancer';

  @override
  String get repeterEnTranches => 'Répéter en tranches…';

  @override
  String get tranchesAide =>
      'La ligne est copiée : une tranche par délai (même quantité).';

  @override
  String get nombreTranches => 'Nombre de tranches';

  @override
  String get joursEntreTranches => 'Jours entre deux tranches';

  @override
  String get devisExpire => 'Expiré';

  @override
  String get devisRemplace => 'Remplacé';

  @override
  String get devisARelancer => 'À relancer';

  @override
  String get devisRelance => 'Client relancé';

  @override
  String get devisRelanceFaite => 'Relance notée';

  @override
  String get devisNouvelleVersion => 'Nouvelle version';

  @override
  String get devisNouvelleVersionFaite => 'Nouvelle version créée (brouillon)';

  @override
  String get devisModifierLignes => 'Modifier quantités et prix';

  @override
  String get refusPourquoi => 'Pourquoi le client refuse ?';

  @override
  String get refusPrix => 'Prix trop élevé';

  @override
  String get refusDelai => 'Délai trop long';

  @override
  String get refusConcurrent => 'Pris chez un concurrent';

  @override
  String get refusProjetAnnule => 'Projet annulé';

  @override
  String get refusSansReponse => 'Pas de réponse';

  @override
  String get refusAutre => 'Autre';

  @override
  String get refusExemple => 'ex. Concurrent à 4 000 DA';

  @override
  String get conversionAide =>
      'Décochez les lignes que le client ne prend pas ; changez la quantité si besoin. Le prix du devis devient le prix convenu.';

  @override
  String get tuileDevisARelancer => 'Devis à relancer';

  @override
  String get tuileAideDevisARelancer =>
      'Envoyés sans réponse depuis plusieurs jours';

  @override
  String get joursRelanceDevis =>
      'Relancer un devis sans réponse après (jours)';

  @override
  String get histCommandeModifiee => 'Commande modifiée';

  @override
  String get histCommandeAnnulee => 'Commande annulée';

  @override
  String get histPieceAnnulee => 'Ligne annulée';

  @override
  String get histLigneAjoutee => 'Ligne ajoutée';

  @override
  String get histBcClient => 'N° BC client';

  @override
  String get droitLivrerSansPrix => 'Livrer sans prix (prix fixé plus tard)';

  @override
  String get acompte => 'Acompte';

  @override
  String get acompteAide =>
      'Argent reçu avant la livraison. Il devient du crédit client, déduit automatiquement de ses prochains BL.';

  @override
  String acompteEnregistre(String montant) {
    return 'Acompte de $montant enregistré';
  }

  @override
  String get ajouterFraisDivers =>
      'Ajouter des frais divers (transport, emballage…)';

  @override
  String get fraisDiversLibelle => 'Frais divers';

  @override
  String facturerRetouche(String min) {
    return 'Facturer la retouche ($min min)';
  }

  @override
  String get facturerRetoucheAide =>
      'Par défaut, le temps de retouche n’est pas facturé au client (erreur de l’atelier).';

  @override
  String get annulerBl => 'Annuler le BL';

  @override
  String get annulerBlAide =>
      'Le numéro reste, marqué « annulé ». Les pièces redeviennent « à livrer ». Sa facture est annulée aussi. Si des paiements existent, annulez-les d’abord.';

  @override
  String get blAnnule => 'ANNULÉ';

  @override
  String blAnnuleOk(String bl) {
    return '$bl annulé';
  }

  @override
  String get aucunClientARelancer => 'Aucun client ne doit d’argent';

  @override
  String get chequeEcheance => 'Échéance';

  @override
  String get chequeEncaisse => 'Encaissé';

  @override
  String get chequeNonEncaisse => 'chèque pas encore encaissé';

  @override
  String get chequeRejete => 'Rejeté';

  @override
  String chequesEnAttente(int n) {
    return 'Chèques à passer à la banque ($n)';
  }

  @override
  String get commandeFacultative => 'Commande (facultatif)';

  @override
  String get credit => 'Crédit';

  @override
  String get debit => 'Débit';

  @override
  String get solde => 'Solde';

  @override
  String get soldeDu => 'Solde dû';

  @override
  String get soldeInitial => 'Solde au début';

  @override
  String get decisionRetour => 'Décision';

  @override
  String get encaissementGlobal => 'Encaissement global';

  @override
  String get encaissementGlobalAide =>
      'Un seul versement pour plusieurs BL : il règle les plus anciens d’abord. Ce qui dépasse devient du crédit client.';

  @override
  String versementReparti(int n, String credit) {
    return 'Réparti sur $n BL ; crédit client : $credit';
  }

  @override
  String get enregistrerQuandMeme => 'Enregistrer quand même';

  @override
  String get modifConcurrenteTitre => 'Modifiée entre-temps';

  @override
  String modifConcurrenteTexte(String qui, String heure) {
    return '$qui a modifié cette pièce à $heure, pendant que cette fenêtre était ouverte. Vos changements peuvent remplacer les siens.';
  }

  @override
  String get erreurBlDejaFacture =>
      'BL déjà facturé : la remise ne peut plus changer.';

  @override
  String get erreurBlDejaPaye =>
      'Des paiements existent sur ce BL : annulez-les d’abord.';

  @override
  String get erreurBlPrixManquant =>
      'Une ligne du BL n’a pas encore de prix : fixez-le en Tarification avant la facture.';

  @override
  String get erreurLivraisonSansPrix =>
      'Pièce sans prix : il faut le droit « Livrer sans prix » (demandez au responsable).';

  @override
  String get erreurPasUnCheque => 'Ce paiement n’est pas un chèque en attente.';

  @override
  String get erreurRemise =>
      'Remise invalide (négative, plus grande que le BL ou que ce qui reste après les paiements).';

  @override
  String get erreurRienARegler => 'Rien à régler sur ce BL.';

  @override
  String get licenceCopierDemandeTransfert => 'Copier la demande de transfert';

  @override
  String get licenceTransfertTitre => 'Licence d’un autre PC';

  @override
  String get licenceTransfertAide =>
      'Les données viennent d’un autre PC (changement de PC, restauration). Envoyez la demande de transfert à l’éditeur : il renvoie une clé pour ce PC, même date de fin. Installez-la ci-dessous.';

  @override
  String licenceTransfertAlerte(int n) {
    return 'Licence d’un autre PC : encore $n jour(s) pour la transférer';
  }

  @override
  String licenceBandeauTransfert(int n) {
    return 'Licence à transférer : $n j';
  }

  @override
  String get modeAvoir => 'Avoir';

  @override
  String get modeCredit => 'Crédit client';

  @override
  String get modePerte => 'Passé en perte';

  @override
  String get montantAvoir => 'Montant de l’avoir';

  @override
  String get ongletClientsARelancer => 'Clients à relancer';

  @override
  String get passerEnPerte => 'Créance irrécouvrable';

  @override
  String passerEnPerteAide(String montant) {
    return 'Le client ne paiera pas les $montant restants : ils sont passés en perte, le BL est clos et ses pièces archivées. Hors des totaux encaissés.';
  }

  @override
  String get piece => 'Pièce';

  @override
  String get quantiteRevenue => 'Quantité revenue';

  @override
  String surLivrees(int n) {
    return 'sur $n livrée(s) dans ce BL';
  }

  @override
  String get recuLe => 'reçu le';

  @override
  String get releveCompte => 'Relevé de compte';

  @override
  String get remise => 'Remise';

  @override
  String get remiseAide =>
      '0 = pas de remise. Elle apparaît sur le BL et la facture.';

  @override
  String get remiseBl => 'Remise sur le BL';

  @override
  String get remiseEnregistree => 'Remise enregistrée';

  @override
  String get resteDu => 'Reste dû';

  @override
  String get retourAvoir => 'Avoir (rien n’est refait)';

  @override
  String get retourAvoirAide =>
      'Le montant est déduit de ce que le client doit ; le surplus devient du crédit.';

  @override
  String get retourClient => 'Retour client';

  @override
  String get retourEnregistre => 'Retour client enregistré';

  @override
  String get retourRefabrication => 'Refaire les pièces';

  @override
  String get retourRefabricationAide =>
      'Refaites depuis la 1ère opération, puis relivrées sans nouvelle facture.';

  @override
  String get retourRetouche => 'Retoucher';

  @override
  String get retourRetoucheAide =>
      'Retour en Fabrication (comme un rejet au contrôle), puis contrôle et relivraison sans nouvelle facture.';

  @override
  String relivreesSansFacture(int n) {
    return '$n à relivrer sans facture';
  }

  @override
  String get sansPrix => 'sans prix';

  @override
  String get sansPrixAide =>
      'Le prix sera fixé plus tard en Tarification ; il sera reporté sur ce BL avant la facture.';

  @override
  String get total => 'Total';

  @override
  String get totalBrut => 'Total brut';

  @override
  String get tranche0a30 => '0–30 j';

  @override
  String get tranche31a60 => '31–60 j';

  @override
  String get tranche61a90 => '61–90 j';

  @override
  String get trancheplus90 => '> 90 j';

  @override
  String utiliserCredit(String montant) {
    return 'Utiliser le crédit ($montant)';
  }

  @override
  String get chequesAEncaisser => 'Chèques à encaisser';

  @override
  String get tuileAideChequesEchus => 'Chèques échus à passer à la banque';

  @override
  String get histBlAnnule => 'BL annulé';

  @override
  String get histChequeEncaisse => 'Chèque encaissé';

  @override
  String get histChequeRejete => 'Chèque rejeté';

  @override
  String afficherPlus(int n) {
    return 'Afficher plus ($n affichées)';
  }

  @override
  String get devisSupprimerBrouillon => 'Supprimer le brouillon';

  @override
  String devisSupprimerTitre(String numero) {
    return 'Supprimer le devis $numero ?';
  }

  @override
  String get devisSupprimerTexte =>
      'Le devis est retiré de la liste. S\'il remplaçait une version précédente, celle-ci redevient un brouillon modifiable.';

  @override
  String get devisSupprime => 'Brouillon supprimé';

  @override
  String get effacerRecherche => 'Effacer la recherche';

  @override
  String get effacerFiltre => 'Enlever ce filtre';

  @override
  String get effacerFiltres => 'Effacer les filtres';

  @override
  String get rechercherDansListe => 'Rechercher dans la liste…';

  @override
  String get filtreTous => 'Tous';

  @override
  String get filtreEnRetard => 'En retard';

  @override
  String get aucunResultatFiltre =>
      'Aucun résultat avec cette recherche ou ces filtres';

  @override
  String get allerALaPiece => 'Aller à la pièce';

  @override
  String get fichePieceTitre => 'Fiche de la pièce';

  @override
  String get alertesAide =>
      'Clic sur une pièce : aller à sa place dans le programme. Le calendrier change son délai.';

  @override
  String get changerDelai => 'Changer le délai';

  @override
  String delaiActuel(String date) {
    return 'Délai actuel : $date';
  }

  @override
  String nouveauDelai(String date) {
    return 'Nouveau délai : $date';
  }

  @override
  String get choisirNouvelleDate => 'Choisir la nouvelle date';

  @override
  String get delaiCettePiece => 'Cette pièce seulement';

  @override
  String delaiTouteCommande(int n) {
    return 'Toute la commande ($n pièces)';
  }

  @override
  String delaiAussiPropres(int n) {
    return 'Aussi pour les $n lignes qui ont leur propre délai';
  }

  @override
  String get pourquoi => 'Pourquoi ?';

  @override
  String get raisonDelaiClient => 'Demande du client';

  @override
  String get raisonDelaiMatiere => 'Matière en retard';

  @override
  String get raisonDelaiAtelier => 'Retard de l\'atelier';

  @override
  String delaiChange(String numero, String date) {
    return '$numero : nouveau délai le $date';
  }

  @override
  String get notifBureauPause => 'Le bureau a mis ce travail en pause';

  @override
  String get notifBureauFin => 'Le bureau a terminé ce travail';

  @override
  String get premiereAuControle =>
      '1ère pièce au contrôle : attendre la réponse';

  @override
  String get pcDemarrer => 'Démarrer';

  @override
  String get pcReprendre => 'Reprendre';

  @override
  String get pcPause => 'Pause';

  @override
  String get pcTerminer => 'Terminer';

  @override
  String get pcDebutEtFin => 'Début et fin';

  @override
  String get pcDemarrerTitre => 'Démarrer le travail';

  @override
  String get pcReprendreTitre => 'Reprendre le travail';

  @override
  String get pcPauseTitre => 'Mettre en pause';

  @override
  String get pcTerminerTitre => 'Terminer le travail';

  @override
  String pcFaitDemarrer(String numero) {
    return '$numero : le temps tourne';
  }

  @override
  String pcFaitPause(String numero) {
    return '$numero : en pause';
  }

  @override
  String pcFaitTerminer(String numero) {
    return '$numero : travail terminé';
  }

  @override
  String pcEnPauseDepuis(String heure) {
    return 'En pause depuis $heure';
  }

  @override
  String pcEnMarcheDepuis(String heure) {
    return 'En marche depuis $heure';
  }

  @override
  String get pcQuand => 'À quelle heure ?';

  @override
  String get pcMaintenant => 'Maintenant';

  @override
  String get pcAutreHeure => 'Autre heure';

  @override
  String get pcHeureFuture => 'Cette heure n\'est pas encore arrivée.';

  @override
  String pcHeureAvant(String heure) {
    return 'Choisir une heure après $heure (dernier pointage).';
  }

  @override
  String get pcQuantiteBonne => 'Pièces bonnes faites';

  @override
  String pcResteRevient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pièces pas faites : elles reviennent dans « À affecter ».',
      one: '1 pièce pas faite : elle revient dans « À affecter ».',
    );
    return '$_temp0';
  }

  @override
  String get pcTerminerAide =>
      'Le temps s\'arrête. Si c\'était la dernière opération, la pièce passe à l\'étape suivante.';

  @override
  String get finLeLendemain => 'le lendemain';

  @override
  String get rechercherTravail => 'N°, client, ouvrier…';

  @override
  String trouvees(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n trouvées',
      one: '1 trouvée',
      zero: 'aucune trouvée',
    );
    return '$_temp0';
  }

  @override
  String get aucunDansCetteFile => 'Rien ici avec cette recherche';

  @override
  String suiviLimite(int n) {
    return 'Les $n pièces les plus urgentes sont affichées. Utilisez la recherche ou les filtres pour les autres.';
  }

  @override
  String get etatNonPaye => 'Non payé';

  @override
  String get etatPartiel => 'Payé en partie';

  @override
  String get etatPaye => 'Payé';

  @override
  String get etatPerte => 'En perte';

  @override
  String get etatChequeAttente => 'Chèque en attente';

  @override
  String resteAPayer(String montant) {
    return 'reste $montant';
  }

  @override
  String get rechercherLivraison => 'N°, BL, client, pièce…';

  @override
  String get toutLivrer => 'Tout';

  @override
  String get rienLivrer => 'Rien';

  @override
  String get allerEncaisser => 'Aller à l\'encaissement';

  @override
  String get prixParPiece => 'Prix par pièce';

  @override
  String prixQuantiteTotale(int n) {
    return 'Prix pour les $n pièces';
  }

  @override
  String get prixTotalHt => 'Prix total HT (DA)';

  @override
  String prixSoitTotal(String montant, int n) {
    return 'Soit $montant HT pour les $n pièces';
  }

  @override
  String prixSoitUnitaire(String montant, int n) {
    return 'Soit $montant HT par pièce (× $n)';
  }

  @override
  String get rechercherAchat => 'Matière, fournisseur, pièce, BCF…';

  @override
  String get rechercherSousTraitance => 'N°, client, sous-traitant…';

  @override
  String get rechercherDevis => 'N°, client, désignation…';

  @override
  String get actionPointageBureau => 'Temps saisi au bureau (PC)';

  @override
  String get tempsNonSaisiListe =>
      'Pièces passées « sans temps » : leur coût réel est incomplet. Vérifiez leur prix en Tarification.';

  @override
  String get rechercheParametres => 'Nom, rôle, machine…';

  @override
  String get historiqueVide => 'Aucun mouvement pour l\'instant.';

  @override
  String retirerTitre(String nom) {
    return 'Retirer « $nom » ?';
  }

  @override
  String get retirerArchive =>
      'Déjà utilisé : il sera archivé. Son historique reste et vous pourrez le réactiver avec « Afficher les archivés ».';

  @override
  String get retirerSupprime =>
      'Jamais utilisé : il sera supprimé. Vous aurez quelques secondes pour annuler.';

  @override
  String desactiverAppareilTitre(String nom) {
    return 'Désactiver « $nom » ?';
  }

  @override
  String get desactiverAppareilTexte =>
      'Cet appareil ne pourra plus se connecter tant que vous ne le réactivez pas ici.';

  @override
  String get pausePremiere => 'Pause : début';

  @override
  String get pauseDerniere => 'Pause : fin';

  @override
  String get rechercherCourt => 'Rechercher…';

  @override
  String get alertesAppareil => 'Alertes de cet ordinateur';

  @override
  String get deconnexionCourt => 'Sortir';

  @override
  String get formeRond => 'Rond';

  @override
  String get formeCarre => 'Carré';

  @override
  String get formeHexagone => 'Hexagone';

  @override
  String get formePlat => 'Plat';

  @override
  String get formeTube => 'Tube';

  @override
  String get formeTole => 'Tôle / plaque';

  @override
  String get formeAutre => 'Autre';

  @override
  String get coteDiametre => 'Diamètre Ø (mm)';

  @override
  String get coteDiametreExt => 'Ø extérieur (mm)';

  @override
  String get coteCote => 'Côté (mm)';

  @override
  String get coteEntrePlats => 'Entre plats (mm)';

  @override
  String get coteLargeur => 'Largeur (mm)';

  @override
  String get coteEpaisseur => 'Épaisseur (mm)';

  @override
  String get dimensionLibre => 'Description de la dimension';

  @override
  String get dimensionLibreAide => 'Ex. Cornière 40×40×4, brut de fonderie';

  @override
  String nombreDimensions(int n) {
    return '$n dimensions';
  }

  @override
  String get sansMatiere => 'Matière non précisée';

  @override
  String get stockVide => 'Vide';

  @override
  String get toutesLesFormes => 'Toutes les formes';

  @override
  String get formeStock => 'Forme';

  @override
  String get rechercherMatiere => 'Matière, forme…';

  @override
  String get rechercherMachine => 'Machine, type, ouvrier…';

  @override
  String get anneePrecedente => 'Année précédente';

  @override
  String get anneeSuivante => 'Année suivante';

  @override
  String touteLAnnee(String an) {
    return 'Toute l’année $an';
  }

  @override
  String get entreDeuxDates => 'Du … au …';

  @override
  String get dateDeCommande => 'Date de commande';

  @override
  String get dateDuDevis => 'Date du devis';

  @override
  String get dateDuBl => 'Date du BL';

  @override
  String livreeLe(String date) {
    return 'Livrée le $date';
  }

  @override
  String archiveeLe(String date) {
    return 'Archivée le $date';
  }

  @override
  String commandeeLe(String date) {
    return 'Commandée le $date';
  }

  @override
  String get commandesEnCours => 'En cours';

  @override
  String get commandesTerminees => 'Terminées';

  @override
  String get commandesToutes => 'Toutes';

  @override
  String get chercherPartout => 'Chercher dans toutes les commandes';

  @override
  String get delaiPropre => 'Délai propre';

  @override
  String delaiPropreLe(String date) {
    return 'Délai : $date';
  }

  @override
  String get enTranches => 'Répéter en tranches';

  @override
  String get reparationCourt => 'Réparation';

  @override
  String get sectionAAffecter => 'Première opération';

  @override
  String get sectionOperationsSuivantes => 'Opérations suivantes';

  @override
  String affecterOp(int n) {
    return 'Affecter Op. $n';
  }

  @override
  String affecterReste(int n) {
    return 'Affecter le reste ($n)';
  }

  @override
  String affecterOpReste(String op, int n) {
    return 'Op. $op : le reste ($n)';
  }

  @override
  String get autresActions => 'Autres actions';

  @override
  String get bienDemarrerTitre => 'Bien démarrer';

  @override
  String get bienDemarrerAide =>
      'Suivez ces étapes une fois. La carte disparaît quand tout est fait.';

  @override
  String get bienDemarrerEntreprise => 'Entreprise : nom, adresse, téléphone';

  @override
  String get bienDemarrerMachines => 'Ajouter vos machines';

  @override
  String get bienDemarrerUtilisateurs =>
      'Ajouter les utilisateurs et leurs rôles';

  @override
  String get bienDemarrerTelephone => 'Relier un téléphone (QR)';

  @override
  String get bienDemarrerCommande => 'Créer la première commande';

  @override
  String get bienDemarrerDemo => 'Essayer d\'abord avec la démo';

  @override
  String get bienDemarrerMasquer => 'Masquer';

  @override
  String bienDemarrerFaites(int n) {
    return '$n sur 5';
  }

  @override
  String get telSuivi => 'Suivi';

  @override
  String get telMonTravail => 'Mon travail';

  @override
  String get telPlus => 'Plus';

  @override
  String get telLectureSeule =>
      'Lecture seule : demandez au responsable le droit « Modifier » pour cet écran.';

  @override
  String get telSansEcran =>
      'Votre compte n’a pas encore d’écran sur téléphone.';

  @override
  String get telSansEcranAide =>
      'Le responsable l’ouvre sur le PC : Paramètres → Utilisateurs → Accès.';

  @override
  String telHorsLigne(String h) {
    return 'PC injoignable. Voici la liste de $h.';
  }

  @override
  String get telHorsLigneVide =>
      'PC injoignable. Cet écran a besoin du Wi-Fi de l’atelier.';

  @override
  String get telReponsePerdue =>
      'Pas de réponse du PC. Appuyez encore : l’action ne sera pas faite deux fois.';

  @override
  String get telDroitRefuse =>
      'Vous n’avez plus ce droit. Demandez au responsable.';

  @override
  String get telDejaFait =>
      'La pièce a déjà avancé (faite au PC ou sur un autre téléphone).';

  @override
  String get telMiseAJourPc =>
      'Mettez à jour UsiFlow sur le PC pour utiliser cet écran.';

  @override
  String telEnRetard(int n) {
    return 'Pièces en retard ($n)';
  }

  @override
  String get telAucunRetard => 'Aucune pièce en retard.';

  @override
  String get telMachineLibre => 'Libre';

  @override
  String get telRien => 'Rien à faire ici pour l’instant.';

  @override
  String get telAffecterA => 'Affecter à';

  @override
  String telReste(int n) {
    return 'Reste $n';
  }

  @override
  String telAffectee(String numero, String ouvrier) {
    return '$numero affectée à $ouvrier';
  }

  @override
  String get telAucuneMachine => 'Aucune machine disponible avec un ouvrier.';

  @override
  String get telCommentaire => 'Commentaire';

  @override
  String get telCommentaires => 'Commentaires';

  @override
  String get telCommentaireAjoute => 'Commentaire ajouté';

  @override
  String get telPhoto => 'Photo';

  @override
  String get telPrendrePhoto => 'Prendre une photo';

  @override
  String get telChoisirPhoto => 'Choisir dans la galerie';

  @override
  String get telPhotoAjoutee => 'Photo jointe à la pièce';

  @override
  String get telPhotoDefaut => 'Photo du défaut';

  @override
  String get telPhotoPrete => 'Photo prête';

  @override
  String get telPhotoImpossible =>
      'Photo impossible. Autorisez l’appareil photo dans les réglages du téléphone.';

  @override
  String get telControler => 'Contrôler';

  @override
  String telAControler(int n) {
    return 'À contrôler : $n';
  }

  @override
  String telPretes(int n) {
    return 'Prêtes : $n';
  }

  @override
  String get telLivrer => 'Livrer';

  @override
  String get telLivrerTitre => 'Enregistrer la livraison';

  @override
  String get telClientMasque => 'Client (nom masqué)';

  @override
  String accesTitre(String nom) {
    return 'Accès de $nom';
  }

  @override
  String get accesBouton => 'Accès (PC et téléphone)';

  @override
  String get accesAide =>
      'Le rôle donne le départ. Ici, vous réglez cette personne seulement. Chaque changement est noté dans l’historique.';

  @override
  String get accesPc => 'Sur le PC';

  @override
  String get accesDroits => 'Droits particuliers';

  @override
  String get accesTelephone => 'Sur le téléphone';

  @override
  String get accesTelephoneAide =>
      'Tarification, Paiement et Devis montrent les prix : cachés pour tous tant que vous ne les ouvrez pas ici. Il faut aussi un code PIN.';

  @override
  String get accesResponsable =>
      'Le responsable garde tous les droits sur le PC.';

  @override
  String get niveauCache => 'Caché';

  @override
  String get niveauVoir => 'Voir';

  @override
  String get niveauModifier => 'Modifier';

  @override
  String get accesCommeRole => 'Revenir au rôle';

  @override
  String accesEnregistre(String nom) {
    return 'Accès de $nom enregistré';
  }

  @override
  String get accesRegle => 'Accès réglé';

  @override
  String get actionCommentaire => 'Commentaire';

  @override
  String get actionPhotoAjoutee => 'Photo ajoutée';

  @override
  String get telReconnecter =>
      'Votre code PIN a changé ou la connexion est finie. Changez d’utilisateur puis entrez votre code.';

  @override
  String get telPinAbsent =>
      'Ce compte n’a pas de code PIN. Le responsable l’ajoute sur le PC : Paramètres → Utilisateurs.';

  @override
  String get telConnexionPc =>
      'Ce compte se connecte par le PC : vérifiez le Wi-Fi de l’atelier.';

  @override
  String get demoGrandePrete =>
      'Grande démo chargée. Pour changer de compte : déconnectez-vous, puis touchez un compte.';

  @override
  String get demoAncienne =>
      'Cette démo vient d\'une ancienne version : il lui manque les comptes du bureau ou leurs écrans sur téléphone. Rechargez-la (vos vraies données restent).';

  @override
  String get demoRecharger => 'Recharger la démo';

  @override
  String get telPreparer => 'Préparer la gamme';

  @override
  String get telModifierGamme => 'Modifier la gamme';

  @override
  String get telEnvoyerSuite => 'Envoyer à l’étape suivante';

  @override
  String telEnvoyee(String numero) {
    return '$numero envoyée à l’étape suivante';
  }

  @override
  String get telSansGamme =>
      'Aucune opération notée : l’atelier ne saura pas quoi faire. Envoyer quand même ?';

  @override
  String get telPhotoPlan => 'Photo du plan';

  @override
  String get telPhotoPiece => 'Photo de la pièce';

  @override
  String get telPlanAjoute => 'Plan ajouté à la pièce';

  @override
  String get telModifiee =>
      'La pièce a été modifiée au PC ou par un collègue pendant votre saisie.';

  @override
  String telOperationN(int n) {
    return 'Opération $n';
  }

  @override
  String get telMatierePrete => 'Matière prête';

  @override
  String get telMotifRetour => 'Pourquoi la renvoyer ?';

  @override
  String get telPlusOptions => 'Plus de réglages';

  @override
  String get telQueFaire => 'Que faire ?';

  @override
  String get loginChoisirNom => 'Choisir mon nom dans la liste';

  @override
  String get loginChercherNom => 'Chercher un nom…';

  @override
  String get demoIncomplete =>
      'Le chargement de la démo s\'est arrêté avant la fin : elle est vide ou incomplète. Rechargez-la d\'un clic.';

  @override
  String demoEchec(String erreur) {
    return 'La démo n\'a pas pu être chargée ou retirée : $erreur';
  }

  @override
  String get demoAvecTravail =>
      'De vraies commandes existent : retirez la démo pour ne pas la mélanger à votre travail. Vos commandes ne seront pas touchées.';

  @override
  String get telPersonnes => 'Personnes';

  @override
  String get telClientsMasques =>
      'Le nom des clients est caché pour ce compte.';

  @override
  String get telLicenceExpiree =>
      'Licence expirée : plus de nouvelle commande ni de devis.';

  @override
  String get telChoisirClient => 'Choisir le client';

  @override
  String get telDateLivraison => 'Date de livraison';

  @override
  String get telPourquoiDelai => 'Pourquoi le délai change ?';

  @override
  String get telChangerDelai => 'Changer le délai';

  @override
  String get telEnregistrerEnvoyer => 'Enregistrer et envoyer';

  @override
  String get telEnregistrerSeul => 'Enregistrer sans envoyer';

  @override
  String telCommandeCreee(String numero) {
    return 'Commande $numero créée';
  }

  @override
  String telPieceN(int n) {
    return 'Pièce $n';
  }

  @override
  String get telReparation => 'Réparation d’une pièce du client';

  @override
  String telStockEnregistre(String q) {
    return 'Stock enregistré : $q';
  }

  @override
  String get telQuantiteDepart => 'Quantité de départ';

  @override
  String get telAvecSousTraitant => 'Chez les sous-traitants';

  @override
  String telPrixFixe(String numero) {
    return 'Prix fixé pour $numero';
  }

  @override
  String get telAucunPaiement => 'Tout est payé.';

  @override
  String telResteTotal(String montant) {
    return 'Reste à encaisser : $montant';
  }

  @override
  String telPayeSur(String paye, String montant) {
    return 'Payé : $paye sur $montant';
  }

  @override
  String get telEcheanceCheque => 'Date du chèque';

  @override
  String get telCalculerPrix => 'Proposer le prix';

  @override
  String telDevisCree(String numero) {
    return 'Devis $numero créé';
  }

  @override
  String get telAPreparer => 'Prêt à partir';

  @override
  String get telPiecesDuClient => 'Déjà faites pour ce client';

  @override
  String get telSansPin =>
      'Pas de code PIN : ne peut pas encore entrer sur le téléphone.';

  @override
  String get telReglerAcces => 'Régler les accès';

  @override
  String get accesMontrePrix => 'montre les prix';

  @override
  String pcAMettreAJour(String pc, String ici) {
    return 'Le PC a encore la version $pc : installez la $ici sur le PC aussi.';
  }

  @override
  String appareilAMettreAJour(String pc, String ici) {
    return 'Le PC a la version $pc : mettez à jour cet appareil (version $ici).';
  }

  @override
  String tuileAAffecterDetail(int n, int total) {
    return '$n sans machine · $total opérations suivantes';
  }

  @override
  String compteBl(int n) {
    return '$n BL';
  }

  @override
  String ratees(int n) {
    return '$n pièce(s)';
  }

  @override
  String erreurQuantiteMax(String piece, int n) {
    return '$piece : $n au maximum';
  }

  @override
  String prixRebutDeduit(int n, int total) {
    return '$n pièce(s) en rebut, non livrée(s) : le prix est pour les $total bonnes.';
  }

  @override
  String get telChoisirOuvrier => 'Choisissez l’ouvrier';

  @override
  String get telAucunOuvrierAide =>
      'Aucun ouvrier ne sait travailler sur cette machine. Choisissez une autre machine, ou ajoutez-la à un ouvrier dans Paramètres, sur le PC.';

  @override
  String telBonjour(String nom) {
    return 'Bonjour $nom';
  }

  @override
  String telAutresRoles(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n autres rôles',
      one: '1 autre rôle',
    );
    return '$_temp0';
  }

  @override
  String get telAccueil => 'Accueil';

  @override
  String get telMesEcrans => 'Mes écrans';

  @override
  String get telMesEcransAide => 'Seulement ce qui vous est ouvert';

  @override
  String get telScanner => 'Scanner';

  @override
  String get telConnecte => 'Connecté';

  @override
  String telAEnvoyer(int n) {
    return '$n à envoyer';
  }

  @override
  String get telChercherPiece => 'Chercher une pièce, un client…';

  @override
  String get telChercherPieceSeule => 'Chercher une pièce…';

  @override
  String get telAFaire => 'À faire maintenant';

  @override
  String get telToutFait => 'Rien n’attend. Tout est à jour.';

  @override
  String get telRetards => 'En retard';

  @override
  String telPlusAncienne(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'la plus ancienne : $n jours',
      one: 'la plus ancienne : 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get telTitreAffectation => 'À affecter';

  @override
  String get telAideAffectation => 'prêtes, sans machine';

  @override
  String get telTitrePreparation => 'À préparer';

  @override
  String get telAidePreparation => 'plan, gamme, brut';

  @override
  String get telTitreAchats => 'À acheter';

  @override
  String get telAideAchats => 'matière manquante';

  @override
  String get telTitreControle => 'À contrôler';

  @override
  String get telAideControle => 'finies par les ouvriers';

  @override
  String get telTitreLivraison => 'À livrer';

  @override
  String get telAideLivraison => 'contrôlées, prêtes';

  @override
  String get telTitreCommandes => 'Commandes à valider';

  @override
  String get telAideCommandes => 'pas encore envoyées à l’atelier';

  @override
  String get telTitreSousTraitance => 'Sous-traitance';

  @override
  String get telAideSousTraitance => 'à envoyer, ou retour en retard';

  @override
  String get telTitreTarification => 'Prix à fixer';

  @override
  String get telAideTarification => 'contrôlées, sans prix';

  @override
  String get telTitrePaiement => 'À encaisser';

  @override
  String get telAidePaiement => 'bons de livraison pas payés';

  @override
  String get telAtelierMaintenant => 'Atelier en ce moment';

  @override
  String get telEnMarche => 'en marche';

  @override
  String get telEnPauseMin => 'en pause';

  @override
  String get telLibres => 'libres';

  @override
  String get telEnPanne => 'en panne';

  @override
  String get telGroupeAtelier => 'Atelier';

  @override
  String get telGroupeCommandes => 'Commandes et matière';

  @override
  String get telGroupeArgent => 'Argent';

  @override
  String get telGroupeReglages => 'Réglages';

  @override
  String telRetardJours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'En retard de $n jours',
      one: 'En retard de 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get telAujourdhui => 'Aujourd’hui';

  @override
  String telDansJours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Dans $n jours',
      one: 'Dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String telNbPieces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pièces',
      one: '1 pièce',
    );
    return '$_temp0';
  }

  @override
  String get telPlanJoint => 'Plan joint';

  @override
  String get telPiecesMot => 'pièces';

  @override
  String telMinutes(int n) {
    return '$n min';
  }

  @override
  String get telParPiece => 'par pièce';

  @override
  String get telEnsuite => 'Ensuite';

  @override
  String telMinutesTexte(String m) {
    return '$m min';
  }

  @override
  String demoMasqueeTravail(int n) {
    return 'Masqué : $n commande(s) en cours. Le mode démo revient quand elles sont terminées ou annulées, pour ne pas se mélanger à votre travail.';
  }

  @override
  String get pinSansTelephone => 'Vide : sans téléphone, fiche papier';

  @override
  String get receptionFournisseurTitre => 'Réception de la matière';

  @override
  String auMaximum(int n) {
    return '$n au maximum';
  }

  @override
  String tropRecues(int recues, int envoyees) {
    return '$recues saisies, mais seulement $envoyees envoyées';
  }

  @override
  String get remiseTropGrande => 'La remise dépasse le total du BL';

  @override
  String controleReste(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n acceptées',
      one: '$n acceptée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m restent à contrôler',
      one: '$m reste à contrôler',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String photoDu(String date) {
    return 'Photo du $date';
  }

  @override
  String voirPhotos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Voir les $n photos',
      one: 'Voir la photo',
    );
    return '$_temp0';
  }
}
