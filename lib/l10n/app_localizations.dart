import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'UsiFlow'**
  String get appName;

  /// No description provided for @actionEnregistrer.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get actionEnregistrer;

  /// No description provided for @actionAnnuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get actionAnnuler;

  /// No description provided for @actionFermer.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get actionFermer;

  /// No description provided for @actionModifier.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get actionModifier;

  /// No description provided for @actionSupprimer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get actionSupprimer;

  /// No description provided for @actionArchiver.
  ///
  /// In fr, this message translates to:
  /// **'Archiver'**
  String get actionArchiver;

  /// No description provided for @actionReactiver.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get actionReactiver;

  /// No description provided for @actionAjouter.
  ///
  /// In fr, this message translates to:
  /// **'+ Ajouter'**
  String get actionAjouter;

  /// No description provided for @actionContinuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get actionContinuer;

  /// No description provided for @actionRetour.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get actionRetour;

  /// No description provided for @actionReessayer.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get actionReessayer;

  /// No description provided for @actionConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get actionConfirmer;

  /// No description provided for @actionAnnulerToast.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get actionAnnulerToast;

  /// No description provided for @champObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get champObligatoire;

  /// No description provided for @marqueObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'* obligatoire'**
  String get marqueObligatoire;

  /// No description provided for @optionnel.
  ///
  /// In fr, this message translates to:
  /// **'optionnel'**
  String get optionnel;

  /// No description provided for @oui.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get oui;

  /// No description provided for @non.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get non;

  /// No description provided for @jamais.
  ///
  /// In fr, this message translates to:
  /// **'Jamais'**
  String get jamais;

  /// No description provided for @langue.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get langue;

  /// No description provided for @langueFr.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get langueFr;

  /// No description provided for @langueAr.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get langueAr;

  /// No description provided for @langueEn.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get langueEn;

  /// No description provided for @erreurInattendue.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue : {detail}'**
  String erreurInattendue(String detail);

  /// No description provided for @chargement.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get chargement;

  /// No description provided for @modeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Comment cet appareil sera-t-il utilisé ?'**
  String get modeTitre;

  /// No description provided for @modeSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Ce choix se fait une seule fois. Il peut être changé plus tard depuis Paramètres → Appareils.'**
  String get modeSousTitre;

  /// No description provided for @modeServeur.
  ///
  /// In fr, this message translates to:
  /// **'Serveur (PC principal)'**
  String get modeServeur;

  /// No description provided for @modeServeurDesc.
  ///
  /// In fr, this message translates to:
  /// **'Garde la base de données, les plans et la licence. Un seul Serveur par atelier ; les autres appareils s’y connectent par le réseau local, sans internet.'**
  String get modeServeurDesc;

  /// No description provided for @modePosteClient.
  ///
  /// In fr, this message translates to:
  /// **'Poste client (autre PC du bureau)'**
  String get modePosteClient;

  /// No description provided for @modePosteClientDesc.
  ///
  /// In fr, this message translates to:
  /// **'Se connecte au Serveur. Continue à fonctionner hors ligne avec une copie locale et envoie les actions au retour du réseau.'**
  String get modePosteClientDesc;

  /// No description provided for @modeTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone / tablette d’atelier'**
  String get modeTelephone;

  /// No description provided for @modeTelephoneDesc.
  ///
  /// In fr, this message translates to:
  /// **'Pour les ouvriers : connexion par PIN, gros boutons, fonctionne hors ligne.'**
  String get modeTelephoneDesc;

  /// No description provided for @modeUnSeulServeur.
  ///
  /// In fr, this message translates to:
  /// **'Attention : un seul Serveur par atelier. S’il en existe déjà un, choisissez « Poste client ».'**
  String get modeUnSeulServeur;

  /// No description provided for @assistantTitre.
  ///
  /// In fr, this message translates to:
  /// **'Premier démarrage du Serveur'**
  String get assistantTitre;

  /// No description provided for @assistantSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Deux informations suffisent pour commencer. Machines, ouvriers et clients s’ajoutent ensuite dans Paramètres.'**
  String get assistantSousTitre;

  /// No description provided for @assistantAtelier.
  ///
  /// In fr, this message translates to:
  /// **'Votre atelier'**
  String get assistantAtelier;

  /// No description provided for @nomAtelier.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l’atelier'**
  String get nomAtelier;

  /// No description provided for @assistantResponsable.
  ///
  /// In fr, this message translates to:
  /// **'Compte du responsable (administrateur)'**
  String get assistantResponsable;

  /// No description provided for @assistantCreer.
  ///
  /// In fr, this message translates to:
  /// **'Créer et ouvrir UsiFlow'**
  String get assistantCreer;

  /// No description provided for @nom.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get nom;

  /// No description provided for @nomComplet.
  ///
  /// In fr, this message translates to:
  /// **'Nom et prénom'**
  String get nomComplet;

  /// No description provided for @identifiant.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant (connexion PC)'**
  String get identifiant;

  /// No description provided for @motDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get motDePasse;

  /// No description provided for @motDePasseConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get motDePasseConfirmation;

  /// No description provided for @motDePasseConserver.
  ///
  /// In fr, this message translates to:
  /// **'Laisser vide pour ne pas changer'**
  String get motDePasseConserver;

  /// No description provided for @pin.
  ///
  /// In fr, this message translates to:
  /// **'PIN téléphone ({longueur} chiffres)'**
  String pin(int longueur);

  /// No description provided for @fonction.
  ///
  /// In fr, this message translates to:
  /// **'Fonction (texte libre)'**
  String get fonction;

  /// No description provided for @roles.
  ///
  /// In fr, this message translates to:
  /// **'Rôles'**
  String get roles;

  /// No description provided for @fichePapierDefaut.
  ///
  /// In fr, this message translates to:
  /// **'Fiche papier par défaut'**
  String get fichePapierDefaut;

  /// No description provided for @fichePapierDefautAide.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre l’impression de la fiche suiveuse à chaque affectation. N’empêche pas l’impression pour les autres.'**
  String get fichePapierDefautAide;

  /// No description provided for @erreurMotDePasseCourt.
  ///
  /// In fr, this message translates to:
  /// **'Au moins {min} caractères.'**
  String erreurMotDePasseCourt(int min);

  /// No description provided for @erreurMotsDePasseDifferents.
  ///
  /// In fr, this message translates to:
  /// **'Les deux mots de passe ne sont pas identiques.'**
  String get erreurMotsDePasseDifferents;

  /// No description provided for @erreurPin.
  ///
  /// In fr, this message translates to:
  /// **'Le PIN doit contenir exactement {longueur} chiffres.'**
  String erreurPin(int longueur);

  /// No description provided for @erreurIdentifiantPris.
  ///
  /// In fr, this message translates to:
  /// **'Cet identifiant est déjà utilisé.'**
  String get erreurIdentifiantPris;

  /// No description provided for @erreurAucunAcces.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins un moyen de connexion : mot de passe (PC) ou PIN (téléphone).'**
  String get erreurAucunAcces;

  /// No description provided for @erreurMotDePasseSansIdentifiant.
  ///
  /// In fr, this message translates to:
  /// **'Un mot de passe PC nécessite un identifiant.'**
  String get erreurMotDePasseSansIdentifiant;

  /// No description provided for @erreurAucunRole.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un rôle.'**
  String get erreurAucunRole;

  /// No description provided for @connexionServeurTitre.
  ///
  /// In fr, this message translates to:
  /// **'Connexion au Serveur'**
  String get connexionServeurTitre;

  /// No description provided for @connexionServeurSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Le Serveur est le PC principal de l’atelier. Il doit être allumé et sur le même réseau (Wi-Fi ou câble).'**
  String get connexionServeurSousTitre;

  /// No description provided for @adresseServeur.
  ///
  /// In fr, this message translates to:
  /// **'Adresse IP du Serveur'**
  String get adresseServeur;

  /// No description provided for @adresseServeurExemple.
  ///
  /// In fr, this message translates to:
  /// **'ex. 192.168.1.10'**
  String get adresseServeurExemple;

  /// No description provided for @port.
  ///
  /// In fr, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @nomAppareil.
  ///
  /// In fr, this message translates to:
  /// **'Nom de cet appareil'**
  String get nomAppareil;

  /// No description provided for @nomAppareilExemple.
  ///
  /// In fr, this message translates to:
  /// **'ex. Téléphone Tour CN 1'**
  String get nomAppareilExemple;

  /// No description provided for @codeAppairage.
  ///
  /// In fr, this message translates to:
  /// **'Code d’appairage'**
  String get codeAppairage;

  /// No description provided for @codeAppairageAide.
  ///
  /// In fr, this message translates to:
  /// **'Affiché sur le Serveur : Paramètres → Appareils → Appairer un appareil.'**
  String get codeAppairageAide;

  /// No description provided for @testerConnexion.
  ///
  /// In fr, this message translates to:
  /// **'Tester la connexion'**
  String get testerConnexion;

  /// No description provided for @serveurTrouve.
  ///
  /// In fr, this message translates to:
  /// **'Serveur trouvé : {atelier}'**
  String serveurTrouve(String atelier);

  /// No description provided for @serveurInjoignable.
  ///
  /// In fr, this message translates to:
  /// **'Serveur injoignable. Vérifiez l’adresse, le Wi-Fi et que UsiFlow est ouvert sur le Serveur.'**
  String get serveurInjoignable;

  /// No description provided for @versionIncompatible.
  ///
  /// In fr, this message translates to:
  /// **'Versions différentes : mettez à jour UsiFlow sur cet appareil (Serveur : {serveur}, appareil : {local}).'**
  String versionIncompatible(String serveur, String local);

  /// No description provided for @appairer.
  ///
  /// In fr, this message translates to:
  /// **'Appairer et synchroniser'**
  String get appairer;

  /// No description provided for @codeInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Code d’appairage invalide ou expiré. Générez-en un nouveau sur le Serveur.'**
  String get codeInvalide;

  /// No description provided for @appareilDesactive.
  ///
  /// In fr, this message translates to:
  /// **'Cet appareil a été désactivé par le responsable.'**
  String get appareilDesactive;

  /// No description provided for @synchronisationEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation…'**
  String get synchronisationEnCours;

  /// No description provided for @synchronisationReussie.
  ///
  /// In fr, this message translates to:
  /// **'{lignes} éléments reçus du Serveur.'**
  String synchronisationReussie(int lignes);

  /// No description provided for @connexionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get connexionTitre;

  /// No description provided for @seConnecter.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get seConnecter;

  /// No description provided for @erreurIdentifiants.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant ou mot de passe incorrect.'**
  String get erreurIdentifiants;

  /// No description provided for @erreurVerrouille.
  ///
  /// In fr, this message translates to:
  /// **'Trop d’essais. Réessayez dans {minutes} min ou demandez au responsable.'**
  String erreurVerrouille(int minutes);

  /// No description provided for @erreurCompteArchive.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte est archivé.'**
  String get erreurCompteArchive;

  /// No description provided for @erreurPinIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'PIN incorrect. Encore {restants} essai(s).'**
  String erreurPinIncorrect(int restants);

  /// No description provided for @quiEtesVous.
  ///
  /// In fr, this message translates to:
  /// **'Qui êtes-vous ?'**
  String get quiEtesVous;

  /// No description provided for @dernier.
  ///
  /// In fr, this message translates to:
  /// **'Dernier'**
  String get dernier;

  /// No description provided for @codePin.
  ///
  /// In fr, this message translates to:
  /// **'Code PIN'**
  String get codePin;

  /// No description provided for @effacer.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get effacer;

  /// No description provided for @ok.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @aucunUtilisateurPin.
  ///
  /// In fr, this message translates to:
  /// **'Aucun utilisateur n’a de PIN. Le responsable l’ajoute dans Paramètres → Utilisateurs.'**
  String get aucunUtilisateurPin;

  /// No description provided for @changerUtilisateur.
  ///
  /// In fr, this message translates to:
  /// **'Changer d’utilisateur'**
  String get changerUtilisateur;

  /// No description provided for @deconnexion.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get deconnexion;

  /// No description provided for @rechercher.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher : n° commande, pièce, BL, société…'**
  String get rechercher;

  /// No description provided for @rechercheAucun.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat.'**
  String get rechercheAucun;

  /// No description provided for @rechercheAide.
  ///
  /// In fr, this message translates to:
  /// **'Résultats pendant la frappe · Entrée ouvre la fiche'**
  String get rechercheAide;

  /// No description provided for @nouvelleCommande.
  ///
  /// In fr, this message translates to:
  /// **'+ Nouvelle commande'**
  String get nouvelleCommande;

  /// No description provided for @serveurActif.
  ///
  /// In fr, this message translates to:
  /// **'Serveur actif · {appareils} appareil(s) appairé(s)'**
  String serveurActif(int appareils);

  /// No description provided for @posteConnecte.
  ///
  /// In fr, this message translates to:
  /// **'Connecté au Serveur'**
  String get posteConnecte;

  /// No description provided for @horsLigne.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get horsLigne;

  /// No description provided for @actionsEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'{n} action(s) en attente d’envoi'**
  String actionsEnAttente(int n);

  /// No description provided for @toutEstEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Tout est envoyé'**
  String get toutEstEnvoye;

  /// No description provided for @sauvegardeNonConfiguree.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde : à configurer'**
  String get sauvegardeNonConfiguree;

  /// No description provided for @moduleAVenirTitre.
  ///
  /// In fr, this message translates to:
  /// **'Module en construction'**
  String get moduleAVenirTitre;

  /// No description provided for @moduleAVenir.
  ///
  /// In fr, this message translates to:
  /// **'Cet écran arrive dans la prochaine phase de construction. La base de données est déjà prête pour lui.'**
  String get moduleAVenir;

  /// No description provided for @accesRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Vous n’avez pas accès à cet écran.'**
  String get accesRefuse;

  /// No description provided for @navTodo.
  ///
  /// In fr, this message translates to:
  /// **'À faire maintenant'**
  String get navTodo;

  /// No description provided for @sousTitreTodo.
  ///
  /// In fr, this message translates to:
  /// **'Jeudi · ce qui demande une action'**
  String get sousTitreTodo;

  /// No description provided for @navSuivi.
  ///
  /// In fr, this message translates to:
  /// **'Suivi des pièces'**
  String get navSuivi;

  /// No description provided for @sousTitreSuivi.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les pièces actives, par étape'**
  String get sousTitreSuivi;

  /// No description provided for @navCommandes.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get navCommandes;

  /// No description provided for @sousTitreCommandes.
  ///
  /// In fr, this message translates to:
  /// **'La société d’abord, puis la pièce'**
  String get sousTitreCommandes;

  /// No description provided for @navAffectation.
  ///
  /// In fr, this message translates to:
  /// **'Affectation'**
  String get navAffectation;

  /// No description provided for @sousTitreAffectation.
  ///
  /// In fr, this message translates to:
  /// **'Glissez une pièce vers une machine'**
  String get sousTitreAffectation;

  /// No description provided for @navSaisie.
  ///
  /// In fr, this message translates to:
  /// **'Saisie fiche suiveuse'**
  String get navSaisie;

  /// No description provided for @sousTitreSaisie.
  ///
  /// In fr, this message translates to:
  /// **'Fiche papier remplie à la machine, recopiée ici ensuite'**
  String get sousTitreSaisie;

  /// No description provided for @navAchats.
  ///
  /// In fr, this message translates to:
  /// **'Achats'**
  String get navAchats;

  /// No description provided for @sousTitreAchats.
  ///
  /// In fr, this message translates to:
  /// **'Matières à acheter, groupées par matière'**
  String get sousTitreAchats;

  /// No description provided for @navControle.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle'**
  String get navControle;

  /// No description provided for @sousTitreControle.
  ///
  /// In fr, this message translates to:
  /// **'Pièces terminées, les plus anciennes et urgentes en premier'**
  String get sousTitreControle;

  /// No description provided for @navTarification.
  ///
  /// In fr, this message translates to:
  /// **'Tarification'**
  String get navTarification;

  /// No description provided for @sousTitreTarification.
  ///
  /// In fr, this message translates to:
  /// **'Pièces acceptées au contrôle : calculer puis fixer le prix'**
  String get sousTitreTarification;

  /// No description provided for @navLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Livraison & paiement'**
  String get navLivraison;

  /// No description provided for @sousTitreLivraison.
  ///
  /// In fr, this message translates to:
  /// **'BL par client, puis paiements complets ou partiels'**
  String get sousTitreLivraison;

  /// No description provided for @navArchive.
  ///
  /// In fr, this message translates to:
  /// **'Archive'**
  String get navArchive;

  /// No description provided for @sousTitreArchive.
  ///
  /// In fr, this message translates to:
  /// **'Pièces livrées et payées'**
  String get sousTitreArchive;

  /// No description provided for @navNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @sousTitreNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Pièces rejetées à réaffecter, et alertes'**
  String get sousTitreNotifications;

  /// No description provided for @navParametres.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get navParametres;

  /// No description provided for @sousTitreParametres.
  ///
  /// In fr, this message translates to:
  /// **'Tout est modifiable, rien n’est figé dans le code'**
  String get sousTitreParametres;

  /// No description provided for @tuileAAffecter.
  ///
  /// In fr, this message translates to:
  /// **'À affecter'**
  String get tuileAAffecter;

  /// No description provided for @tuileAideAAffecter.
  ///
  /// In fr, this message translates to:
  /// **'Prêtes, sans machine'**
  String get tuileAideAAffecter;

  /// No description provided for @tuileRejetees.
  ///
  /// In fr, this message translates to:
  /// **'Rejetées'**
  String get tuileRejetees;

  /// No description provided for @tuileAideRejetees.
  ///
  /// In fr, this message translates to:
  /// **'Retour du contrôle'**
  String get tuileAideRejetees;

  /// No description provided for @tuileEnRetard.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get tuileEnRetard;

  /// No description provided for @tuileAideEnRetard.
  ///
  /// In fr, this message translates to:
  /// **'Délai dépassé'**
  String get tuileAideEnRetard;

  /// No description provided for @tuileTempsAVerifier.
  ///
  /// In fr, this message translates to:
  /// **'Temps à vérifier'**
  String get tuileTempsAVerifier;

  /// No description provided for @tuileAideTempsAVerifier.
  ///
  /// In fr, this message translates to:
  /// **'Non saisi ou hors horaires'**
  String get tuileAideTempsAVerifier;

  /// No description provided for @tuileMatiereNonAchetee.
  ///
  /// In fr, this message translates to:
  /// **'Matière non achetée'**
  String get tuileMatiereNonAchetee;

  /// No description provided for @tuileAideMatiereNonAchetee.
  ///
  /// In fr, this message translates to:
  /// **'En attente des Achats'**
  String get tuileAideMatiereNonAchetee;

  /// No description provided for @tuileFichesNonRendues.
  ///
  /// In fr, this message translates to:
  /// **'Fiches non rendues'**
  String get tuileFichesNonRendues;

  /// No description provided for @tuileAideFichesNonRendues.
  ///
  /// In fr, this message translates to:
  /// **'Imprimées, pas encore saisies'**
  String get tuileAideFichesNonRendues;

  /// No description provided for @machines.
  ///
  /// In fr, this message translates to:
  /// **'Machines'**
  String get machines;

  /// No description provided for @aucuneMachine.
  ///
  /// In fr, this message translates to:
  /// **'Aucune machine pour l’instant. Elles s’ajoutent dans Paramètres → Machines.'**
  String get aucuneMachine;

  /// No description provided for @machineActive.
  ///
  /// In fr, this message translates to:
  /// **'En service'**
  String get machineActive;

  /// No description provided for @machineEnPanne.
  ///
  /// In fr, this message translates to:
  /// **'En panne'**
  String get machineEnPanne;

  /// No description provided for @bienvenue.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {nom}'**
  String bienvenue(String nom);

  /// No description provided for @etapeCommande.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get etapeCommande;

  /// No description provided for @etapeIngenieur.
  ///
  /// In fr, this message translates to:
  /// **'Préparation'**
  String get etapeIngenieur;

  /// No description provided for @etapeAchats.
  ///
  /// In fr, this message translates to:
  /// **'Achats matière'**
  String get etapeAchats;

  /// No description provided for @etapeFabrication.
  ///
  /// In fr, this message translates to:
  /// **'Fabrication'**
  String get etapeFabrication;

  /// No description provided for @etapeControle.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle'**
  String get etapeControle;

  /// No description provided for @etapeTarification.
  ///
  /// In fr, this message translates to:
  /// **'Tarification'**
  String get etapeTarification;

  /// No description provided for @etapeLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get etapeLivraison;

  /// No description provided for @etapePaiement.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get etapePaiement;

  /// No description provided for @etapeArchive.
  ///
  /// In fr, this message translates to:
  /// **'Archive'**
  String get etapeArchive;

  /// No description provided for @roleResponsable.
  ///
  /// In fr, this message translates to:
  /// **'Responsable'**
  String get roleResponsable;

  /// No description provided for @roleIngenieur.
  ///
  /// In fr, this message translates to:
  /// **'Ingénieur / Méthodes'**
  String get roleIngenieur;

  /// No description provided for @roleAchats.
  ///
  /// In fr, this message translates to:
  /// **'Achats'**
  String get roleAchats;

  /// No description provided for @roleOuvrier.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier'**
  String get roleOuvrier;

  /// No description provided for @roleControle.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle qualité'**
  String get roleControle;

  /// No description provided for @roleFacturation.
  ///
  /// In fr, this message translates to:
  /// **'Tarification / Facturation'**
  String get roleFacturation;

  /// No description provided for @roleLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get roleLivraison;

  /// No description provided for @droitAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Tous les droits (administrateur)'**
  String get droitAdmin;

  /// No description provided for @droitVoirPrix.
  ///
  /// In fr, this message translates to:
  /// **'Voir les prix'**
  String get droitVoirPrix;

  /// No description provided for @droitVoirClients.
  ///
  /// In fr, this message translates to:
  /// **'Voir les clients'**
  String get droitVoirClients;

  /// No description provided for @droitAffecter.
  ///
  /// In fr, this message translates to:
  /// **'Affecter'**
  String get droitAffecter;

  /// No description provided for @droitRetourArriere.
  ///
  /// In fr, this message translates to:
  /// **'Retour arrière'**
  String get droitRetourArriere;

  /// No description provided for @droitParametres.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get droitParametres;

  /// No description provided for @motifPanne.
  ///
  /// In fr, this message translates to:
  /// **'Panne'**
  String get motifPanne;

  /// No description provided for @motifManqueMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Manque matière'**
  String get motifManqueMatiere;

  /// No description provided for @motifReglage.
  ///
  /// In fr, this message translates to:
  /// **'Réglage'**
  String get motifReglage;

  /// No description provided for @motifAttenteControle.
  ///
  /// In fr, this message translates to:
  /// **'Attente contrôle'**
  String get motifAttenteControle;

  /// No description provided for @motifPause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get motifPause;

  /// No description provided for @motifCoupure.
  ///
  /// In fr, this message translates to:
  /// **'Coupure électrique'**
  String get motifCoupure;

  /// No description provided for @motifCoteHorsTolerance.
  ///
  /// In fr, this message translates to:
  /// **'Cote hors tolérance'**
  String get motifCoteHorsTolerance;

  /// No description provided for @motifEtatSurface.
  ///
  /// In fr, this message translates to:
  /// **'État de surface'**
  String get motifEtatSurface;

  /// No description provided for @motifConfirmeParErreur.
  ///
  /// In fr, this message translates to:
  /// **'Confirmé par erreur'**
  String get motifConfirmeParErreur;

  /// No description provided for @motifErreurSaisie.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de saisie'**
  String get motifErreurSaisie;

  /// No description provided for @motifDemandeClient.
  ///
  /// In fr, this message translates to:
  /// **'Demande du client'**
  String get motifDemandeClient;

  /// No description provided for @motifAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get motifAutre;

  /// No description provided for @prioriteUrgente.
  ///
  /// In fr, this message translates to:
  /// **'Urgente'**
  String get prioriteUrgente;

  /// No description provided for @prioriteNormale.
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get prioriteNormale;

  /// No description provided for @prioriteBasse.
  ///
  /// In fr, this message translates to:
  /// **'Basse'**
  String get prioriteBasse;

  /// No description provided for @ongletUtilisateurs.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get ongletUtilisateurs;

  /// No description provided for @ongletRoles.
  ///
  /// In fr, this message translates to:
  /// **'Rôles'**
  String get ongletRoles;

  /// No description provided for @ongletAppareils.
  ///
  /// In fr, this message translates to:
  /// **'Appareils'**
  String get ongletAppareils;

  /// No description provided for @ongletMachines.
  ///
  /// In fr, this message translates to:
  /// **'Machines'**
  String get ongletMachines;

  /// No description provided for @ongletEtapes.
  ///
  /// In fr, this message translates to:
  /// **'Étapes'**
  String get ongletEtapes;

  /// No description provided for @ongletMotifs.
  ///
  /// In fr, this message translates to:
  /// **'Motifs'**
  String get ongletMotifs;

  /// No description provided for @ongletTarification.
  ///
  /// In fr, this message translates to:
  /// **'Tarification'**
  String get ongletTarification;

  /// No description provided for @ongletNumerotation.
  ///
  /// In fr, this message translates to:
  /// **'Numérotation'**
  String get ongletNumerotation;

  /// No description provided for @ongletEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise'**
  String get ongletEntreprise;

  /// No description provided for @colNom.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get colNom;

  /// No description provided for @colFonction.
  ///
  /// In fr, this message translates to:
  /// **'Fonction'**
  String get colFonction;

  /// No description provided for @colRoles.
  ///
  /// In fr, this message translates to:
  /// **'Rôles'**
  String get colRoles;

  /// No description provided for @colConnexion.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get colConnexion;

  /// No description provided for @colEtat.
  ///
  /// In fr, this message translates to:
  /// **'État'**
  String get colEtat;

  /// No description provided for @colType.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get colType;

  /// No description provided for @colDerniereSynchro.
  ///
  /// In fr, this message translates to:
  /// **'Dernière synchro'**
  String get colDerniereSynchro;

  /// No description provided for @etatActif.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get etatActif;

  /// No description provided for @etatArchive.
  ///
  /// In fr, this message translates to:
  /// **'Archivé'**
  String get etatArchive;

  /// No description provided for @etatDesactive.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé'**
  String get etatDesactive;

  /// No description provided for @connexionPc.
  ///
  /// In fr, this message translates to:
  /// **'PC'**
  String get connexionPc;

  /// No description provided for @connexionPin.
  ///
  /// In fr, this message translates to:
  /// **'PIN'**
  String get connexionPin;

  /// No description provided for @afficherArchives.
  ///
  /// In fr, this message translates to:
  /// **'Afficher les archivés'**
  String get afficherArchives;

  /// No description provided for @nouvelUtilisateur.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel utilisateur'**
  String get nouvelUtilisateur;

  /// No description provided for @modifierUtilisateur.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’utilisateur'**
  String get modifierUtilisateur;

  /// No description provided for @regleSuppression.
  ///
  /// In fr, this message translates to:
  /// **'Un utilisateur sans historique est supprimé ; avec historique il est archivé (ses pièces et temps restent à son nom).'**
  String get regleSuppression;

  /// No description provided for @dernierAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Impossible : c’est le dernier responsable actif. Donnez d’abord le rôle Responsable à quelqu’un d’autre.'**
  String get dernierAdmin;

  /// No description provided for @pasSoiMeme.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas archiver ou supprimer votre propre compte.'**
  String get pasSoiMeme;

  /// No description provided for @utilisateurEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur enregistré : {nom}'**
  String utilisateurEnregistre(String nom);

  /// No description provided for @utilisateurSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur supprimé : {nom}'**
  String utilisateurSupprime(String nom);

  /// No description provided for @utilisateurArchive.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur archivé : {nom}'**
  String utilisateurArchive(String nom);

  /// No description provided for @utilisateurReactive.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur réactivé : {nom}'**
  String utilisateurReactive(String nom);

  /// No description provided for @aucunUtilisateur.
  ///
  /// In fr, this message translates to:
  /// **'Aucun utilisateur.'**
  String get aucunUtilisateur;

  /// No description provided for @rolesAide.
  ///
  /// In fr, this message translates to:
  /// **'Les 7 rôles de base sont des modèles modifiables. La fonction affichée est libre ; les droits viennent du rôle.'**
  String get rolesAide;

  /// No description provided for @nouveauRole.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau rôle (nom libre)'**
  String get nouveauRole;

  /// No description provided for @creerRole.
  ///
  /// In fr, this message translates to:
  /// **'+ Créer le rôle'**
  String get creerRole;

  /// No description provided for @nomRole.
  ///
  /// In fr, this message translates to:
  /// **'Nom du rôle'**
  String get nomRole;

  /// No description provided for @rolePersonnalise.
  ///
  /// In fr, this message translates to:
  /// **'personnalisé'**
  String get rolePersonnalise;

  /// No description provided for @roleSysteme.
  ///
  /// In fr, this message translates to:
  /// **'Tous les droits, non modifiables (le responsable doit toujours pouvoir tout gérer).'**
  String get roleSysteme;

  /// No description provided for @etapesVisibles.
  ///
  /// In fr, this message translates to:
  /// **'Voir les étapes'**
  String get etapesVisibles;

  /// No description provided for @etapesConfirmables.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer les étapes'**
  String get etapesConfirmables;

  /// No description provided for @droitsGlobaux.
  ///
  /// In fr, this message translates to:
  /// **'Droits'**
  String get droitsGlobaux;

  /// No description provided for @roleUtilisePar.
  ///
  /// In fr, this message translates to:
  /// **'Utilisé par {n} utilisateur(s)'**
  String roleUtilisePar(int n);

  /// No description provided for @roleEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Rôle enregistré'**
  String get roleEnregistre;

  /// No description provided for @roleSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Rôle supprimé'**
  String get roleSupprime;

  /// No description provided for @roleArchive.
  ///
  /// In fr, this message translates to:
  /// **'Rôle archivé (encore lié à un historique)'**
  String get roleArchive;

  /// No description provided for @roleUtiliseImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Ce rôle est encore attribué à des utilisateurs actifs.'**
  String get roleUtiliseImpossible;

  /// No description provided for @appairerAppareil.
  ///
  /// In fr, this message translates to:
  /// **'Appairer un appareil'**
  String get appairerAppareil;

  /// No description provided for @codeAffiche.
  ///
  /// In fr, this message translates to:
  /// **'Code : {code} · valable {minutes} min'**
  String codeAffiche(String code, int minutes);

  /// No description provided for @codeAppairageExplication.
  ///
  /// In fr, this message translates to:
  /// **'Sur le téléphone ou le poste client, choisissez son mode puis saisissez l’adresse et ce code.'**
  String get codeAppairageExplication;

  /// No description provided for @adresseCeServeur.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de ce Serveur'**
  String get adresseCeServeur;

  /// No description provided for @aucunAppareil.
  ///
  /// In fr, this message translates to:
  /// **'Aucun appareil appairé.'**
  String get aucunAppareil;

  /// No description provided for @typeTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get typeTelephone;

  /// No description provided for @typePosteClient.
  ///
  /// In fr, this message translates to:
  /// **'Poste client'**
  String get typePosteClient;

  /// No description provided for @typePosteAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Poste admin'**
  String get typePosteAdmin;

  /// No description provided for @typeServeur.
  ///
  /// In fr, this message translates to:
  /// **'Serveur'**
  String get typeServeur;

  /// No description provided for @desactiverAppareil.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get desactiverAppareil;

  /// No description provided for @activerAppareil.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get activerAppareil;

  /// No description provided for @appareilDesactiveOk.
  ///
  /// In fr, this message translates to:
  /// **'Appareil désactivé : il ne pourra plus synchroniser.'**
  String get appareilDesactiveOk;

  /// No description provided for @modificationSurServeur.
  ///
  /// In fr, this message translates to:
  /// **'Lecture seule sur ce poste : les modifications se font sur le Serveur. L’envoi depuis les postes clients arrive avec le module de synchronisation complète.'**
  String get modificationSurServeur;

  /// No description provided for @synchroniserMaintenant.
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser maintenant'**
  String get synchroniserMaintenant;

  /// No description provided for @pieceSuivante.
  ///
  /// In fr, this message translates to:
  /// **'PIÈCE SUIVANTE'**
  String get pieceSuivante;

  /// No description provided for @aucunePiece.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce dans votre file pour le moment.'**
  String get aucunePiece;

  /// No description provided for @aucunePieceAide.
  ///
  /// In fr, this message translates to:
  /// **'Le responsable affecte les pièces depuis le PC. Elles apparaîtront ici à la prochaine synchronisation.'**
  String get aucunePieceAide;

  /// No description provided for @scannerFiche.
  ///
  /// In fr, this message translates to:
  /// **'Scanner une fiche (QR)'**
  String get scannerFiche;

  /// No description provided for @connecteAuPc.
  ///
  /// In fr, this message translates to:
  /// **'Connecté au PC'**
  String get connecteAuPc;

  /// No description provided for @actionDesactiver.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get actionDesactiver;

  /// No description provided for @actionFusionner.
  ///
  /// In fr, this message translates to:
  /// **'Fusionner avec…'**
  String get actionFusionner;

  /// No description provided for @actionRenommer.
  ///
  /// In fr, this message translates to:
  /// **'Renommer'**
  String get actionRenommer;

  /// No description provided for @monter.
  ///
  /// In fr, this message translates to:
  /// **'Monter'**
  String get monter;

  /// No description provided for @descendre.
  ///
  /// In fr, this message translates to:
  /// **'Descendre'**
  String get descendre;

  /// No description provided for @libelle.
  ///
  /// In fr, this message translates to:
  /// **'Libellé'**
  String get libelle;

  /// No description provided for @telephone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get telephone;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @adresse.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get adresse;

  /// No description provided for @erreurNombre.
  ///
  /// In fr, this message translates to:
  /// **'Nombre invalide'**
  String get erreurNombre;

  /// No description provided for @erreurValeurNegative.
  ///
  /// In fr, this message translates to:
  /// **'La valeur ne peut pas être négative'**
  String get erreurValeurNegative;

  /// No description provided for @ongletClients.
  ///
  /// In fr, this message translates to:
  /// **'Clients'**
  String get ongletClients;

  /// No description provided for @modificationPartielleSurPoste.
  ///
  /// In fr, this message translates to:
  /// **'Sur ce poste, vous pouvez modifier Machines, Clients, Étapes et Motifs. Utilisateurs, Rôles et Appareils se modifient sur le Serveur.'**
  String get modificationPartielleSurPoste;

  /// No description provided for @nouvelleMachine.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle machine'**
  String get nouvelleMachine;

  /// No description provided for @modifierMachine.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la machine'**
  String get modifierMachine;

  /// No description provided for @aideMachines.
  ///
  /// In fr, this message translates to:
  /// **'Chaque machine a ses ouvriers habilités : seuls eux pourront y être affectés. Une machine déjà utilisée est archivée, jamais effacée.'**
  String get aideMachines;

  /// No description provided for @nomMachine.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la machine'**
  String get nomMachine;

  /// No description provided for @nomMachineAide.
  ///
  /// In fr, this message translates to:
  /// **'Tel que les ouvriers l’appellent (ex. Tour CN 1)'**
  String get nomMachineAide;

  /// No description provided for @typeMachine.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get typeMachine;

  /// No description provided for @typeMachineAide.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez ou tapez votre propre type'**
  String get typeMachineAide;

  /// No description provided for @typesMachineSuggeres.
  ///
  /// In fr, this message translates to:
  /// **'Tour CN|Tour conventionnel|Centre d’usinage|Fraiseuse CN|Fraiseuse conventionnelle|Rectifieuse|Perceuse|Électroérosion'**
  String get typesMachineSuggeres;

  /// No description provided for @commandeNumerique.
  ///
  /// In fr, this message translates to:
  /// **'Commande numérique'**
  String get commandeNumerique;

  /// No description provided for @commandeNumeriqueAide.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Fanuc 0i-TF. Vide = conventionnelle'**
  String get commandeNumeriqueAide;

  /// No description provided for @tauxHoraire.
  ///
  /// In fr, this message translates to:
  /// **'Taux horaire'**
  String get tauxHoraire;

  /// No description provided for @tauxHoraireAide.
  ///
  /// In fr, this message translates to:
  /// **'Sert au calcul du prix. Aucune valeur par défaut.'**
  String get tauxHoraireAide;

  /// No description provided for @tauxNonSaisi.
  ///
  /// In fr, this message translates to:
  /// **'Taux non saisi'**
  String get tauxNonSaisi;

  /// No description provided for @tauxParHeure.
  ///
  /// In fr, this message translates to:
  /// **'{taux} DA/h'**
  String tauxParHeure(String taux);

  /// No description provided for @ouvriersMachine.
  ///
  /// In fr, this message translates to:
  /// **'Ouvriers habilités'**
  String get ouvriersMachine;

  /// No description provided for @ouvriersMachineAide.
  ///
  /// In fr, this message translates to:
  /// **'Les ouvriers qui savent travailler sur cette machine.'**
  String get ouvriersMachineAide;

  /// No description provided for @aucunOuvrierMachine.
  ///
  /// In fr, this message translates to:
  /// **'Aucun ouvrier habilité'**
  String get aucunOuvrierMachine;

  /// No description provided for @declarerPanne.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer en panne'**
  String get declarerPanne;

  /// No description provided for @remettreEnService.
  ///
  /// In fr, this message translates to:
  /// **'Remettre en service'**
  String get remettreEnService;

  /// No description provided for @machineEnregistree.
  ///
  /// In fr, this message translates to:
  /// **'Machine « {nom} » enregistrée'**
  String machineEnregistree(String nom);

  /// No description provided for @machineDeclareeEnPanne.
  ///
  /// In fr, this message translates to:
  /// **'« {nom} » déclarée en panne'**
  String machineDeclareeEnPanne(String nom);

  /// No description provided for @machineRemiseEnService.
  ///
  /// In fr, this message translates to:
  /// **'« {nom} » remise en service'**
  String machineRemiseEnService(String nom);

  /// No description provided for @machineSupprimee.
  ///
  /// In fr, this message translates to:
  /// **'Machine « {nom} » supprimée (jamais utilisée)'**
  String machineSupprimee(String nom);

  /// No description provided for @machineArchivee.
  ///
  /// In fr, this message translates to:
  /// **'Machine « {nom} » archivée (son historique est conservé)'**
  String machineArchivee(String nom);

  /// No description provided for @erreurMachineNomPris.
  ///
  /// In fr, this message translates to:
  /// **'Une machine porte déjà ce nom'**
  String get erreurMachineNomPris;

  /// No description provided for @machinesOuvrier.
  ///
  /// In fr, this message translates to:
  /// **'Machines de cet ouvrier'**
  String get machinesOuvrier;

  /// No description provided for @machinesOuvrierAide.
  ///
  /// In fr, this message translates to:
  /// **'Cochez les machines sur lesquelles il peut travailler.'**
  String get machinesOuvrierAide;

  /// No description provided for @machinesOuvrierAucune.
  ///
  /// In fr, this message translates to:
  /// **'Aucune machine : ajoutez-les dans l’onglet Machines.'**
  String get machinesOuvrierAucune;

  /// No description provided for @nouveauClient.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau client'**
  String get nouveauClient;

  /// No description provided for @modifierClient.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le client'**
  String get modifierClient;

  /// No description provided for @aideClients.
  ///
  /// In fr, this message translates to:
  /// **'Informations fiscales facultatives. Un client avec des commandes est archivé, jamais effacé. Doublon (« SARL X » et « X ») : utilisez Fusionner.'**
  String get aideClients;

  /// No description provided for @aucunClient.
  ///
  /// In fr, this message translates to:
  /// **'Aucun client.'**
  String get aucunClient;

  /// No description provided for @rechercherClient.
  ///
  /// In fr, this message translates to:
  /// **'Société, téléphone, NIF…'**
  String get rechercherClient;

  /// No description provided for @societe.
  ///
  /// In fr, this message translates to:
  /// **'Société'**
  String get societe;

  /// No description provided for @margePropre.
  ///
  /// In fr, this message translates to:
  /// **'Marge propre à ce client'**
  String get margePropre;

  /// No description provided for @margePropreAide.
  ///
  /// In fr, this message translates to:
  /// **'Vide = marge de la méthode de tarification'**
  String get margePropreAide;

  /// No description provided for @margeClient.
  ///
  /// In fr, this message translates to:
  /// **'Marge {pct} %'**
  String margeClient(String pct);

  /// No description provided for @infosFiscales.
  ///
  /// In fr, this message translates to:
  /// **'Informations fiscales'**
  String get infosFiscales;

  /// No description provided for @infosFiscalesAide.
  ///
  /// In fr, this message translates to:
  /// **'Facultatives : remplies seulement si vous faites des factures officielles.'**
  String get infosFiscalesAide;

  /// No description provided for @articleImposition.
  ///
  /// In fr, this message translates to:
  /// **'Article d’imposition'**
  String get articleImposition;

  /// No description provided for @contacts.
  ///
  /// In fr, this message translates to:
  /// **'Contacts'**
  String get contacts;

  /// No description provided for @ajouterContact.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un contact'**
  String get ajouterContact;

  /// No description provided for @aucunContact.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact (facultatif).'**
  String get aucunContact;

  /// No description provided for @nombreCommandes.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Aucune commande} =1{1 commande} other{{n} commandes}}'**
  String nombreCommandes(int n);

  /// No description provided for @clientEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Client « {nom} » enregistré'**
  String clientEnregistre(String nom);

  /// No description provided for @clientSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Client « {nom} » supprimé (aucun document)'**
  String clientSupprime(String nom);

  /// No description provided for @clientArchive.
  ///
  /// In fr, this message translates to:
  /// **'Client « {nom} » archivé (ses documents sont conservés)'**
  String clientArchive(String nom);

  /// No description provided for @erreurClientDoublon.
  ///
  /// In fr, this message translates to:
  /// **'Ce client existe déjà (même nom). Modifiez-le ou utilisez Fusionner.'**
  String get erreurClientDoublon;

  /// No description provided for @erreurFusionIdentique.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un autre client'**
  String get erreurFusionIdentique;

  /// No description provided for @fusionnerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Fusionner « {nom} » avec…'**
  String fusionnerTitre(String nom);

  /// No description provided for @fusionnerAide.
  ///
  /// In fr, this message translates to:
  /// **'Ses commandes, contacts, pièces et paiements passent au client choisi. Il disparaît des listes mais reste dans l’historique.'**
  String get fusionnerAide;

  /// No description provided for @clientsFusionnes.
  ///
  /// In fr, this message translates to:
  /// **'« {source} » fusionné dans « {cible} »'**
  String clientsFusionnes(String source, String cible);

  /// No description provided for @aideEtapes.
  ///
  /// In fr, this message translates to:
  /// **'Renommez, réordonnez ou n’utilisez pas une étape selon votre atelier. Commande, Fabrication et Contrôle sont verrouillées. Étape non obligatoire = peut être sautée pour une pièce.'**
  String get aideEtapes;

  /// No description provided for @etapeVerrouillee.
  ///
  /// In fr, this message translates to:
  /// **'Étape verrouillée : toujours utilisée et obligatoire'**
  String get etapeVerrouillee;

  /// No description provided for @etapeUtilisee.
  ///
  /// In fr, this message translates to:
  /// **'Utilisée'**
  String get etapeUtilisee;

  /// No description provided for @etapeObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Obligatoire'**
  String get etapeObligatoire;

  /// No description provided for @renommerEtape.
  ///
  /// In fr, this message translates to:
  /// **'Renommer l’étape'**
  String get renommerEtape;

  /// No description provided for @renommerEtapeAide.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour revenir au nom traduit d’origine.'**
  String get renommerEtapeAide;

  /// No description provided for @erreurEtapeVerrouillee.
  ///
  /// In fr, this message translates to:
  /// **'Cette étape est verrouillée'**
  String get erreurEtapeVerrouillee;

  /// No description provided for @erreurOrdreEtapes.
  ///
  /// In fr, this message translates to:
  /// **'Ordre impossible : Commande reste en premier, Archive en dernier, Fabrication avant Contrôle.'**
  String get erreurOrdreEtapes;

  /// No description provided for @aideMotifs.
  ///
  /// In fr, this message translates to:
  /// **'Ces listes sont proposées à l’ouvrier (pause), au contrôleur (rejet), au retour arrière et à l’annulation. Un motif désactivé n’est plus proposé mais reste dans l’historique.'**
  String get aideMotifs;

  /// No description provided for @typeMotifPause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get typeMotifPause;

  /// No description provided for @typeMotifRejet.
  ///
  /// In fr, this message translates to:
  /// **'Rejet'**
  String get typeMotifRejet;

  /// No description provided for @typeMotifRetour.
  ///
  /// In fr, this message translates to:
  /// **'Retour arrière'**
  String get typeMotifRetour;

  /// No description provided for @typeMotifAnnulation.
  ///
  /// In fr, this message translates to:
  /// **'Annulation'**
  String get typeMotifAnnulation;

  /// No description provided for @nouveauMotif.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau motif…'**
  String get nouveauMotif;

  /// No description provided for @aucunMotif.
  ///
  /// In fr, this message translates to:
  /// **'Aucun motif dans cette liste.'**
  String get aucunMotif;

  /// No description provided for @motifDesactive.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé : n’est plus proposé'**
  String get motifDesactive;

  /// No description provided for @renommerMotif.
  ///
  /// In fr, this message translates to:
  /// **'Renommer le motif'**
  String get renommerMotif;

  /// No description provided for @renommerMotifAide.
  ///
  /// In fr, this message translates to:
  /// **'Laissez vide pour revenir au libellé traduit d’origine.'**
  String get renommerMotifAide;

  /// No description provided for @erreurMotifDoublon.
  ///
  /// In fr, this message translates to:
  /// **'Ce motif existe déjà'**
  String get erreurMotifDoublon;

  /// No description provided for @badgeMetier.
  ///
  /// In fr, this message translates to:
  /// **'Votre métier dans UsiFlow (selon vos rôles)'**
  String get badgeMetier;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
