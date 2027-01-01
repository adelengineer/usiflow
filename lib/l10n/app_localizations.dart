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

  /// No description provided for @santeOnglet.
  ///
  /// In fr, this message translates to:
  /// **'Santé et assistance'**
  String get santeOnglet;

  /// No description provided for @santeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle de santé'**
  String get santeTitre;

  /// No description provided for @santeAide.
  ///
  /// In fr, this message translates to:
  /// **'Fait à chaque démarrage. UsiFlow prévient ici et en haut de l\'écran avant qu\'un problème n\'arrête le travail.'**
  String get santeAide;

  /// No description provided for @santeRefaire.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier maintenant'**
  String get santeRefaire;

  /// No description provided for @santeEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Vérification en cours…'**
  String get santeEnCours;

  /// No description provided for @santeBase.
  ///
  /// In fr, this message translates to:
  /// **'Base de données'**
  String get santeBase;

  /// No description provided for @santeBaseOk.
  ///
  /// In fr, this message translates to:
  /// **'Intacte'**
  String get santeBaseOk;

  /// No description provided for @santeBaseInconnue.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore vérifiée. Réessayez dans un instant.'**
  String get santeBaseInconnue;

  /// No description provided for @santeBaseKo.
  ///
  /// In fr, this message translates to:
  /// **'La base est endommagée. Arrêtez la saisie, puis restaurez la dernière sauvegarde dans Paramètres → Sauvegarde sur le PC Serveur.'**
  String get santeBaseKo;

  /// No description provided for @santeBaseKoClient.
  ///
  /// In fr, this message translates to:
  /// **'Les données de cet appareil sont endommagées. Arrêtez la saisie sur cet appareil et prévenez le responsable. Le PC Serveur n\'est pas concerné.'**
  String get santeBaseKoClient;

  /// No description provided for @santeBaseKoCourt.
  ///
  /// In fr, this message translates to:
  /// **'Base endommagée'**
  String get santeBaseKoCourt;

  /// No description provided for @santeEspace.
  ///
  /// In fr, this message translates to:
  /// **'Place libre sur le disque'**
  String get santeEspace;

  /// No description provided for @santeEspaceLibre.
  ///
  /// In fr, this message translates to:
  /// **'{taille} libres'**
  String santeEspaceLibre(String taille);

  /// No description provided for @santeEspaceInconnu.
  ///
  /// In fr, this message translates to:
  /// **'Taille inconnue sur cet appareil'**
  String get santeEspaceInconnu;

  /// No description provided for @santeEspaceFaible.
  ///
  /// In fr, this message translates to:
  /// **'Il ne reste que {taille} sur le disque. Supprimez des fichiers inutiles : sans place, UsiFlow ne peut plus enregistrer ni sauvegarder.'**
  String santeEspaceFaible(String taille);

  /// No description provided for @santeEspaceCourt.
  ///
  /// In fr, this message translates to:
  /// **'Disque presque plein'**
  String get santeEspaceCourt;

  /// No description provided for @santeSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Dernière sauvegarde'**
  String get santeSauvegarde;

  /// No description provided for @santeSauvegardeAucune.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pour l\'instant. La première se fait toute seule, une minute après le démarrage.'**
  String get santeSauvegardeAucune;

  /// No description provided for @rapportTitre.
  ///
  /// In fr, this message translates to:
  /// **'Rapport d\'erreur'**
  String get rapportTitre;

  /// No description provided for @rapportBouton.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un rapport d\'erreur'**
  String get rapportBouton;

  /// No description provided for @rapportCarteAide.
  ///
  /// In fr, this message translates to:
  /// **'Un problème dans UsiFlow ? Ce bouton réunit les détails techniques dans un seul fichier à envoyer à votre support.'**
  String get rapportCarteAide;

  /// No description provided for @rapportDescription.
  ///
  /// In fr, this message translates to:
  /// **'Que s\'est-il passé ?'**
  String get rapportDescription;

  /// No description provided for @rapportConfidentialite.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier ne contient ni nom de client, ni prix, ni plan, ni clé de licence, ni mot de passe. Il contient le texte que vous écrivez ci-dessus. Rien ne part sans vous.'**
  String get rapportConfidentialite;

  /// No description provided for @rapportVoir.
  ///
  /// In fr, this message translates to:
  /// **'Voir le contenu'**
  String get rapportVoir;

  /// No description provided for @rapportCreer.
  ///
  /// In fr, this message translates to:
  /// **'Créer le fichier'**
  String get rapportCreer;

  /// No description provided for @rapportPartager.
  ///
  /// In fr, this message translates to:
  /// **'Partager le fichier'**
  String get rapportPartager;

  /// No description provided for @rapportPret.
  ///
  /// In fr, this message translates to:
  /// **'Fichier prêt : {nom}. Joignez-le à votre message au support (WhatsApp ou email).'**
  String rapportPret(String nom);

  /// No description provided for @rapportOuvrirDossier.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le dossier'**
  String get rapportOuvrirDossier;

  /// No description provided for @rapportEchec.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier n\'a pas pu être créé : {detail}'**
  String rapportEchec(String detail);

  /// No description provided for @secoursTitre.
  ///
  /// In fr, this message translates to:
  /// **'UsiFlow ne peut pas ouvrir ses données'**
  String get secoursTitre;

  /// No description provided for @secoursEndommagee.
  ///
  /// In fr, this message translates to:
  /// **'La base est endommagée (coupure de courant, disque qui s\'abîme…). Vos sauvegardes sont à part : choisissez la plus récente.'**
  String get secoursEndommagee;

  /// No description provided for @secoursEndommageeClient.
  ///
  /// In fr, this message translates to:
  /// **'Les données de cet appareil sont endommagées. Le travail déjà envoyé au PC Serveur n\'est pas perdu. Créez un rapport et contactez votre support.'**
  String get secoursEndommageeClient;

  /// No description provided for @secoursAutre.
  ///
  /// In fr, this message translates to:
  /// **'Fermez UsiFlow puis rouvrez-le. Si le message revient, créez un rapport et contactez votre support. N\'effacez rien.'**
  String get secoursAutre;

  /// No description provided for @secoursAucuneCopie.
  ///
  /// In fr, this message translates to:
  /// **'Aucune sauvegarde trouvée dans : {dossier}'**
  String secoursAucuneCopie(String dossier);

  /// No description provided for @secoursAutreDossier.
  ///
  /// In fr, this message translates to:
  /// **'Chercher dans un autre dossier'**
  String get secoursAutreDossier;

  /// No description provided for @secoursPerte.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui a été saisi après cette copie sera à refaire, sauf ce que les téléphones et les postes peuvent rendre. La base actuelle est gardée à côté.'**
  String get secoursPerte;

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
  /// **'Les deux mots de passe sont différents.'**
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
  /// **'Il faut un mot de passe (PC) ou un PIN (téléphone). Seul un ouvrier sans téléphone peut s\'en passer.'**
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
  /// **'N°, pièce, BL, société…'**
  String get rechercher;

  /// No description provided for @rechercheAucun.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat.'**
  String get rechercheAucun;

  /// No description provided for @rechercheAide.
  ///
  /// In fr, this message translates to:
  /// **'Entrée ou clic : aller à la pièce · ⓘ : ouvrir sa fiche'**
  String get rechercheAide;

  /// No description provided for @nouvelleCommande.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle commande'**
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
  /// **'Ce qui demande une action maintenant'**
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
  /// **'Démarrer, arrêter ou recopier le temps d\'un ouvrier sans téléphone'**
  String get sousTitreSaisie;

  /// No description provided for @navAchats.
  ///
  /// In fr, this message translates to:
  /// **'Achats'**
  String get navAchats;

  /// No description provided for @sousTitreAchats.
  ///
  /// In fr, this message translates to:
  /// **'Matières à acheter, pièce par pièce'**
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
  /// **'Nouveau rôle'**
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
  /// **'Le responsable affecte les pièces. Elles apparaîtront ici à la prochaine synchronisation.'**
  String get aucunePieceAide;

  /// No description provided for @scannerFiche.
  ///
  /// In fr, this message translates to:
  /// **'Scanner une fiche'**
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

  /// No description provided for @navPreparation.
  ///
  /// In fr, this message translates to:
  /// **'Préparation'**
  String get navPreparation;

  /// No description provided for @sousTitrePreparation.
  ///
  /// In fr, this message translates to:
  /// **'Gamme, brut et matière de chaque pièce'**
  String get sousTitrePreparation;

  /// No description provided for @erreurEtapeIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Étape introuvable'**
  String get erreurEtapeIntrouvable;

  /// No description provided for @erreurDejaDerniere.
  ///
  /// In fr, this message translates to:
  /// **'La pièce est déjà à la dernière étape'**
  String get erreurDejaDerniere;

  /// No description provided for @erreurDejaPremiere.
  ///
  /// In fr, this message translates to:
  /// **'La pièce est déjà à la première étape'**
  String get erreurDejaPremiere;

  /// No description provided for @erreurMotifObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Le motif est obligatoire'**
  String get erreurMotifObligatoire;

  /// No description provided for @erreurQuantite.
  ///
  /// In fr, this message translates to:
  /// **'Quantité invalide'**
  String get erreurQuantite;

  /// No description provided for @erreurAchatObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez d’abord la quantité de matière achetée'**
  String get erreurAchatObligatoire;

  /// No description provided for @erreurFabricationNonTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les opérations ne sont pas terminées (sur PC : « Passer sans temps »)'**
  String get erreurFabricationNonTerminee;

  /// No description provided for @erreurPrixObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Fixez d’abord le prix'**
  String get erreurPrixObligatoire;

  /// No description provided for @erreurMachineEnPanne.
  ///
  /// In fr, this message translates to:
  /// **'Cette machine est en panne'**
  String get erreurMachineEnPanne;

  /// No description provided for @erreurOuvrierNonHabilite.
  ///
  /// In fr, this message translates to:
  /// **'Cet ouvrier n’est pas habilité sur cette machine'**
  String get erreurOuvrierNonHabilite;

  /// No description provided for @erreurAffectationTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Ce travail est déjà terminé ou retiré'**
  String get erreurAffectationTerminee;

  /// No description provided for @erreurPasEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Ce travail n’est pas en cours'**
  String get erreurPasEnCours;

  /// No description provided for @erreurDejaEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Ce travail est déjà en cours'**
  String get erreurDejaEnCours;

  /// No description provided for @erreurLivraisonServeurSeul.
  ///
  /// In fr, this message translates to:
  /// **'Le bon de livraison se crée sur le Serveur (numérotation unique)'**
  String get erreurLivraisonServeurSeul;

  /// No description provided for @erreurRienALivrer.
  ///
  /// In fr, this message translates to:
  /// **'Aucune quantité à livrer'**
  String get erreurRienALivrer;

  /// No description provided for @erreurHeures.
  ///
  /// In fr, this message translates to:
  /// **'L’heure de fin doit être après l’heure de début'**
  String get erreurHeures;

  /// No description provided for @erreurCommandeSansClient.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le client'**
  String get erreurCommandeSansClient;

  /// No description provided for @erreurCommandeSansLigne.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins une pièce'**
  String get erreurCommandeSansLigne;

  /// No description provided for @erreurDelai.
  ///
  /// In fr, this message translates to:
  /// **'Le délai ne peut pas être avant la date de commande'**
  String get erreurDelai;

  /// No description provided for @erreurDelaiManquant.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le délai de livraison'**
  String get erreurDelaiManquant;

  /// No description provided for @erreurMatiereNomPris.
  ///
  /// In fr, this message translates to:
  /// **'Une matière porte déjà ce nom'**
  String get erreurMatiereNomPris;

  /// No description provided for @erreurNumeroDescendant.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro doit être plus grand que le dernier utilisé (on ne réutilise jamais un numéro)'**
  String get erreurNumeroDescendant;

  /// No description provided for @motifObligatoireAide.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un motif ou écrivez-le : il reste dans l’historique.'**
  String get motifObligatoireAide;

  /// No description provided for @precision.
  ///
  /// In fr, this message translates to:
  /// **'Précision'**
  String get precision;

  /// No description provided for @retourArriere.
  ///
  /// In fr, this message translates to:
  /// **'Retour arrière'**
  String get retourArriere;

  /// No description provided for @retourFait.
  ///
  /// In fr, this message translates to:
  /// **'Pièce renvoyée à l’étape précédente'**
  String get retourFait;

  /// No description provided for @matiereClientCourt.
  ///
  /// In fr, this message translates to:
  /// **'Matière client'**
  String get matiereClientCourt;

  /// No description provided for @tempsNonSaisi.
  ///
  /// In fr, this message translates to:
  /// **'Temps non saisi'**
  String get tempsNonSaisi;

  /// No description provided for @quantite.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get quantite;

  /// No description provided for @quantiteFaite.
  ///
  /// In fr, this message translates to:
  /// **'Quantité faite'**
  String get quantiteFaite;

  /// No description provided for @quantiteAcceptee.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get quantiteAcceptee;

  /// No description provided for @quantiteLivree.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get quantiteLivree;

  /// No description provided for @delai.
  ///
  /// In fr, this message translates to:
  /// **'Délai'**
  String get delai;

  /// No description provided for @reference.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get reference;

  /// No description provided for @brut.
  ///
  /// In fr, this message translates to:
  /// **'Brut'**
  String get brut;

  /// No description provided for @brutAide.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Rond Ø40 × 120, 42CrMo4'**
  String get brutAide;

  /// No description provided for @tempsReel.
  ///
  /// In fr, this message translates to:
  /// **'Temps réel'**
  String get tempsReel;

  /// No description provided for @minutes.
  ///
  /// In fr, this message translates to:
  /// **'{m} min'**
  String minutes(String m);

  /// No description provided for @historique.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get historique;

  /// No description provided for @systeme.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get systeme;

  /// No description provided for @numero.
  ///
  /// In fr, this message translates to:
  /// **'N°'**
  String get numero;

  /// No description provided for @colonneEtape.
  ///
  /// In fr, this message translates to:
  /// **'Étape'**
  String get colonneEtape;

  /// No description provided for @designation.
  ///
  /// In fr, this message translates to:
  /// **'Désignation'**
  String get designation;

  /// No description provided for @prioriteLibelle.
  ///
  /// In fr, this message translates to:
  /// **'Priorité'**
  String get prioriteLibelle;

  /// No description provided for @rechercherPiece.
  ///
  /// In fr, this message translates to:
  /// **'N°, pièce, client…'**
  String get rechercherPiece;

  /// No description provided for @pieceAvancee.
  ///
  /// In fr, this message translates to:
  /// **'{numero} → étape suivante'**
  String pieceAvancee(String numero);

  /// No description provided for @etapeSuivante.
  ///
  /// In fr, this message translates to:
  /// **'Étape suivante'**
  String get etapeSuivante;

  /// No description provided for @aucunePieceEtape.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce à cette étape.'**
  String get aucunePieceEtape;

  /// No description provided for @aucunePieceActive.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce en cours. Créez une commande pour commencer.'**
  String get aucunePieceActive;

  /// No description provided for @valider.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get valider;

  /// No description provided for @enregistre.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré'**
  String get enregistre;

  /// No description provided for @aucune.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get aucune;

  /// No description provided for @indifferent.
  ///
  /// In fr, this message translates to:
  /// **'Indifférent'**
  String get indifferent;

  /// No description provided for @actionPreparation.
  ///
  /// In fr, this message translates to:
  /// **'Gamme préparée'**
  String get actionPreparation;

  /// No description provided for @actionAffectation.
  ///
  /// In fr, this message translates to:
  /// **'Affectée à une machine'**
  String get actionAffectation;

  /// No description provided for @actionAffectationRetouche.
  ///
  /// In fr, this message translates to:
  /// **'Affectée pour retouche'**
  String get actionAffectationRetouche;

  /// No description provided for @actionFinPointage.
  ///
  /// In fr, this message translates to:
  /// **'Travail terminé (pointage)'**
  String get actionFinPointage;

  /// No description provided for @actionControleConforme.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle conforme'**
  String get actionControleConforme;

  /// No description provided for @actionControleRejet.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle : rejet'**
  String get actionControleRejet;

  /// No description provided for @actionLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Livrée (BL)'**
  String get actionLivraison;

  /// No description provided for @rechercherCommande.
  ///
  /// In fr, this message translates to:
  /// **'N°, client, BC, pièce…'**
  String get rechercherCommande;

  /// No description provided for @aucuneCommande.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande. Cliquez sur « Nouvelle commande ».'**
  String get aucuneCommande;

  /// No description provided for @numeroProvisoire.
  ///
  /// In fr, this message translates to:
  /// **'N° provisoire'**
  String get numeroProvisoire;

  /// No description provided for @nombrePieces.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{aucune pièce} =1{1 pièce} other{{n} pièces}}'**
  String nombrePieces(int n);

  /// No description provided for @commandeTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get commandeTerminee;

  /// No description provided for @commandeValidee.
  ///
  /// In fr, this message translates to:
  /// **'Commande {numero} validée'**
  String commandeValidee(String numero);

  /// No description provided for @validerCommande.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Valider 1 pièce} other{Valider {n} pièces}}'**
  String validerCommande(int n);

  /// No description provided for @commandeCreee.
  ///
  /// In fr, this message translates to:
  /// **'Commande créée'**
  String get commandeCreee;

  /// No description provided for @contact.
  ///
  /// In fr, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @matiereClient.
  ///
  /// In fr, this message translates to:
  /// **'Matière fournie par le client'**
  String get matiereClient;

  /// No description provided for @matiereClientAide.
  ///
  /// In fr, this message translates to:
  /// **'L’étape Achats sera sautée'**
  String get matiereClientAide;

  /// No description provided for @etapeSociete.
  ///
  /// In fr, this message translates to:
  /// **'1. Société'**
  String get etapeSociete;

  /// No description provided for @etapePieces.
  ///
  /// In fr, this message translates to:
  /// **'2. Pièces'**
  String get etapePieces;

  /// No description provided for @ajouterPiece.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une pièce'**
  String get ajouterPiece;

  /// No description provided for @creerCommande.
  ///
  /// In fr, this message translates to:
  /// **'Créer la commande'**
  String get creerCommande;

  /// No description provided for @suggestionsClient.
  ///
  /// In fr, this message translates to:
  /// **'Les pièces déjà faites pour ce client sont proposées'**
  String get suggestionsClient;

  /// No description provided for @aidePreparation.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez les opérations dans l’ordre (ex. Tournage, Fraisage) et le brut. Le répartiteur choisira la machine de chaque opération.'**
  String get aidePreparation;

  /// No description provided for @gamme.
  ///
  /// In fr, this message translates to:
  /// **'Gamme'**
  String get gamme;

  /// No description provided for @gammeEnregistree.
  ///
  /// In fr, this message translates to:
  /// **'Gamme enregistrée'**
  String get gammeEnregistree;

  /// No description provided for @matiere.
  ///
  /// In fr, this message translates to:
  /// **'Matière'**
  String get matiere;

  /// No description provided for @operations.
  ///
  /// In fr, this message translates to:
  /// **'Opérations'**
  String get operations;

  /// No description provided for @operationsAide.
  ///
  /// In fr, this message translates to:
  /// **'Une ligne par opération. Vide = une seule opération « Usinage ».'**
  String get operationsAide;

  /// No description provided for @operationExemple.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Tournage ébauche'**
  String get operationExemple;

  /// No description provided for @ajouterOperation.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une opération'**
  String get ajouterOperation;

  /// No description provided for @operationTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get operationTerminee;

  /// No description provided for @operationEnCours.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get operationEnCours;

  /// No description provided for @operationParDefaut.
  ///
  /// In fr, this message translates to:
  /// **'Usinage'**
  String get operationParDefaut;

  /// No description provided for @aideAchats.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez la quantité réellement achetée : elle sert au coût réel.'**
  String get aideAchats;

  /// No description provided for @aucunAchat.
  ///
  /// In fr, this message translates to:
  /// **'Aucune matière à acheter.'**
  String get aucunAchat;

  /// No description provided for @matiereAchetee.
  ///
  /// In fr, this message translates to:
  /// **'Matière achetée'**
  String get matiereAchetee;

  /// No description provided for @quantiteAchetee.
  ///
  /// In fr, this message translates to:
  /// **'Quantité achetée'**
  String get quantiteAchetee;

  /// No description provided for @uniteKg.
  ///
  /// In fr, this message translates to:
  /// **'kg'**
  String get uniteKg;

  /// No description provided for @uniteM.
  ///
  /// In fr, this message translates to:
  /// **'m'**
  String get uniteM;

  /// No description provided for @unitePiece.
  ///
  /// In fr, this message translates to:
  /// **'pièce'**
  String get unitePiece;

  /// No description provided for @fournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get fournisseur;

  /// No description provided for @prixAchatTotal.
  ///
  /// In fr, this message translates to:
  /// **'Prix total payé'**
  String get prixAchatTotal;

  /// No description provided for @prixAchatAide.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif'**
  String get prixAchatAide;

  /// No description provided for @aideControle.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle à 100 % ou par échantillon. Une quantité rejetée renvoie la pièce en Fabrication pour retouche (motif obligatoire).'**
  String get aideControle;

  /// No description provided for @aucunControle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce à contrôler.'**
  String get aucunControle;

  /// No description provided for @controler.
  ///
  /// In fr, this message translates to:
  /// **'Contrôler'**
  String get controler;

  /// No description provided for @controle100.
  ///
  /// In fr, this message translates to:
  /// **'100 %'**
  String get controle100;

  /// No description provided for @controleEchantillon.
  ///
  /// In fr, this message translates to:
  /// **'Échantillon'**
  String get controleEchantillon;

  /// No description provided for @quantiteControlee.
  ///
  /// In fr, this message translates to:
  /// **'Quantité contrôlée'**
  String get quantiteControlee;

  /// No description provided for @quantiteRejetee.
  ///
  /// In fr, this message translates to:
  /// **'Quantité rejetée'**
  String get quantiteRejetee;

  /// No description provided for @motifRejet.
  ///
  /// In fr, this message translates to:
  /// **'Motif du rejet'**
  String get motifRejet;

  /// No description provided for @rejetRetourFabrication.
  ///
  /// In fr, this message translates to:
  /// **'La pièce retournera en Fabrication et apparaîtra dans Notifications pour être réaffectée.'**
  String get rejetRetourFabrication;

  /// No description provided for @rejeter.
  ///
  /// In fr, this message translates to:
  /// **'Rejeter'**
  String get rejeter;

  /// No description provided for @controleConforme.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle enregistré : conforme'**
  String get controleConforme;

  /// No description provided for @controleRejete.
  ///
  /// In fr, this message translates to:
  /// **'Rejet enregistré : la pièce retourne en Fabrication'**
  String get controleRejete;

  /// No description provided for @faiteAcceptee.
  ///
  /// In fr, this message translates to:
  /// **'Faites : {faite} · Acceptées : {acceptee}'**
  String faiteAcceptee(int faite, int acceptee);

  /// No description provided for @aideTarification.
  ///
  /// In fr, this message translates to:
  /// **'Le prix unitaire est décidé par vous. Le temps réel pointé est affiché pour vous aider.'**
  String get aideTarification;

  /// No description provided for @fixerPrix.
  ///
  /// In fr, this message translates to:
  /// **'Fixer le prix'**
  String get fixerPrix;

  /// No description provided for @prixUnitaire.
  ///
  /// In fr, this message translates to:
  /// **'Prix unitaire HT (DA)'**
  String get prixUnitaire;

  /// No description provided for @prixUnitaireDa.
  ///
  /// In fr, this message translates to:
  /// **'Prix par pièce (DA)'**
  String get prixUnitaireDa;

  /// No description provided for @prixUnitaireAide.
  ///
  /// In fr, this message translates to:
  /// **'Hors taxes'**
  String get prixUnitaireAide;

  /// No description provided for @prixNonSaisi.
  ///
  /// In fr, this message translates to:
  /// **'Prix non saisi'**
  String get prixNonSaisi;

  /// No description provided for @aucuneArchive.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce archivée.'**
  String get aucuneArchive;

  /// No description provided for @aAffecterTitre.
  ///
  /// In fr, this message translates to:
  /// **'À affecter ({n})'**
  String aAffecterTitre(int n);

  /// No description provided for @piecesRejetees.
  ///
  /// In fr, this message translates to:
  /// **'Pièces rejetées à réaffecter ({n})'**
  String piecesRejetees(int n);

  /// No description provided for @rienAAffecter.
  ///
  /// In fr, this message translates to:
  /// **'Tout est affecté.'**
  String get rienAAffecter;

  /// No description provided for @aucuneRejetee.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce rejetée.'**
  String get aucuneRejetee;

  /// No description provided for @rejetee.
  ///
  /// In fr, this message translates to:
  /// **'Rejetée'**
  String get rejetee;

  /// No description provided for @affecter.
  ///
  /// In fr, this message translates to:
  /// **'Affecter'**
  String get affecter;

  /// No description provided for @affectationFaite.
  ///
  /// In fr, this message translates to:
  /// **'Pièce mise dans la file de la machine'**
  String get affectationFaite;

  /// No description provided for @machine.
  ///
  /// In fr, this message translates to:
  /// **'Machine'**
  String get machine;

  /// No description provided for @ouvrier.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrier'**
  String get ouvrier;

  /// No description provided for @enPremier.
  ///
  /// In fr, this message translates to:
  /// **'En premier'**
  String get enPremier;

  /// No description provided for @enPremierAide.
  ///
  /// In fr, this message translates to:
  /// **'Passe devant la file (urgence)'**
  String get enPremierAide;

  /// No description provided for @fileVide.
  ///
  /// In fr, this message translates to:
  /// **'File vide'**
  String get fileVide;

  /// No description provided for @enCours.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get enCours;

  /// No description provided for @enPause.
  ///
  /// In fr, this message translates to:
  /// **'En pause'**
  String get enPause;

  /// No description provided for @enFile.
  ///
  /// In fr, this message translates to:
  /// **'En file'**
  String get enFile;

  /// No description provided for @retouche.
  ///
  /// In fr, this message translates to:
  /// **'Retouche'**
  String get retouche;

  /// No description provided for @retirerDeLaFile.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la file'**
  String get retirerDeLaFile;

  /// No description provided for @aideSaisie.
  ///
  /// In fr, this message translates to:
  /// **'Pour un ouvrier sans téléphone (ou téléphone éteint) : démarrez, mettez en pause ou terminez son travail ici, ou recopiez sa fiche papier avec « Début et fin ». Le temps est compté pour l\'ouvrier.'**
  String get aideSaisie;

  /// No description provided for @fichesASaisir.
  ///
  /// In fr, this message translates to:
  /// **'Travaux sur les machines ({n})'**
  String fichesASaisir(int n);

  /// No description provided for @aucuneFiche.
  ///
  /// In fr, this message translates to:
  /// **'Aucun travail en file.'**
  String get aucuneFiche;

  /// No description provided for @saisirFiche.
  ///
  /// In fr, this message translates to:
  /// **'Saisir la fiche'**
  String get saisirFiche;

  /// No description provided for @pointeSurTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Pointé sur téléphone'**
  String get pointeSurTelephone;

  /// No description provided for @ficheSaisie.
  ///
  /// In fr, this message translates to:
  /// **'Fiche saisie'**
  String get ficheSaisie;

  /// No description provided for @debut.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get debut;

  /// No description provided for @fin.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get fin;

  /// No description provided for @passerSansTemps.
  ///
  /// In fr, this message translates to:
  /// **'Passer sans temps'**
  String get passerSansTemps;

  /// No description provided for @passerSansTempsAide.
  ///
  /// In fr, this message translates to:
  /// **'Pour une pièce terminée dont le temps n’a pas été pointé : elle passe au Contrôle, marquée « temps non saisi ».'**
  String get passerSansTempsAide;

  /// No description provided for @sansTempsAvertissement.
  ///
  /// In fr, this message translates to:
  /// **'Le temps réel de cette pièce sera inconnu : les rapports de temps et le coût réel seront faux pour elle. Cette action est enregistrée dans l’historique.'**
  String get sansTempsAvertissement;

  /// No description provided for @jaiCompris.
  ///
  /// In fr, this message translates to:
  /// **'J’ai compris'**
  String get jaiCompris;

  /// No description provided for @ongletALivrer.
  ///
  /// In fr, this message translates to:
  /// **'À livrer'**
  String get ongletALivrer;

  /// No description provided for @ongletBons.
  ///
  /// In fr, this message translates to:
  /// **'Bons de livraison'**
  String get ongletBons;

  /// No description provided for @ongletAEncaisser.
  ///
  /// In fr, this message translates to:
  /// **'À encaisser'**
  String get ongletAEncaisser;

  /// No description provided for @rienALivrer.
  ///
  /// In fr, this message translates to:
  /// **'Rien à livrer pour le moment.'**
  String get rienALivrer;

  /// No description provided for @blSurServeur.
  ///
  /// In fr, this message translates to:
  /// **'Les bons de livraison se créent sur le Serveur (numérotation unique). Ici, vous pouvez les consulter.'**
  String get blSurServeur;

  /// No description provided for @disponibleSur.
  ///
  /// In fr, this message translates to:
  /// **'{dispo} prêtes / {total}'**
  String disponibleSur(int dispo, int total);

  /// No description provided for @aLivrer.
  ///
  /// In fr, this message translates to:
  /// **'À livrer'**
  String get aLivrer;

  /// No description provided for @recuPar.
  ///
  /// In fr, this message translates to:
  /// **'Reçu par'**
  String get recuPar;

  /// No description provided for @creerBl.
  ///
  /// In fr, this message translates to:
  /// **'Créer le BL'**
  String get creerBl;

  /// No description provided for @blCree.
  ///
  /// In fr, this message translates to:
  /// **'Bon de livraison {numero} créé'**
  String blCree(String numero);

  /// No description provided for @aucunBl.
  ///
  /// In fr, this message translates to:
  /// **'Aucun bon de livraison.'**
  String get aucunBl;

  /// No description provided for @rienAEncaisser.
  ///
  /// In fr, this message translates to:
  /// **'Rien à encaisser.'**
  String get rienAEncaisser;

  /// No description provided for @marquerPayee.
  ///
  /// In fr, this message translates to:
  /// **'Payée'**
  String get marquerPayee;

  /// No description provided for @marqueePayee.
  ///
  /// In fr, this message translates to:
  /// **'{numero} payée → archivée'**
  String marqueePayee(String numero);

  /// No description provided for @ensuite.
  ///
  /// In fr, this message translates to:
  /// **'ENSUITE ({n})'**
  String ensuite(int n);

  /// No description provided for @pasCommence.
  ///
  /// In fr, this message translates to:
  /// **'Pas commencé'**
  String get pasCommence;

  /// No description provided for @debutBouton.
  ///
  /// In fr, this message translates to:
  /// **'DÉBUT'**
  String get debutBouton;

  /// No description provided for @repriseBouton.
  ///
  /// In fr, this message translates to:
  /// **'REPRISE'**
  String get repriseBouton;

  /// No description provided for @pauseBouton.
  ///
  /// In fr, this message translates to:
  /// **'PAUSE'**
  String get pauseBouton;

  /// No description provided for @finBouton.
  ///
  /// In fr, this message translates to:
  /// **'FIN'**
  String get finBouton;

  /// No description provided for @pourquoiPause.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi la pause ?'**
  String get pourquoiPause;

  /// No description provided for @combienFaites.
  ///
  /// In fr, this message translates to:
  /// **'Combien de pièces bonnes ?'**
  String get combienFaites;

  /// No description provided for @travailTermine.
  ///
  /// In fr, this message translates to:
  /// **'Travail terminé'**
  String get travailTermine;

  /// No description provided for @vueKanban.
  ///
  /// In fr, this message translates to:
  /// **'Kanban'**
  String get vueKanban;

  /// No description provided for @vueTableau.
  ///
  /// In fr, this message translates to:
  /// **'Tableau'**
  String get vueTableau;

  /// No description provided for @ongletMatieres.
  ///
  /// In fr, this message translates to:
  /// **'Matières'**
  String get ongletMatieres;

  /// No description provided for @aideEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Ces informations apparaîtront sur les bons de livraison et factures. Tout est facultatif.'**
  String get aideEntreprise;

  /// No description provided for @aideNumerotation.
  ///
  /// In fr, this message translates to:
  /// **'Les numéros sont donnés par le Serveur seulement. Si vous aviez déjà une numérotation (carnet, ancien logiciel), indiquez le dernier numéro utilisé cette année : on continue après. On ne peut jamais redescendre.'**
  String get aideNumerotation;

  /// No description provided for @serieCommandes.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get serieCommandes;

  /// No description provided for @serieBl.
  ///
  /// In fr, this message translates to:
  /// **'Bons de livraison'**
  String get serieBl;

  /// No description provided for @serieFactures.
  ///
  /// In fr, this message translates to:
  /// **'Factures'**
  String get serieFactures;

  /// No description provided for @prochainNumero.
  ///
  /// In fr, this message translates to:
  /// **'Prochain : {numero}'**
  String prochainNumero(String numero);

  /// No description provided for @prefixe.
  ///
  /// In fr, this message translates to:
  /// **'Préfixe'**
  String get prefixe;

  /// No description provided for @reprendreNumerotation.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre une numérotation'**
  String get reprendreNumerotation;

  /// No description provided for @dernierNumeroUtilise.
  ///
  /// In fr, this message translates to:
  /// **'Dernier numéro utilisé cette année'**
  String get dernierNumeroUtilise;

  /// No description provided for @dernierNumeroAide.
  ///
  /// In fr, this message translates to:
  /// **'Ex. 154 → la prochaine sera 155'**
  String get dernierNumeroAide;

  /// No description provided for @aideMatieres.
  ///
  /// In fr, this message translates to:
  /// **'Vos nuances et leur dernier prix connu (DA par kg ou par mètre). Aucun prix par défaut. Une matière désactivée reste dans l’historique.'**
  String get aideMatieres;

  /// No description provided for @nouvelleMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle matière'**
  String get nouvelleMatiere;

  /// No description provided for @modifierMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la matière'**
  String get modifierMatiere;

  /// No description provided for @aucuneMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Aucune matière.'**
  String get aucuneMatiere;

  /// No description provided for @nomMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Nuance'**
  String get nomMatiere;

  /// No description provided for @nomMatiereAide.
  ///
  /// In fr, this message translates to:
  /// **'Ex. 42CrMo4, C45, Inox 304L, AlMg3'**
  String get nomMatiereAide;

  /// No description provided for @forme.
  ///
  /// In fr, this message translates to:
  /// **'Forme'**
  String get forme;

  /// No description provided for @formeAide.
  ///
  /// In fr, this message translates to:
  /// **'Ex. rond, plat, tube, hexagone'**
  String get formeAide;

  /// No description provided for @ficheSuiveuse.
  ///
  /// In fr, this message translates to:
  /// **'Fiche suiveuse'**
  String get ficheSuiveuse;

  /// No description provided for @bonLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Bon de livraison'**
  String get bonLivraison;

  /// No description provided for @date.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @motifCode.
  ///
  /// In fr, this message translates to:
  /// **'Motif (code)'**
  String get motifCode;

  /// No description provided for @quantiteOk.
  ///
  /// In fr, this message translates to:
  /// **'Qté OK'**
  String get quantiteOk;

  /// No description provided for @signature.
  ///
  /// In fr, this message translates to:
  /// **'Signature'**
  String get signature;

  /// No description provided for @ficheAideImpression.
  ///
  /// In fr, this message translates to:
  /// **'À remplir à chaque arrêt et à la fin. À rendre au bureau pour saisie avant le contrôle.'**
  String get ficheAideImpression;

  /// No description provided for @client.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @montant.
  ///
  /// In fr, this message translates to:
  /// **'Montant (DA)'**
  String get montant;

  /// No description provided for @totalHt.
  ///
  /// In fr, this message translates to:
  /// **'Total HT'**
  String get totalHt;

  /// No description provided for @signatureAtelier.
  ///
  /// In fr, this message translates to:
  /// **'Signature et cachet de l’atelier'**
  String get signatureAtelier;

  /// No description provided for @signatureClient.
  ///
  /// In fr, this message translates to:
  /// **'Reçu par (nom, signature)'**
  String get signatureClient;

  /// No description provided for @fichesImprimees.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 fiche imprimée : à saisir au retour} other{{n} fiches imprimées : à saisir au retour}}'**
  String fichesImprimees(int n);

  /// No description provided for @erreurImpression.
  ///
  /// In fr, this message translates to:
  /// **'Impression impossible : {detail}'**
  String erreurImpression(String detail);

  /// No description provided for @imprimer.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer'**
  String get imprimer;

  /// No description provided for @imprimerFiche.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer la fiche'**
  String get imprimerFiche;

  /// No description provided for @imprimerFiles.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer les fiches de cette machine'**
  String get imprimerFiles;

  /// No description provided for @imprimerToutes.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer toutes les fiches'**
  String get imprimerToutes;

  /// No description provided for @ficheImprimee.
  ///
  /// In fr, this message translates to:
  /// **'Fiche imprimée, à saisir'**
  String get ficheImprimee;

  /// No description provided for @aideMethodeTarif.
  ///
  /// In fr, this message translates to:
  /// **'Le prix final est toujours décidé par une personne. Si vous activez le calcul, UsiFlow propose un prix à partir de VOS taux et de VOS achats. Chaque modification crée une nouvelle version : les prix déjà faits gardent la leur.'**
  String get aideMethodeTarif;

  /// No description provided for @proposerPrix.
  ///
  /// In fr, this message translates to:
  /// **'Proposer un prix calculé'**
  String get proposerPrix;

  /// No description provided for @proposerPrixAide.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé = prix entièrement saisi à la main'**
  String get proposerPrixAide;

  /// No description provided for @elementTemps.
  ///
  /// In fr, this message translates to:
  /// **'Temps machine'**
  String get elementTemps;

  /// No description provided for @elementTempsAide.
  ///
  /// In fr, this message translates to:
  /// **'Temps réel pointé × taux horaire de chaque machine (Paramètres → Machines)'**
  String get elementTempsAide;

  /// No description provided for @elementMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Matière'**
  String get elementMatiere;

  /// No description provided for @elementMatiereAide.
  ///
  /// In fr, this message translates to:
  /// **'Prix payés saisis dans Achats'**
  String get elementMatiereAide;

  /// No description provided for @elementExterieur.
  ///
  /// In fr, this message translates to:
  /// **'Frais extérieurs (sous-traitance)'**
  String get elementExterieur;

  /// No description provided for @margeParDefaut.
  ///
  /// In fr, this message translates to:
  /// **'Marge par défaut'**
  String get margeParDefaut;

  /// No description provided for @margeParDefautAide.
  ///
  /// In fr, this message translates to:
  /// **'Vide = 0 %. La marge propre d’un client (Paramètres → Clients) la remplace.'**
  String get margeParDefautAide;

  /// No description provided for @formuleTarif.
  ///
  /// In fr, this message translates to:
  /// **'Prix proposé par pièce = (Σ minutes ÷ 60 × taux DA/h + matière DA + frais extérieurs DA) × (1 + marge %) ÷ quantité'**
  String get formuleTarif;

  /// No description provided for @aucuneMethodeTarif.
  ///
  /// In fr, this message translates to:
  /// **'Aucune méthode de calcul : le prix est saisi à la main (Paramètres → Tarification).'**
  String get aucuneMethodeTarif;

  /// No description provided for @margeLibelle.
  ///
  /// In fr, this message translates to:
  /// **'Marge {pct} %'**
  String margeLibelle(String pct);

  /// No description provided for @totalPieces.
  ///
  /// In fr, this message translates to:
  /// **'Total ({n} pièces)'**
  String totalPieces(int n);

  /// No description provided for @prixPropose.
  ///
  /// In fr, this message translates to:
  /// **'Prix proposé par pièce'**
  String get prixPropose;

  /// No description provided for @manqueTaux.
  ///
  /// In fr, this message translates to:
  /// **'Une machine utilisée n’a pas de taux horaire : son temps n’est pas compté.'**
  String get manqueTaux;

  /// No description provided for @manqueTemps.
  ///
  /// In fr, this message translates to:
  /// **'Temps non saisi pour cette pièce : le coût temps est incomplet.'**
  String get manqueTemps;

  /// No description provided for @manquePrixMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Un achat n’a pas de prix : le coût matière est incomplet.'**
  String get manquePrixMatiere;

  /// No description provided for @ongletSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde'**
  String get ongletSauvegarde;

  /// No description provided for @aideSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Le Serveur se sauvegarde tout seul une fois par jour dans ce dossier (un 2e disque est conseillé). Copiez aussi régulièrement ce dossier sur une clé USB.'**
  String get aideSauvegarde;

  /// No description provided for @sauvegardeSurServeur.
  ///
  /// In fr, this message translates to:
  /// **'La sauvegarde se règle sur le Serveur.'**
  String get sauvegardeSurServeur;

  /// No description provided for @sauvegardeAncienne.
  ///
  /// In fr, this message translates to:
  /// **'Aucune sauvegarde depuis plus de 48 h : cliquez sur « Sauvegarder maintenant » et vérifiez le dossier.'**
  String get sauvegardeAncienne;

  /// No description provided for @derniereSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Dernière sauvegarde : {date}'**
  String derniereSauvegarde(String date);

  /// No description provided for @dossierSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Dossier des sauvegardes'**
  String get dossierSauvegarde;

  /// No description provided for @dossierSauvegardeAide.
  ///
  /// In fr, this message translates to:
  /// **'Ex. D:\\UsiFlow-Sauvegardes (autre disque que Windows)'**
  String get dossierSauvegardeAide;

  /// No description provided for @sauvegardesConservees.
  ///
  /// In fr, this message translates to:
  /// **'Nombre gardé'**
  String get sauvegardesConservees;

  /// No description provided for @sauvegarderMaintenant.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarder maintenant'**
  String get sauvegarderMaintenant;

  /// No description provided for @sauvegardeFaite.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde faite : {nom}'**
  String sauvegardeFaite(String nom);

  /// No description provided for @erreurSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde impossible : {detail}'**
  String erreurSauvegarde(String detail);

  /// No description provided for @aucuneSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Aucune sauvegarde pour le moment.'**
  String get aucuneSauvegarde;

  /// No description provided for @restaurer.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer'**
  String get restaurer;

  /// No description provided for @restaurerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer {nom} ?'**
  String restaurerTitre(String nom);

  /// No description provided for @restaurerAvertissement.
  ///
  /// In fr, this message translates to:
  /// **'Tout ce qui a été fait après cette sauvegarde sera perdu sur le Serveur. La base actuelle est gardée à côté (« avant-restauration »). Les numéros déjà donnés ne seront jamais réutilisés.'**
  String get restaurerAvertissement;

  /// No description provided for @restaurationPrete.
  ///
  /// In fr, this message translates to:
  /// **'Restauration prête'**
  String get restaurationPrete;

  /// No description provided for @restaurationPreteAide.
  ///
  /// In fr, this message translates to:
  /// **'UsiFlow va se fermer. Relancez-le : la sauvegarde sera restaurée avant l’ouverture.'**
  String get restaurationPreteAide;

  /// No description provided for @fermerUsiflow.
  ///
  /// In fr, this message translates to:
  /// **'Fermer UsiFlow'**
  String get fermerUsiflow;

  /// No description provided for @erreurIpVide.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez l’adresse IP du Serveur (affichée sur le PC Serveur : Paramètres → Appareils).'**
  String get erreurIpVide;

  /// No description provided for @erreurIpInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Adresse IP invalide : 4 nombres de 0 à 255 (ex. 192.168.1.10). Recopiez celle affichée sur le PC Serveur.'**
  String get erreurIpInvalide;

  /// No description provided for @erreurNomAppareilVide.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un nom à cet appareil (ex. Téléphone tour 1).'**
  String get erreurNomAppareilVide;

  /// No description provided for @erreurCodeSixChiffres.
  ///
  /// In fr, this message translates to:
  /// **'Le code d’appairage a 6 chiffres (affiché 10 minutes sur le PC Serveur).'**
  String get erreurCodeSixChiffres;

  /// No description provided for @adresseADistance.
  ///
  /// In fr, this message translates to:
  /// **'À distance (NetBird)'**
  String get adresseADistance;

  /// No description provided for @accesDistance.
  ///
  /// In fr, this message translates to:
  /// **'Accès à distance'**
  String get accesDistance;

  /// No description provided for @accesDistanceInactif.
  ///
  /// In fr, this message translates to:
  /// **'Pour un téléphone hors de l’atelier (4G, autre Wi-Fi) : réseau privé NetBird, gratuit.'**
  String get accesDistanceInactif;

  /// No description provided for @accesDistanceActif.
  ///
  /// In fr, this message translates to:
  /// **'Actif. Adresse à donner aux appareils éloignés : {adresse}'**
  String accesDistanceActif(String adresse);

  /// No description provided for @commentFaire.
  ///
  /// In fr, this message translates to:
  /// **'Comment faire ?'**
  String get commentFaire;

  /// No description provided for @guideNetbirdIntro.
  ///
  /// In fr, this message translates to:
  /// **'NetBird crée un réseau privé chiffré entre ce PC et les téléphones éloignés, comme s’ils étaient dans l’atelier. Aucun port à ouvrir, fonctionne aussi en 4G.'**
  String get guideNetbirdIntro;

  /// No description provided for @guideNetbird1.
  ///
  /// In fr, this message translates to:
  /// **'Créez un compte gratuit sur app.netbird.io (avec Google ou un e-mail).'**
  String get guideNetbird1;

  /// No description provided for @guideNetbird2.
  ///
  /// In fr, this message translates to:
  /// **'Sur CE PC Serveur : téléchargez NetBird depuis netbird.io/download, installez-le et connectez-vous avec ce compte. Laissez-le démarrer avec Windows.'**
  String get guideNetbird2;

  /// No description provided for @guideNetbird3.
  ///
  /// In fr, this message translates to:
  /// **'Sur chaque téléphone éloigné : installez « NetBird » depuis le Play Store et connectez-vous au même compte (ou invitez la personne depuis app.netbird.io → Users).'**
  String get guideNetbird3;

  /// No description provided for @guideNetbird4.
  ///
  /// In fr, this message translates to:
  /// **'Revenez ici : l’adresse « À distance » (100.x.x.x) apparaît en vert. Sur le téléphone, saisissez CETTE adresse avec le code à 6 chiffres. Elle marche aussi dans l’atelier.'**
  String get guideNetbird4;

  /// No description provided for @guideNetbird5.
  ///
  /// In fr, this message translates to:
  /// **'NetBird doit rester allumé sur le PC et sur le téléphone. Sinon, le téléphone travaille hors ligne et envoie tout au retour.'**
  String get guideNetbird5;

  /// No description provided for @guideNetbirdNote.
  ///
  /// In fr, this message translates to:
  /// **'Formule gratuite NetBird : 5 utilisateurs, 100 appareils (tarifs publiés par NetBird en décembre 2026, à vérifier sur netbird.io/pricing). Seuls les appareils de votre compte peuvent joindre le Serveur.'**
  String get guideNetbirdNote;

  /// No description provided for @adresseServeurDistanceAide.
  ///
  /// In fr, this message translates to:
  /// **'Hors de l’atelier : utilisez l’adresse « À distance » 100.x.x.x (NetBird).'**
  String get adresseServeurDistanceAide;

  /// No description provided for @motDePasseOublie.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get motDePasseOublie;

  /// No description provided for @recuperationTitre.
  ///
  /// In fr, this message translates to:
  /// **'Récupérer un compte administrateur'**
  String get recuperationTitre;

  /// No description provided for @recuperationExplication.
  ///
  /// In fr, this message translates to:
  /// **'Pour prouver que vous avez accès à ce PC Serveur, UsiFlow a écrit un code à 8 chiffres dans un fichier de son dossier de données. Ouvrez ce fichier et tapez le code ci-dessous (valable 15 min).'**
  String get recuperationExplication;

  /// No description provided for @ouvrirDossier.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le dossier'**
  String get ouvrirDossier;

  /// No description provided for @codeRecuperation.
  ///
  /// In fr, this message translates to:
  /// **'Code à 8 chiffres'**
  String get codeRecuperation;

  /// No description provided for @verifier.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get verifier;

  /// No description provided for @recuperationChoisirCompte.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le compte administrateur et son nouveau mot de passe.'**
  String get recuperationChoisirCompte;

  /// No description provided for @nouveauMotDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get nouveauMotDePasse;

  /// No description provided for @confirmerMotDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmerMotDePasse;

  /// No description provided for @erreurCodeRecuperation.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect.'**
  String get erreurCodeRecuperation;

  /// No description provided for @erreurCodeExpire.
  ///
  /// In fr, this message translates to:
  /// **'Code expiré ou annulé. Un nouveau code a été écrit dans le fichier.'**
  String get erreurCodeExpire;

  /// No description provided for @recuperationReussie.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe changé. Connectez-vous avec l’identifiant « {identifiant} ».'**
  String recuperationReussie(String identifiant);

  /// No description provided for @recuperationAucunAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Aucun administrateur actif trouvé dans la base.'**
  String get recuperationAucunAdmin;

  /// No description provided for @recuperationPosteClient.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe se récupère sur le PC Serveur.'**
  String get recuperationPosteClient;

  /// No description provided for @ajouterPlan.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter le plan'**
  String get ajouterPlan;

  /// No description provided for @voirPlan.
  ///
  /// In fr, this message translates to:
  /// **'Voir le plan'**
  String get voirPlan;

  /// No description provided for @remplacerPlan.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer (nouvel indice)'**
  String get remplacerPlan;

  /// No description provided for @planIndice.
  ///
  /// In fr, this message translates to:
  /// **'Plan · indice {indice}'**
  String planIndice(String indice);

  /// No description provided for @planEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Plan enregistré (indice {indice}).'**
  String planEnregistre(String indice);

  /// No description provided for @erreurFormatPlan.
  ///
  /// In fr, this message translates to:
  /// **'Format non pris en charge : PDF, image (JPG, PNG…) ou CAO (DXF, DWG, STEP, IGES, STL, SolidWorks…).'**
  String get erreurFormatPlan;

  /// No description provided for @erreurPlanTropGros.
  ///
  /// In fr, this message translates to:
  /// **'Fichier trop gros (maximum {max} Mo).'**
  String erreurPlanTropGros(int max);

  /// No description provided for @chargementPlan.
  ///
  /// In fr, this message translates to:
  /// **'Chargement du plan…'**
  String get chargementPlan;

  /// No description provided for @erreurPlanServeur.
  ///
  /// In fr, this message translates to:
  /// **'Plan non disponible : Serveur injoignable. Réessayez quand vous êtes sur le Wi-Fi de l’atelier.'**
  String get erreurPlanServeur;

  /// No description provided for @erreurPlanIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Fichier du plan introuvable sur ce PC.'**
  String get erreurPlanIntrouvable;

  /// No description provided for @actionPlanAjoute.
  ///
  /// In fr, this message translates to:
  /// **'Plan ajouté'**
  String get actionPlanAjoute;

  /// No description provided for @actionPlanRemplace.
  ///
  /// In fr, this message translates to:
  /// **'Plan remplacé (nouvel indice)'**
  String get actionPlanRemplace;

  /// No description provided for @scannerQr.
  ///
  /// In fr, this message translates to:
  /// **'Scanner le QR'**
  String get scannerQr;

  /// No description provided for @scannerQrServeur.
  ///
  /// In fr, this message translates to:
  /// **'Scanner le QR du Serveur'**
  String get scannerQrServeur;

  /// No description provided for @scannerQrConsigne.
  ///
  /// In fr, this message translates to:
  /// **'Visez le QR affiché sur le PC Serveur : Paramètres → Appareils → Appairer un appareil.'**
  String get scannerQrConsigne;

  /// No description provided for @scannerQrAide.
  ///
  /// In fr, this message translates to:
  /// **'Ou scannez ce QR avec le téléphone : adresse et code remplis seuls.'**
  String get scannerQrAide;

  /// No description provided for @qrNonReconnu.
  ///
  /// In fr, this message translates to:
  /// **'Ce QR n’est pas un QR d’appairage UsiFlow.'**
  String get qrNonReconnu;

  /// No description provided for @qrLuSuite.
  ///
  /// In fr, this message translates to:
  /// **'Tapez le nom de l’appareil puis « Appairer ».'**
  String get qrLuSuite;

  /// No description provided for @rechercheServeur.
  ///
  /// In fr, this message translates to:
  /// **'Recherche du Serveur sur le Wi-Fi…'**
  String get rechercheServeur;

  /// No description provided for @aucunServeurTrouve.
  ///
  /// In fr, this message translates to:
  /// **'Serveur non trouvé automatiquement : scannez le QR ou tapez l’adresse.'**
  String get aucunServeurTrouve;

  /// No description provided for @serveursTrouves.
  ///
  /// In fr, this message translates to:
  /// **'Serveur trouvé sur le Wi-Fi :'**
  String get serveursTrouves;

  /// No description provided for @rechercherANouveau.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get rechercherANouveau;

  /// No description provided for @pointAccesPc.
  ///
  /// In fr, this message translates to:
  /// **'Point d’accès du PC (sans routeur)'**
  String get pointAccesPc;

  /// No description provided for @pointAccesInactif.
  ///
  /// In fr, this message translates to:
  /// **'Pas de routeur ? Ce PC peut créer lui-même le Wi-Fi de l’atelier pour les téléphones.'**
  String get pointAccesInactif;

  /// No description provided for @pointAccesActif.
  ///
  /// In fr, this message translates to:
  /// **'Actif : les téléphones connectés au Wi-Fi du PC utilisent {adresse}.'**
  String pointAccesActif(String adresse);

  /// No description provided for @ouvrirReglagesWindows.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le réglage Windows'**
  String get ouvrirReglagesWindows;

  /// No description provided for @guidePointAccesIntro.
  ///
  /// In fr, this message translates to:
  /// **'Windows peut transformer ce PC en point d’accès Wi-Fi (« Point d’accès mobile ») : les téléphones s’y connectent directement, sans routeur.'**
  String get guidePointAccesIntro;

  /// No description provided for @guidePointAcces1.
  ///
  /// In fr, this message translates to:
  /// **'Cliquez « Ouvrir le réglage Windows » (Paramètres → Réseau et Internet → Point d’accès mobile).'**
  String get guidePointAcces1;

  /// No description provided for @guidePointAcces2.
  ///
  /// In fr, this message translates to:
  /// **'Notez le nom du réseau et le mot de passe (bouton « Modifier » pour les changer), puis activez le point d’accès.'**
  String get guidePointAcces2;

  /// No description provided for @guidePointAcces3.
  ///
  /// In fr, this message translates to:
  /// **'Sur chaque téléphone : connectez le Wi-Fi à ce réseau.'**
  String get guidePointAcces3;

  /// No description provided for @guidePointAcces4.
  ///
  /// In fr, this message translates to:
  /// **'Dans UsiFlow sur le téléphone : le Serveur est trouvé seul (ou scannez le QR). Adresse habituelle : 192.168.137.1.'**
  String get guidePointAcces4;

  /// No description provided for @guidePointAccesNote.
  ///
  /// In fr, this message translates to:
  /// **'Limites : 8 appareils par défaut (Windows), carte Wi-Fi nécessaire dans le PC, portée plus courte qu’un routeur. Windows peut demander que le PC soit relié à un réseau pour activer le point d’accès.'**
  String get guidePointAccesNote;

  /// No description provided for @fichierCaoAjoute.
  ///
  /// In fr, this message translates to:
  /// **'Fichier CAO joint : {nom}'**
  String fichierCaoAjoute(String nom);

  /// No description provided for @fichierCaoSurPc.
  ///
  /// In fr, this message translates to:
  /// **'Fichier CAO : à ouvrir sur un PC (SolidWorks, AutoCAD, logiciel FAO…).'**
  String get fichierCaoSurPc;

  /// No description provided for @ouvrirAvecLogiciel.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir avec le logiciel du PC'**
  String get ouvrirAvecLogiciel;

  /// No description provided for @fichiersJoints.
  ///
  /// In fr, this message translates to:
  /// **'Plans et fichiers'**
  String get fichiersJoints;

  /// No description provided for @ajouterFichier.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter (PDF, photo, CAO)'**
  String get ajouterFichier;

  /// No description provided for @actionFichierCaoAjoute.
  ///
  /// In fr, this message translates to:
  /// **'Fichier CAO joint'**
  String get actionFichierCaoAjoute;

  /// No description provided for @exportExcelTitre.
  ///
  /// In fr, this message translates to:
  /// **'Export Excel par société'**
  String get exportExcelTitre;

  /// No description provided for @exportExcelAide.
  ///
  /// In fr, this message translates to:
  /// **'Un dossier par société : son fichier Excel (commandes, état, livraisons, paiements) et ses plans / fichiers CAO liés. Mis à jour chaque jour, lisible même sans UsiFlow.'**
  String get exportExcelAide;

  /// No description provided for @dossierExport.
  ///
  /// In fr, this message translates to:
  /// **'Dossier des données Excel'**
  String get dossierExport;

  /// No description provided for @exporterMaintenant.
  ///
  /// In fr, this message translates to:
  /// **'Exporter maintenant'**
  String get exporterMaintenant;

  /// No description provided for @changerDossier.
  ///
  /// In fr, this message translates to:
  /// **'Changer de dossier'**
  String get changerDossier;

  /// No description provided for @exportJamais.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore exporté.'**
  String get exportJamais;

  /// No description provided for @dernierExport.
  ///
  /// In fr, this message translates to:
  /// **'Dernier export : {date}'**
  String dernierExport(String date);

  /// No description provided for @exportFait.
  ///
  /// In fr, this message translates to:
  /// **'Export terminé : {classeurs} fichier(s) Excel, {fichiers} plan(s) / fichier(s) copié(s).'**
  String exportFait(int classeurs, int fichiers);

  /// No description provided for @exportFichiersOuverts.
  ///
  /// In fr, this message translates to:
  /// **'{n} fichier(s) Excel ouvert(s) : fermez Excel puis exportez à nouveau.'**
  String exportFichiersOuverts(int n);

  /// No description provided for @navJournee.
  ///
  /// In fr, this message translates to:
  /// **'Journée'**
  String get navJournee;

  /// No description provided for @sousTitreJournee.
  ///
  /// In fr, this message translates to:
  /// **'Présence des ouvriers et arrêts du jour avec leurs motifs.'**
  String get sousTitreJournee;

  /// No description provided for @jourPrecedent.
  ///
  /// In fr, this message translates to:
  /// **'Jour précédent'**
  String get jourPrecedent;

  /// No description provided for @jourSuivant.
  ///
  /// In fr, this message translates to:
  /// **'Jour suivant'**
  String get jourSuivant;

  /// No description provided for @aujourdhui.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get aujourdhui;

  /// No description provided for @presenceTitre.
  ///
  /// In fr, this message translates to:
  /// **'Présence'**
  String get presenceTitre;

  /// No description provided for @presentsCompte.
  ///
  /// In fr, this message translates to:
  /// **'{n} présent(s)'**
  String presentsCompte(int n);

  /// No description provided for @aucunePresence.
  ///
  /// In fr, this message translates to:
  /// **'Personne n\'a commencé sa journée.'**
  String get aucunePresence;

  /// No description provided for @presentDepuis.
  ///
  /// In fr, this message translates to:
  /// **'Présent depuis {heure}'**
  String presentDepuis(String heure);

  /// No description provided for @arretsDuJour.
  ///
  /// In fr, this message translates to:
  /// **'Arrêts du jour'**
  String get arretsDuJour;

  /// No description provided for @totalArrets.
  ///
  /// In fr, this message translates to:
  /// **'Total {duree}'**
  String totalArrets(String duree);

  /// No description provided for @aucunArret.
  ///
  /// In fr, this message translates to:
  /// **'Aucun arrêt ce jour-là.'**
  String get aucunArret;

  /// No description provided for @parMotif.
  ///
  /// In fr, this message translates to:
  /// **'Par motif'**
  String get parMotif;

  /// No description provided for @parOuvrier.
  ///
  /// In fr, this message translates to:
  /// **'Par ouvrier'**
  String get parOuvrier;

  /// No description provided for @parMachine.
  ///
  /// In fr, this message translates to:
  /// **'Par machine'**
  String get parMachine;

  /// No description provided for @detailArrets.
  ///
  /// In fr, this message translates to:
  /// **'Détail'**
  String get detailArrets;

  /// No description provided for @motifInconnu.
  ///
  /// In fr, this message translates to:
  /// **'Motif inconnu'**
  String get motifInconnu;

  /// No description provided for @debutJournee.
  ///
  /// In fr, this message translates to:
  /// **'Début de journée'**
  String get debutJournee;

  /// No description provided for @finJournee.
  ///
  /// In fr, this message translates to:
  /// **'Fin de journée'**
  String get finJournee;

  /// No description provided for @finJourneeQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Terminer votre journée ?'**
  String get finJourneeQuestion;

  /// No description provided for @bonneJournee.
  ///
  /// In fr, this message translates to:
  /// **'Bonne journée !'**
  String get bonneJournee;

  /// No description provided for @aDemain.
  ///
  /// In fr, this message translates to:
  /// **'À demain !'**
  String get aDemain;

  /// No description provided for @erreurJourneeTravailEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Un travail est en cours : appuyez d\'abord sur PAUSE ou FIN.'**
  String get erreurJourneeTravailEnCours;

  /// No description provided for @erreurJourneeDejaCommencee.
  ///
  /// In fr, this message translates to:
  /// **'Votre journée est déjà commencée.'**
  String get erreurJourneeDejaCommencee;

  /// No description provided for @erreurJourneePasCommencee.
  ///
  /// In fr, this message translates to:
  /// **'Votre journée n\'est pas commencée.'**
  String get erreurJourneePasCommencee;

  /// No description provided for @alertesDelaiTitre.
  ///
  /// In fr, this message translates to:
  /// **'Alertes de délai'**
  String get alertesDelaiTitre;

  /// No description provided for @enRetardCompte.
  ///
  /// In fr, this message translates to:
  /// **'{n} en retard'**
  String enRetardCompte(int n);

  /// No description provided for @bientotCompte.
  ///
  /// In fr, this message translates to:
  /// **'{n} bientôt'**
  String bientotCompte(int n);

  /// No description provided for @bientotTitre.
  ///
  /// In fr, this message translates to:
  /// **'Délai dans moins de {n} jour(s)'**
  String bientotTitre(int n);

  /// No description provided for @nouvellePieceEnRetard.
  ///
  /// In fr, this message translates to:
  /// **'Pièce en retard : {piece}'**
  String nouvellePieceEnRetard(String piece);

  /// No description provided for @joursAlerteDelai.
  ///
  /// In fr, this message translates to:
  /// **'Prévenir avant le délai (jours)'**
  String get joursAlerteDelai;

  /// No description provided for @joursAlerteDelaiAide.
  ///
  /// In fr, this message translates to:
  /// **'0 = seulement quand le délai est dépassé'**
  String get joursAlerteDelaiAide;

  /// No description provided for @enMarche.
  ///
  /// In fr, this message translates to:
  /// **'En marche'**
  String get enMarche;

  /// No description provided for @machineLibre.
  ///
  /// In fr, this message translates to:
  /// **'Libre'**
  String get machineLibre;

  /// No description provided for @travailCommence.
  ///
  /// In fr, this message translates to:
  /// **'C\'est parti !'**
  String get travailCommence;

  /// No description provided for @glisserIci.
  ///
  /// In fr, this message translates to:
  /// **'Déposer ici pour affecter'**
  String get glisserIci;

  /// No description provided for @prevenirClient.
  ///
  /// In fr, this message translates to:
  /// **'Prévenir le client (WhatsApp)'**
  String get prevenirClient;

  /// No description provided for @modeleWhatsApp.
  ///
  /// In fr, this message translates to:
  /// **'Message WhatsApp type'**
  String get modeleWhatsApp;

  /// No description provided for @aucunTelephoneClient.
  ///
  /// In fr, this message translates to:
  /// **'Aucun numéro enregistré pour ce client : tapez-le (ajoutez-le aussi dans Paramètres → Clients).'**
  String get aucunTelephoneClient;

  /// No description provided for @numeroInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Numéro invalide'**
  String get numeroInvalide;

  /// No description provided for @message.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @whatsAppAide.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp s\'ouvre avec le message prêt : vérifiez puis appuyez sur Envoyer.'**
  String get whatsAppAide;

  /// No description provided for @ouvrirWhatsApp.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir WhatsApp'**
  String get ouvrirWhatsApp;

  /// No description provided for @whatsAppIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir WhatsApp ni le navigateur sur cet appareil.'**
  String get whatsAppIndisponible;

  /// No description provided for @modeleWhatsAppDefaut.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour [client],\nVos pièces sont prêtes :\n[pieces]\nVous pouvez passer les récupérer.\n[atelier]'**
  String get modeleWhatsAppDefaut;

  /// No description provided for @modeleWhatsAppAide.
  ///
  /// In fr, this message translates to:
  /// **'Vide = message par défaut. Champs remplacés : [client], [pieces], [atelier].'**
  String get modeleWhatsAppAide;

  /// No description provided for @modeDemo.
  ///
  /// In fr, this message translates to:
  /// **'Mode Démo'**
  String get modeDemo;

  /// No description provided for @demoAide.
  ///
  /// In fr, this message translates to:
  /// **'Charge un atelier fictif (clients, machines, ouvriers, pièces à toutes les étapes, pointages) pour tout essayer sans rien saisir. Numéros DEMO-… : votre numérotation n\'est pas touchée.'**
  String get demoAide;

  /// No description provided for @demoChargeeAide.
  ///
  /// In fr, this message translates to:
  /// **'Données de démo présentes. Tous les comptes : mot de passe demo1234 sur PC, PIN {pin} sur téléphone. Bureau : {comptes}. Retirez la démo avant de travailler pour de vrai.'**
  String demoChargeeAide(String comptes, String pin);

  /// No description provided for @demoSuffixe.
  ///
  /// In fr, this message translates to:
  /// **'démo'**
  String get demoSuffixe;

  /// No description provided for @demoCharger.
  ///
  /// In fr, this message translates to:
  /// **'Charger la démo'**
  String get demoCharger;

  /// No description provided for @demoChargee.
  ///
  /// In fr, this message translates to:
  /// **'Démo chargée : ouvrez À faire, Affectation, Suivi et Journée.'**
  String get demoChargee;

  /// No description provided for @demoRetirer.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la démo'**
  String get demoRetirer;

  /// No description provided for @demoRetirerQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les données de démonstration seront retirées (vos vraies données restent).'**
  String get demoRetirerQuestion;

  /// No description provided for @demoRetiree.
  ///
  /// In fr, this message translates to:
  /// **'Démo retirée.'**
  String get demoRetiree;

  /// No description provided for @ecranAtelier.
  ///
  /// In fr, this message translates to:
  /// **'Écran atelier (TV)'**
  String get ecranAtelier;

  /// No description provided for @machinesArretees.
  ///
  /// In fr, this message translates to:
  /// **'arrêtées'**
  String get machinesArretees;

  /// No description provided for @enFileCompte.
  ///
  /// In fr, this message translates to:
  /// **'{n} en file'**
  String enFileCompte(int n);

  /// No description provided for @aucuneAlerteDelai.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce en retard.'**
  String get aucuneAlerteDelai;

  /// No description provided for @visiteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Comment utiliser cet écran'**
  String get visiteTitre;

  /// No description provided for @visiteCompris.
  ///
  /// In fr, this message translates to:
  /// **'Compris'**
  String get visiteCompris;

  /// No description provided for @visiteRevoir.
  ///
  /// In fr, this message translates to:
  /// **'Aide de cet écran'**
  String get visiteRevoir;

  /// No description provided for @visiteTodo.
  ///
  /// In fr, this message translates to:
  /// **'Chaque tuile compte ce qui attend une action : cliquez dessus pour y aller.\nLes machines changent de couleur en direct : vert en marche, orange en pause, rouge en panne.\n« Écran atelier (TV) » affiche tout en grand sur un écran de l\'atelier.'**
  String get visiteTodo;

  /// No description provided for @visiteSuivi.
  ///
  /// In fr, this message translates to:
  /// **'Kanban ou Tableau : votre choix est retenu.\nGlissez une carte vers la colonne suivante pour avancer la pièce, vers la précédente pour un retour arrière (motif demandé).\nCliquez une pièce pour voir sa fiche, son plan et son historique.'**
  String get visiteSuivi;

  /// No description provided for @visiteCommandes.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle commande : Ctrl+N. Choisissez le client, ses anciennes pièces sont proposées.\nUne commande peut avoir plusieurs lignes (pièces) avec quantité, délai et priorité.\n« Valider » envoie les pièces à l\'étape suivante.'**
  String get visiteCommandes;

  /// No description provided for @visitePreparation.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez le plan (PDF, photo ou fichier CAO) : il sera visible à toutes les étapes et sur le téléphone.\nIndiquez les opérations (gamme) et le type de machine.\nLe brut (dimensions de la matière) aide les Achats.'**
  String get visitePreparation;

  /// No description provided for @visiteAffectation.
  ///
  /// In fr, this message translates to:
  /// **'En haut : recherche et filtres (client, machine, en retard) sur la liste et sur toutes les files.\nGlissez une pièce de « À affecter » sur la file d\'une machine ; glissez les lignes pour changer l\'ordre.\nOuvrier sans téléphone ou téléphone éteint : Démarrer, Pause et Terminer sont sur chaque ligne ; « Terminer » passe la pièce à l\'étape suivante.'**
  String get visiteAffectation;

  /// No description provided for @visiteSaisie.
  ///
  /// In fr, this message translates to:
  /// **'Ici on saisit les temps des ouvriers sans téléphone : en direct (Démarrer, Pause, Terminer) ou d\'après la fiche papier (Début et fin).\nEntrez la date, l\'heure de début et de fin et la quantité faite.\nUn travail non terminé bloque la pièce en Fabrication (sauf « passer sans temps »).'**
  String get visiteSaisie;

  /// No description provided for @visiteJournee.
  ///
  /// In fr, this message translates to:
  /// **'Présence : qui a commencé et terminé sa journée sur le téléphone.\nArrêts du jour : chaque PAUSE et sa durée, totaux par motif, ouvrier et machine.\nChangez de jour avec les flèches.'**
  String get visiteJournee;

  /// No description provided for @visiteAchats.
  ///
  /// In fr, this message translates to:
  /// **'Chaque pièce attend sa matière : indiquez la quantité achetée (obligatoire) et le fournisseur.\nMatière fournie par le client : l\'étape est sautée.\nUne erreur ? Le retour arrière annule l\'achat sans rien effacer.'**
  String get visiteAchats;

  /// No description provided for @visiteControle.
  ///
  /// In fr, this message translates to:
  /// **'Contrôlez la quantité : tout bon → étape suivante.\nRejet : motif obligatoire ; la pièce revient en Fabrication et apparaît dans Notifications.\nUn temps non saisi est signalé ici.'**
  String get visiteControle;

  /// No description provided for @visiteTarification.
  ///
  /// In fr, this message translates to:
  /// **'Le prix proposé vient des temps réels pointés (méthode réglable dans Paramètres).\nVous pouvez le modifier : tapez le prix d\'une pièce ou le prix de toute la quantité, l\'autre est calculé.\nLa marge du client l\'emporte sur la marge générale.'**
  String get visiteTarification;

  /// No description provided for @visiteLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Pièces prêtes groupées par client : livraison partielle possible, le BL est numéroté par le Serveur.\nLa recherche et le filtre client valent pour les quatre onglets.\nOnglet « BL » : chaque bon montre s\'il est payé ; « À encaisser » : enregistrez les paiements, même partiels.'**
  String get visiteLivraison;

  /// No description provided for @visiteArchive.
  ///
  /// In fr, this message translates to:
  /// **'Les pièces livrées et payées sont ici, avec tout leur historique.\nLa recherche (Ctrl+K) retrouve une pièce par numéro, désignation ou client.\nL\'export Excel par société est dans Paramètres → Sauvegarde.'**
  String get visiteArchive;

  /// No description provided for @visiteNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Pièces rejetées au contrôle, à réaffecter.\nCliquez « Affecter » pour choisir une machine et un ouvrier pour la retouche.\nLe temps de retouche est compté à part.'**
  String get visiteNotifications;

  /// No description provided for @visiteParametres.
  ///
  /// In fr, this message translates to:
  /// **'Commencez par Entreprise, Machines et Utilisateurs (ouvriers avec PIN).\nAppareils : le QR à scanner avec les téléphones.\n« Charger la démo » dans Entreprise pour essayer avec un atelier fictif.'**
  String get visiteParametres;

  /// No description provided for @minParPiece.
  ///
  /// In fr, this message translates to:
  /// **'min/pièce'**
  String get minParPiece;

  /// No description provided for @minParPieceAide.
  ///
  /// In fr, this message translates to:
  /// **'Temps estimé par pièce (optionnel) : sert à comparer estimé et réel et au TRS.'**
  String get minParPieceAide;

  /// No description provided for @tempsEstime.
  ///
  /// In fr, this message translates to:
  /// **'Temps estimé'**
  String get tempsEstime;

  /// No description provided for @ecartEstime.
  ///
  /// In fr, this message translates to:
  /// **'Écart réel / estimé'**
  String get ecartEstime;

  /// No description provided for @trsTitre.
  ///
  /// In fr, this message translates to:
  /// **'TRS des machines'**
  String get trsTitre;

  /// No description provided for @periodeJour.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get periodeJour;

  /// No description provided for @periodeJours.
  ///
  /// In fr, this message translates to:
  /// **'{n} jours'**
  String periodeJours(int n);

  /// No description provided for @trsFormules.
  ///
  /// In fr, this message translates to:
  /// **'Disponibilité = marche / (marche + arrêts pointés) · Performance = Σ(quantité faite × min estimées par pièce) / marche · Qualité = (contrôlées − rejetées) / contrôlées · TRS = D × P × Q (Q = 100 % si aucun contrôle).'**
  String get trsFormules;

  /// No description provided for @trsAucuneDonnee.
  ///
  /// In fr, this message translates to:
  /// **'Aucun pointage sur cette période.'**
  String get trsAucuneDonnee;

  /// No description provided for @trsSansEstimation.
  ///
  /// In fr, this message translates to:
  /// **'Performance « — » : ajoutez les minutes estimées par pièce dans la gamme (Préparation).'**
  String get trsSansEstimation;

  /// No description provided for @trsDisponibilite.
  ///
  /// In fr, this message translates to:
  /// **'Disponibilité'**
  String get trsDisponibilite;

  /// No description provided for @trsPerformance.
  ///
  /// In fr, this message translates to:
  /// **'Performance'**
  String get trsPerformance;

  /// No description provided for @trsQualite.
  ///
  /// In fr, this message translates to:
  /// **'Qualité'**
  String get trsQualite;

  /// No description provided for @arrets.
  ///
  /// In fr, this message translates to:
  /// **'Arrêts'**
  String get arrets;

  /// No description provided for @navDevis.
  ///
  /// In fr, this message translates to:
  /// **'Devis'**
  String get navDevis;

  /// No description provided for @sousTitreDevis.
  ///
  /// In fr, this message translates to:
  /// **'Prix proposé à partir des temps réels des pièces déjà faites.'**
  String get sousTitreDevis;

  /// No description provided for @visiteDevis.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le client, tapez la désignation puis « Calculer » : UsiFlow cherche les dernières pièces identiques et leurs temps réels.\nLe prix proposé = (coût du temps + matière) par pièce × (1 + marge) ; vous pouvez le modifier.\nImprimez le devis en PDF ; accepté, il devient une commande en un clic.'**
  String get visiteDevis;

  /// No description provided for @devisAide.
  ///
  /// In fr, this message translates to:
  /// **'Le calcul utilise les temps pointés, le taux horaire des machines (Paramètres → Machines), le prix de la matière achetée et la marge (client, sinon méthode de tarification).'**
  String get devisAide;

  /// No description provided for @nouveauDevis.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau devis'**
  String get nouveauDevis;

  /// No description provided for @aucunDevis.
  ///
  /// In fr, this message translates to:
  /// **'Aucun devis pour le moment.'**
  String get aucunDevis;

  /// No description provided for @devisBrouillon.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get devisBrouillon;

  /// No description provided for @devisEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé'**
  String get devisEnvoye;

  /// No description provided for @devisAccepte.
  ///
  /// In fr, this message translates to:
  /// **'Accepté'**
  String get devisAccepte;

  /// No description provided for @devisRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get devisRefuse;

  /// No description provided for @devisMarquerEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Marquer envoyé'**
  String get devisMarquerEnvoye;

  /// No description provided for @devisMarquerAccepte.
  ///
  /// In fr, this message translates to:
  /// **'Marquer accepté'**
  String get devisMarquerAccepte;

  /// No description provided for @devisMarquerRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Marquer refusé'**
  String get devisMarquerRefuse;

  /// No description provided for @devisVersCommande.
  ///
  /// In fr, this message translates to:
  /// **'Créer la commande'**
  String get devisVersCommande;

  /// No description provided for @devisConverti.
  ///
  /// In fr, this message translates to:
  /// **'Commande créée depuis le devis.'**
  String get devisConverti;

  /// No description provided for @devisEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Devis enregistré.'**
  String get devisEnregistre;

  /// No description provided for @ajouterLigne.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une ligne'**
  String get ajouterLigne;

  /// No description provided for @calculer.
  ///
  /// In fr, this message translates to:
  /// **'Calculer'**
  String get calculer;

  /// No description provided for @jours.
  ///
  /// In fr, this message translates to:
  /// **'jours'**
  String get jours;

  /// No description provided for @note.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @marge.
  ///
  /// In fr, this message translates to:
  /// **'Marge'**
  String get marge;

  /// No description provided for @devisValidite.
  ///
  /// In fr, this message translates to:
  /// **'Validité'**
  String get devisValidite;

  /// No description provided for @devisValiditeJours.
  ///
  /// In fr, this message translates to:
  /// **'{n} jours'**
  String devisValiditeJours(int n);

  /// No description provided for @devisBase.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne de {n} pièce(s) déjà faite(s)'**
  String devisBase(int n);

  /// No description provided for @devisCoutTemps.
  ///
  /// In fr, this message translates to:
  /// **'temps'**
  String get devisCoutTemps;

  /// No description provided for @devisAucuneReference.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce identique déjà faite avec des temps pointés : saisissez le prix.'**
  String get devisAucuneReference;

  /// No description provided for @devisTauxManquant.
  ///
  /// In fr, this message translates to:
  /// **'taux horaire manquant sur une machine (coût du temps incomplet)'**
  String get devisTauxManquant;

  /// No description provided for @devisTitre.
  ///
  /// In fr, this message translates to:
  /// **'DEVIS'**
  String get devisTitre;

  /// No description provided for @devisProvisoire.
  ///
  /// In fr, this message translates to:
  /// **'Devis (numéro à venir)'**
  String get devisProvisoire;

  /// No description provided for @devisBonPourAccord.
  ///
  /// In fr, this message translates to:
  /// **'Bon pour accord (client)'**
  String get devisBonPourAccord;

  /// No description provided for @serieDevis.
  ///
  /// In fr, this message translates to:
  /// **'Devis'**
  String get serieDevis;

  /// No description provided for @rapportSemaineTitre.
  ///
  /// In fr, this message translates to:
  /// **'Rapport de la semaine'**
  String get rapportSemaineTitre;

  /// No description provided for @rapportSemaineBouton.
  ///
  /// In fr, this message translates to:
  /// **'Rapport de la semaine (PDF)'**
  String get rapportSemaineBouton;

  /// No description provided for @rapportCommandesRecues.
  ///
  /// In fr, this message translates to:
  /// **'Commandes reçues'**
  String get rapportCommandesRecues;

  /// No description provided for @rapportPieces.
  ///
  /// In fr, this message translates to:
  /// **'pièces'**
  String get rapportPieces;

  /// No description provided for @rapportPiecesLivrees.
  ///
  /// In fr, this message translates to:
  /// **'Pièces livrées'**
  String get rapportPiecesLivrees;

  /// No description provided for @rapportMontantLivre.
  ///
  /// In fr, this message translates to:
  /// **'Montant livré HT'**
  String get rapportMontantLivre;

  /// No description provided for @rapportEncaisse.
  ///
  /// In fr, this message translates to:
  /// **'Encaissé'**
  String get rapportEncaisse;

  /// No description provided for @rapportTempsArret.
  ///
  /// In fr, this message translates to:
  /// **'Temps d\'arrêt'**
  String get rapportTempsArret;

  /// No description provided for @rapportArretsParMotif.
  ///
  /// In fr, this message translates to:
  /// **'Arrêts par motif'**
  String get rapportArretsParMotif;

  /// No description provided for @rapportMotif.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get rapportMotif;

  /// No description provided for @rapportNombre.
  ///
  /// In fr, this message translates to:
  /// **'Nombre'**
  String get rapportNombre;

  /// No description provided for @rapportDuree.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get rapportDuree;

  /// No description provided for @rapportEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Rapport enregistré : {chemin}'**
  String rapportEnregistre(String chemin);

  /// No description provided for @ongletLicence.
  ///
  /// In fr, this message translates to:
  /// **'Licence'**
  String get ongletLicence;

  /// No description provided for @licenceStatutEssai.
  ///
  /// In fr, this message translates to:
  /// **'Période d\'essai'**
  String get licenceStatutEssai;

  /// No description provided for @licenceStatutActive.
  ///
  /// In fr, this message translates to:
  /// **'Licence active'**
  String get licenceStatutActive;

  /// No description provided for @licenceStatutAlerte.
  ///
  /// In fr, this message translates to:
  /// **'Licence bientôt expirée'**
  String get licenceStatutAlerte;

  /// No description provided for @licenceStatutGrace.
  ///
  /// In fr, this message translates to:
  /// **'Licence expirée : délai de grâce'**
  String get licenceStatutGrace;

  /// No description provided for @licenceStatutExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Licence expirée : lecture seule'**
  String get licenceStatutExpiree;

  /// No description provided for @licenceJoursRestants.
  ///
  /// In fr, this message translates to:
  /// **'{n} jour(s) restant(s)'**
  String licenceJoursRestants(int n);

  /// No description provided for @licenceGraceRestante.
  ///
  /// In fr, this message translates to:
  /// **'Lecture seule dans {n} jour(s)'**
  String licenceGraceRestante(int n);

  /// No description provided for @licenceFinLe.
  ///
  /// In fr, this message translates to:
  /// **'Valable jusqu\'au {date}'**
  String licenceFinLe(String date);

  /// No description provided for @licenceSociete.
  ///
  /// In fr, this message translates to:
  /// **'Société : {nom}'**
  String licenceSociete(String nom);

  /// No description provided for @licenceLectureSeuleAide.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez tout consulter, imprimer et exporter, et finir les pièces en cours. Les nouvelles commandes et les nouveaux devis sont bloqués jusqu\'au renouvellement.'**
  String get licenceLectureSeuleAide;

  /// No description provided for @licenceHorlogeReculee.
  ///
  /// In fr, this message translates to:
  /// **'L\'heure de ce PC est antérieure à la dernière date vue : vérifiez la date de Windows.'**
  String get licenceHorlogeReculee;

  /// No description provided for @licenceCodeMachine.
  ///
  /// In fr, this message translates to:
  /// **'Code machine'**
  String get licenceCodeMachine;

  /// No description provided for @licenceCodeMachineAide.
  ///
  /// In fr, this message translates to:
  /// **'Envoyez ce code avec votre reçu de paiement pour recevoir votre clé de licence.'**
  String get licenceCodeMachineAide;

  /// No description provided for @licencePrix.
  ///
  /// In fr, this message translates to:
  /// **'Prix : {prix} DA par an, tout illimité (utilisateurs, machines, appareils).'**
  String licencePrix(String prix);

  /// No description provided for @licenceCopier.
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get licenceCopier;

  /// No description provided for @licenceCopie.
  ///
  /// In fr, this message translates to:
  /// **'Copié'**
  String get licenceCopie;

  /// No description provided for @licenceImporter.
  ///
  /// In fr, this message translates to:
  /// **'Installer la licence'**
  String get licenceImporter;

  /// No description provided for @licenceCleChamp.
  ///
  /// In fr, this message translates to:
  /// **'Clé de licence (USF1…)'**
  String get licenceCleChamp;

  /// No description provided for @licenceFichier.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir un fichier .lic'**
  String get licenceFichier;

  /// No description provided for @licenceInstallee.
  ///
  /// In fr, this message translates to:
  /// **'Licence installée : valable jusqu\'au {date}'**
  String licenceInstallee(String date);

  /// No description provided for @licenceErreurFormat.
  ///
  /// In fr, this message translates to:
  /// **'Clé illisible : copiez-la en entier (elle commence par USF1).'**
  String get licenceErreurFormat;

  /// No description provided for @licenceErreurSignature.
  ///
  /// In fr, this message translates to:
  /// **'Clé invalide : la signature ne correspond pas.'**
  String get licenceErreurSignature;

  /// No description provided for @licenceErreurMachine.
  ///
  /// In fr, this message translates to:
  /// **'Cette clé a été faite pour un autre PC (code machine différent).'**
  String get licenceErreurMachine;

  /// No description provided for @licencePosteClient.
  ///
  /// In fr, this message translates to:
  /// **'La licence est installée sur le Serveur. Ce poste suit son état.'**
  String get licencePosteClient;

  /// No description provided for @licenceEditeurTitre.
  ///
  /// In fr, this message translates to:
  /// **'Éditeur : générer une licence'**
  String get licenceEditeurTitre;

  /// No description provided for @licenceEditeurAide.
  ///
  /// In fr, this message translates to:
  /// **'Visible seulement sur le PC qui contient le fichier usiflow-editeur.key. Ne donnez jamais ce fichier.'**
  String get licenceEditeurAide;

  /// No description provided for @licenceEditeurCodeClient.
  ///
  /// In fr, this message translates to:
  /// **'Code machine du client'**
  String get licenceEditeurCodeClient;

  /// No description provided for @licenceEditeurSociete.
  ///
  /// In fr, this message translates to:
  /// **'Société du client'**
  String get licenceEditeurSociete;

  /// No description provided for @licenceEditeurFin.
  ///
  /// In fr, this message translates to:
  /// **'Dernier jour valable'**
  String get licenceEditeurFin;

  /// No description provided for @licenceEditeurGenerer.
  ///
  /// In fr, this message translates to:
  /// **'Générer la clé'**
  String get licenceEditeurGenerer;

  /// No description provided for @licenceEditeurEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Fichier enregistré : {chemin}'**
  String licenceEditeurEnregistre(String chemin);

  /// No description provided for @licenceBandeauEssai.
  ///
  /// In fr, this message translates to:
  /// **'Essai : {n} jour(s) restant(s)'**
  String licenceBandeauEssai(int n);

  /// No description provided for @licenceBandeauAlerte.
  ///
  /// In fr, this message translates to:
  /// **'Licence : {n} jour(s) restant(s)'**
  String licenceBandeauAlerte(int n);

  /// No description provided for @licenceBandeauGrace.
  ///
  /// In fr, this message translates to:
  /// **'Licence expirée : lecture seule dans {n} jour(s)'**
  String licenceBandeauGrace(int n);

  /// No description provided for @licenceBandeauExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Licence expirée : lecture seule'**
  String get licenceBandeauExpiree;

  /// No description provided for @licenceRenouveler.
  ///
  /// In fr, this message translates to:
  /// **'Renouveler'**
  String get licenceRenouveler;

  /// No description provided for @licenceBloque.
  ///
  /// In fr, this message translates to:
  /// **'Licence expirée : création bloquée (Paramètres → Licence).'**
  String get licenceBloque;

  /// No description provided for @demoGrande.
  ///
  /// In fr, this message translates to:
  /// **'Grande démo (test de charge)'**
  String get demoGrande;

  /// No description provided for @demoGrandeAide.
  ///
  /// In fr, this message translates to:
  /// **'32 machines, 40 ouvriers, 520 commandes sur 2 mois : toutes les étapes remplies jusqu\'à l\'archive, machines en marche maintenant. Environ 30 secondes à 2 minutes.'**
  String get demoGrandeAide;

  /// No description provided for @demoGrandeCharger.
  ///
  /// In fr, this message translates to:
  /// **'Charger la grande démo'**
  String get demoGrandeCharger;

  /// No description provided for @demoGrandeProgression.
  ///
  /// In fr, this message translates to:
  /// **'Simulation de l\'atelier : jour {fait} sur {total}'**
  String demoGrandeProgression(int fait, int total);

  /// No description provided for @demoGrandeChargee.
  ///
  /// In fr, this message translates to:
  /// **'Grande démo chargée. Tous les comptes : mot de passe demo1234 sur PC, PIN 1111 sur téléphone. Bureau : {comptes}.'**
  String demoGrandeChargee(String comptes);

  /// No description provided for @factureTitre.
  ///
  /// In fr, this message translates to:
  /// **'Facture'**
  String get factureTitre;

  /// No description provided for @dateLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Date de livraison'**
  String get dateLivraison;

  /// No description provided for @tva.
  ///
  /// In fr, this message translates to:
  /// **'TVA'**
  String get tva;

  /// No description provided for @totalTtc.
  ///
  /// In fr, this message translates to:
  /// **'Total TTC'**
  String get totalTtc;

  /// No description provided for @netAPayer.
  ///
  /// In fr, this message translates to:
  /// **'Net à payer'**
  String get netAPayer;

  /// No description provided for @erreurMontant.
  ///
  /// In fr, this message translates to:
  /// **'Montant invalide.'**
  String get erreurMontant;

  /// No description provided for @erreurDepasseReste.
  ///
  /// In fr, this message translates to:
  /// **'Le montant dépasse le reste à payer de ce BL.'**
  String get erreurDepasseReste;

  /// No description provided for @erreurBlAnnule.
  ///
  /// In fr, this message translates to:
  /// **'Ce BL est annulé.'**
  String get erreurBlAnnule;

  /// No description provided for @erreurFactureServeur.
  ///
  /// In fr, this message translates to:
  /// **'La facture est numérotée par le Serveur : créez-la sur le PC Serveur.'**
  String get erreurFactureServeur;

  /// No description provided for @erreurBlSansPrix.
  ///
  /// In fr, this message translates to:
  /// **'Ce BL n\'a pas de prix : fixez les prix à la Tarification.'**
  String get erreurBlSansPrix;

  /// No description provided for @modeEspeces.
  ///
  /// In fr, this message translates to:
  /// **'Espèces'**
  String get modeEspeces;

  /// No description provided for @modeCcp.
  ///
  /// In fr, this message translates to:
  /// **'CCP'**
  String get modeCcp;

  /// No description provided for @modeCheque.
  ///
  /// In fr, this message translates to:
  /// **'Chèque'**
  String get modeCheque;

  /// No description provided for @modeVirement.
  ///
  /// In fr, this message translates to:
  /// **'Virement'**
  String get modeVirement;

  /// No description provided for @modeBaridiMob.
  ///
  /// In fr, this message translates to:
  /// **'BaridiMob'**
  String get modeBaridiMob;

  /// No description provided for @piecesSoldeesAArchiver.
  ///
  /// In fr, this message translates to:
  /// **'{n} pièce(s) déjà payée(s) en attente d\'archivage'**
  String piecesSoldeesAArchiver(int n);

  /// No description provided for @archiver.
  ///
  /// In fr, this message translates to:
  /// **'Archiver'**
  String get archiver;

  /// No description provided for @resteAEncaisserTotal.
  ///
  /// In fr, this message translates to:
  /// **'Reste à encaisser : {montant} ({n} BL)'**
  String resteAEncaisserTotal(String montant, int n);

  /// No description provided for @aPayerTtc.
  ///
  /// In fr, this message translates to:
  /// **'À payer (TTC)'**
  String get aPayerTtc;

  /// No description provided for @dejaPaye.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get dejaPaye;

  /// No description provided for @reste.
  ///
  /// In fr, this message translates to:
  /// **'Reste'**
  String get reste;

  /// No description provided for @annulerPaiement.
  ///
  /// In fr, this message translates to:
  /// **'Annuler ce paiement'**
  String get annulerPaiement;

  /// No description provided for @encaisser.
  ///
  /// In fr, this message translates to:
  /// **'Encaisser'**
  String get encaisser;

  /// No description provided for @paiementPartielAide.
  ///
  /// In fr, this message translates to:
  /// **'Paiement partiel possible : le reste reste à encaisser.'**
  String get paiementPartielAide;

  /// No description provided for @modePaiement.
  ///
  /// In fr, this message translates to:
  /// **'Mode de paiement'**
  String get modePaiement;

  /// No description provided for @notePaiement.
  ///
  /// In fr, this message translates to:
  /// **'N° de chèque, référence…'**
  String get notePaiement;

  /// No description provided for @paiementEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Paiement de {montant} enregistré'**
  String paiementEnregistre(String montant);

  /// No description provided for @factureParametres.
  ///
  /// In fr, this message translates to:
  /// **'Facture'**
  String get factureParametres;

  /// No description provided for @tvaPct.
  ///
  /// In fr, this message translates to:
  /// **'Taux de TVA'**
  String get tvaPct;

  /// No description provided for @tvaPctAide.
  ///
  /// In fr, this message translates to:
  /// **'Vide = facture sans TVA. Exemple : 19 (taux normal en Algérie).'**
  String get tvaPctAide;

  /// No description provided for @mentionsFacture.
  ///
  /// In fr, this message translates to:
  /// **'Mentions en bas de facture'**
  String get mentionsFacture;

  /// No description provided for @mentionsFactureAide.
  ///
  /// In fr, this message translates to:
  /// **'Conditions de paiement, pénalités, capital social… (facultatif).'**
  String get mentionsFactureAide;

  /// No description provided for @ficheInconnue.
  ///
  /// In fr, this message translates to:
  /// **'Fiche inconnue sur ce téléphone : attendez la synchronisation puis réessayez.'**
  String get ficheInconnue;

  /// No description provided for @ficheTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Ce travail est déjà terminé.'**
  String get ficheTerminee;

  /// No description provided for @ficheAutreOuvrier.
  ///
  /// In fr, this message translates to:
  /// **'Cette fiche est affectée à {nom}.'**
  String ficheAutreOuvrier(String nom);

  /// No description provided for @qrFicheNonReconnu.
  ///
  /// In fr, this message translates to:
  /// **'Ce QR n\'est pas une fiche suiveuse UsiFlow.'**
  String get qrFicheNonReconnu;

  /// No description provided for @copieExterneTitre.
  ///
  /// In fr, this message translates to:
  /// **'Copie sur clé USB / disque externe'**
  String get copieExterneTitre;

  /// No description provided for @copieExterneAide.
  ///
  /// In fr, this message translates to:
  /// **'Branchez une clé USB ou un disque externe puis choisissez-le : UsiFlow y crée le dossier UsiFlow-Sauvegardes avec une sauvegarde fraîche. Rangez la clé hors de l\'atelier. Rappel après 7 jours sans copie.'**
  String get copieExterneAide;

  /// No description provided for @copierSurCle.
  ///
  /// In fr, this message translates to:
  /// **'Copier sur une clé USB…'**
  String get copierSurCle;

  /// No description provided for @copieExterneFaite.
  ///
  /// In fr, this message translates to:
  /// **'Copie enregistrée : {chemin}'**
  String copieExterneFaite(String chemin);

  /// No description provided for @derniereCopieExterne.
  ///
  /// In fr, this message translates to:
  /// **'Dernière copie externe : {date}'**
  String derniereCopieExterne(String date);

  /// No description provided for @aucuneCopieExterne.
  ///
  /// In fr, this message translates to:
  /// **'Aucune copie externe pour l\'instant.'**
  String get aucuneCopieExterne;

  /// No description provided for @rappelCopieExterne.
  ///
  /// In fr, this message translates to:
  /// **'Copie USB à faire'**
  String get rappelCopieExterne;

  /// No description provided for @rappelCopieExterneAide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune copie sur clé USB depuis 7 jours ou plus : Paramètres → Sauvegarde.'**
  String get rappelCopieExterneAide;

  /// No description provided for @sauvegardePosteAide.
  ///
  /// In fr, this message translates to:
  /// **'Ce poste garde chaque jour une copie de secours de sa base synchronisée, dans le dossier Sauvegardes de ses données. Si le PC Serveur est perdu : installez UsiFlow en mode Serveur sur un autre PC, mettez la dernière copie de ce poste dans son dossier Sauvegardes, puis Restaurer.'**
  String get sauvegardePosteAide;

  /// No description provided for @ongletImpression.
  ///
  /// In fr, this message translates to:
  /// **'Impression'**
  String get ongletImpression;

  /// No description provided for @impressionVoirOnglet.
  ///
  /// In fr, this message translates to:
  /// **'Logo, cachet, mentions, colonnes et mise en page de la facture : Paramètres → Impression.'**
  String get impressionVoirOnglet;

  /// No description provided for @impReinitialiser.
  ///
  /// In fr, this message translates to:
  /// **'Revenir au modèle d\'origine'**
  String get impReinitialiser;

  /// No description provided for @impReinitialiserTitre.
  ///
  /// In fr, this message translates to:
  /// **'Revenir au modèle d\'origine ?'**
  String get impReinitialiserTitre;

  /// No description provided for @impReinitialiserAide.
  ///
  /// In fr, this message translates to:
  /// **'Les réglages de ce document reviennent à la mise en page UsiFlow d\'origine (le logo et le cachet sont gardés). Enregistrez ensuite pour appliquer.'**
  String get impReinitialiserAide;

  /// No description provided for @impLogo.
  ///
  /// In fr, this message translates to:
  /// **'Logo de l\'atelier'**
  String get impLogo;

  /// No description provided for @impCachet.
  ///
  /// In fr, this message translates to:
  /// **'Cachet / signature scannée'**
  String get impCachet;

  /// No description provided for @impImageTropLourde.
  ///
  /// In fr, this message translates to:
  /// **'Image trop lourde : {ko} Ko au maximum. Réduisez-la puis réessayez.'**
  String impImageTropLourde(int ko);

  /// No description provided for @impImageIllisible.
  ///
  /// In fr, this message translates to:
  /// **'Image illisible : choisissez un fichier PNG ou JPEG.'**
  String get impImageIllisible;

  /// No description provided for @impExemple.
  ///
  /// In fr, this message translates to:
  /// **'Exemple d\'impression'**
  String get impExemple;

  /// No description provided for @impImprimerExemple.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer un exemple'**
  String get impImprimerExemple;

  /// No description provided for @impNonEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Modifications non enregistrées'**
  String get impNonEnregistre;

  /// No description provided for @impApercuExemple.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu sur des données d\'exemple (rien n\'est enregistré)'**
  String get impApercuExemple;

  /// No description provided for @impImagesCommunes.
  ///
  /// In fr, this message translates to:
  /// **'Images (pour tous les documents)'**
  String get impImagesCommunes;

  /// No description provided for @impImagesAide.
  ///
  /// In fr, this message translates to:
  /// **'PNG ou JPEG, 400 Ko au maximum. Le cachet s\'imprime sous « Signature de l\'atelier ».'**
  String get impImagesAide;

  /// No description provided for @impChoisirImage.
  ///
  /// In fr, this message translates to:
  /// **'Choisir…'**
  String get impChoisirImage;

  /// No description provided for @impRetirerImage.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get impRetirerImage;

  /// No description provided for @impApparence.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get impApparence;

  /// No description provided for @impCouleur.
  ///
  /// In fr, this message translates to:
  /// **'Couleur'**
  String get impCouleur;

  /// No description provided for @impTaille.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get impTaille;

  /// No description provided for @impTaillePetite.
  ///
  /// In fr, this message translates to:
  /// **'Petite'**
  String get impTaillePetite;

  /// No description provided for @impTailleNormale.
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get impTailleNormale;

  /// No description provided for @impTailleGrande.
  ///
  /// In fr, this message translates to:
  /// **'Grande'**
  String get impTailleGrande;

  /// No description provided for @impAfficherLogo.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le logo'**
  String get impAfficherLogo;

  /// No description provided for @impPositionDebut.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get impPositionDebut;

  /// No description provided for @impPositionCentre.
  ///
  /// In fr, this message translates to:
  /// **'Centre'**
  String get impPositionCentre;

  /// No description provided for @impPositionFin.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get impPositionFin;

  /// No description provided for @impHauteurLogo.
  ///
  /// In fr, this message translates to:
  /// **'Taille du logo'**
  String get impHauteurLogo;

  /// No description provided for @impPapier.
  ///
  /// In fr, this message translates to:
  /// **'Papier'**
  String get impPapier;

  /// No description provided for @impMarges.
  ///
  /// In fr, this message translates to:
  /// **'Marges'**
  String get impMarges;

  /// No description provided for @impLangue.
  ///
  /// In fr, this message translates to:
  /// **'Langue du document'**
  String get impLangue;

  /// No description provided for @impLangueAide.
  ///
  /// In fr, this message translates to:
  /// **'« Langue de l\'utilisateur » : celle de la personne qui imprime.'**
  String get impLangueAide;

  /// No description provided for @impLangueUtilisateur.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l\'utilisateur'**
  String get impLangueUtilisateur;

  /// No description provided for @impTextes.
  ///
  /// In fr, this message translates to:
  /// **'Textes'**
  String get impTextes;

  /// No description provided for @impTitre.
  ///
  /// In fr, this message translates to:
  /// **'Titre du document'**
  String get impTitre;

  /// No description provided for @impTitreAide.
  ///
  /// In fr, this message translates to:
  /// **'Vide = « {nom} ».'**
  String impTitreAide(String nom);

  /// No description provided for @impTexteEntete.
  ///
  /// In fr, this message translates to:
  /// **'Texte sous le nom de l\'atelier'**
  String get impTexteEntete;

  /// No description provided for @impTexteEnteteAide.
  ///
  /// In fr, this message translates to:
  /// **'Ex. activité, slogan, agrément.'**
  String get impTexteEnteteAide;

  /// No description provided for @impPiedPage.
  ///
  /// In fr, this message translates to:
  /// **'Pied de page'**
  String get impPiedPage;

  /// No description provided for @impPiedPageAide.
  ///
  /// In fr, this message translates to:
  /// **'Imprimé en bas de chaque page.'**
  String get impPiedPageAide;

  /// No description provided for @impMentions.
  ///
  /// In fr, this message translates to:
  /// **'Mentions'**
  String get impMentions;

  /// No description provided for @impMentionsAide.
  ///
  /// In fr, this message translates to:
  /// **'Imprimées après le tableau (conditions, garantie…).'**
  String get impMentionsAide;

  /// No description provided for @impContenu.
  ///
  /// In fr, this message translates to:
  /// **'Contenu'**
  String get impContenu;

  /// No description provided for @impCoordonnees.
  ///
  /// In fr, this message translates to:
  /// **'Adresse, téléphone et e-mail de l\'atelier'**
  String get impCoordonnees;

  /// No description provided for @impFiscal.
  ///
  /// In fr, this message translates to:
  /// **'NIF, NIS, RC, AI de l\'atelier'**
  String get impFiscal;

  /// No description provided for @impRib.
  ///
  /// In fr, this message translates to:
  /// **'RIB'**
  String get impRib;

  /// No description provided for @impMontantLettres.
  ///
  /// In fr, this message translates to:
  /// **'Montant en lettres'**
  String get impMontantLettres;

  /// No description provided for @impSignatures.
  ///
  /// In fr, this message translates to:
  /// **'Zone des signatures'**
  String get impSignatures;

  /// No description provided for @impAfficherCachet.
  ///
  /// In fr, this message translates to:
  /// **'Cachet sous la signature de l\'atelier'**
  String get impAfficherCachet;

  /// No description provided for @impNumeroPage.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de page'**
  String get impNumeroPage;

  /// No description provided for @impQr.
  ///
  /// In fr, this message translates to:
  /// **'Code QR (scan sur le téléphone)'**
  String get impQr;

  /// No description provided for @impLegendeMotifs.
  ///
  /// In fr, this message translates to:
  /// **'Légende des codes de motif'**
  String get impLegendeMotifs;

  /// No description provided for @impLignesFiche.
  ///
  /// In fr, this message translates to:
  /// **'Lignes à remplir'**
  String get impLignesFiche;

  /// No description provided for @impColonnes.
  ///
  /// In fr, this message translates to:
  /// **'Colonnes du tableau'**
  String get impColonnes;

  /// No description provided for @impColonnesAide.
  ///
  /// In fr, this message translates to:
  /// **'Glissez ⠿ pour changer l\'ordre, décochez pour masquer, écrivez un autre titre si besoin. Les colonnes grisées sont obligatoires.'**
  String get impColonnesAide;

  /// No description provided for @impTitreColonne.
  ///
  /// In fr, this message translates to:
  /// **'Titre personnalisé (vide = standard)'**
  String get impTitreColonne;

  /// No description provided for @demoGrandeRemplacer.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer par la grande démo'**
  String get demoGrandeRemplacer;

  /// No description provided for @autresMachines.
  ///
  /// In fr, this message translates to:
  /// **'Autres machines ({n})'**
  String autresMachines(int n);

  /// No description provided for @operationNumero.
  ///
  /// In fr, this message translates to:
  /// **'Op. {n}/{total} · {nom}'**
  String operationNumero(int n, int total, String nom);

  /// No description provided for @operationsSuivantesAide.
  ///
  /// In fr, this message translates to:
  /// **'L’opération suivante s’affecte dès que celle-ci a toute sa quantité sur des machines : elle peut tourner en même temps (chaque pièce finie passe à la machine suivante).'**
  String get operationsSuivantesAide;

  /// No description provided for @decisionRetouche.
  ///
  /// In fr, this message translates to:
  /// **'Retouche'**
  String get decisionRetouche;

  /// No description provided for @decisionRebut.
  ///
  /// In fr, this message translates to:
  /// **'Rebut'**
  String get decisionRebut;

  /// No description provided for @rejetRetoucheAide.
  ///
  /// In fr, this message translates to:
  /// **'{ok} acceptée(s) continuent ; {n} retourne(nt) en Fabrication pour retouche (visible dans Notifications). Les acceptées peuvent déjà être livrées.'**
  String rejetRetoucheAide(int n, int ok);

  /// No description provided for @rejetRebutAide.
  ///
  /// In fr, this message translates to:
  /// **'{ok} acceptée(s) continuent ; {n} mise(s) au rebut, pas refaite(s). La pièce avance quand acceptées + rebut = quantité.'**
  String rejetRebutAide(int n, int ok);

  /// No description provided for @controleRebut.
  ///
  /// In fr, this message translates to:
  /// **'{n} au rebut, les bonnes continuent'**
  String controleRebut(int n);

  /// No description provided for @aRetoucherSur.
  ///
  /// In fr, this message translates to:
  /// **'{n} à retoucher (sur {total})'**
  String aRetoucherSur(int n, int total);

  /// No description provided for @erreurQuantiteFaite.
  ///
  /// In fr, this message translates to:
  /// **'Quantité faite trop grande : au maximum {max} pour ce travail.'**
  String erreurQuantiteFaite(int max);

  /// No description provided for @fermer.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get fermer;

  /// No description provided for @enregistrerPdf.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer en PDF'**
  String get enregistrerPdf;

  /// No description provided for @pdfEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'PDF enregistré.'**
  String get pdfEnregistre;

  /// No description provided for @droitTimbre.
  ///
  /// In fr, this message translates to:
  /// **'Droit de timbre'**
  String get droitTimbre;

  /// No description provided for @totalAvecTimbre.
  ///
  /// In fr, this message translates to:
  /// **'Total à payer (espèces)'**
  String get totalAvecTimbre;

  /// No description provided for @timbreTitre.
  ///
  /// In fr, this message translates to:
  /// **'Droit de timbre (paiement en espèces)'**
  String get timbreTitre;

  /// No description provided for @timbrePct.
  ///
  /// In fr, this message translates to:
  /// **'Taux'**
  String get timbrePct;

  /// No description provided for @timbreMin.
  ///
  /// In fr, this message translates to:
  /// **'Minimum'**
  String get timbreMin;

  /// No description provided for @timbreMax.
  ///
  /// In fr, this message translates to:
  /// **'Maximum'**
  String get timbreMax;

  /// No description provided for @timbreAide.
  ///
  /// In fr, this message translates to:
  /// **'À régler selon la loi de finances en vigueur (vide = pas de timbre). Ajouté sur la facture quand le BL est payé en espèces : timbre = TTC × taux / 100, borné par le minimum et le maximum, arrondi au dinar.'**
  String get timbreAide;

  /// No description provided for @impInfosManquantes.
  ///
  /// In fr, this message translates to:
  /// **'À compléter dans Paramètres → Entreprise pour des documents officiels : {liste}.'**
  String impInfosManquantes(String liste);

  /// No description provided for @impTvaNonReglee.
  ///
  /// In fr, this message translates to:
  /// **'TVA non réglée : la facture affiche « Net à payer » sans TVA. Réglez le taux dans Paramètres → Entreprise.'**
  String get impTvaNonReglee;

  /// No description provided for @pieceAvanceeVers.
  ///
  /// In fr, this message translates to:
  /// **'{numero} → {etape}'**
  String pieceAvanceeVers(String numero, String etape);

  /// No description provided for @pageEcran.
  ///
  /// In fr, this message translates to:
  /// **'Page {page} / {total}'**
  String pageEcran(int page, int total);

  /// No description provided for @glisserPourRedimensionner.
  ///
  /// In fr, this message translates to:
  /// **'Glisser pour agrandir ou réduire (double-clic : taille d\'origine)'**
  String get glisserPourRedimensionner;

  /// No description provided for @colonnes.
  ///
  /// In fr, this message translates to:
  /// **'Colonnes'**
  String get colonnes;

  /// No description provided for @colonnesMasquees.
  ///
  /// In fr, this message translates to:
  /// **'Colonnes ({n} masquées)'**
  String colonnesMasquees(int n);

  /// No description provided for @disposition.
  ///
  /// In fr, this message translates to:
  /// **'Disposition'**
  String get disposition;

  /// No description provided for @reinitialiserDisposition.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser la disposition'**
  String get reinitialiserDisposition;

  /// No description provided for @dispositionReinitialisee.
  ///
  /// In fr, this message translates to:
  /// **'Disposition d\'origine rétablie'**
  String get dispositionReinitialisee;

  /// No description provided for @replierMenu.
  ///
  /// In fr, this message translates to:
  /// **'Replier le menu'**
  String get replierMenu;

  /// No description provided for @deplierMenu.
  ///
  /// In fr, this message translates to:
  /// **'Déplier le menu'**
  String get deplierMenu;

  /// No description provided for @groupeGeneral.
  ///
  /// In fr, this message translates to:
  /// **'Général'**
  String get groupeGeneral;

  /// No description provided for @groupeBureau.
  ///
  /// In fr, this message translates to:
  /// **'Bureau'**
  String get groupeBureau;

  /// No description provided for @groupePreparation.
  ///
  /// In fr, this message translates to:
  /// **'Préparation'**
  String get groupePreparation;

  /// No description provided for @groupeProduction.
  ///
  /// In fr, this message translates to:
  /// **'Production'**
  String get groupeProduction;

  /// No description provided for @groupeCloture.
  ///
  /// In fr, this message translates to:
  /// **'Clôture'**
  String get groupeCloture;

  /// No description provided for @fournisseursConnus.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseurs déjà utilisés'**
  String get fournisseursConnus;

  /// No description provided for @quantiteProposee.
  ///
  /// In fr, this message translates to:
  /// **'Proposé : {calcul}'**
  String quantiteProposee(String calcul);

  /// No description provided for @utiliser.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get utiliser;

  /// No description provided for @precedent.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get precedent;

  /// No description provided for @suivant.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get suivant;

  /// No description provided for @afficherMotDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Afficher / masquer le mot de passe'**
  String get afficherMotDePasse;

  /// No description provided for @ouvrirMenu.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le menu'**
  String get ouvrirMenu;

  /// No description provided for @moinsUn.
  ///
  /// In fr, this message translates to:
  /// **'Moins 1'**
  String get moinsUn;

  /// No description provided for @plusUn.
  ///
  /// In fr, this message translates to:
  /// **'Plus 1'**
  String get plusUn;

  /// No description provided for @choisirMachineDabord.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez d’abord une machine : ses ouvriers habilités apparaîtront ici.'**
  String get choisirMachineDabord;

  /// No description provided for @rechercherFiche.
  ///
  /// In fr, this message translates to:
  /// **'N°, pièce, machine, ouvrier…'**
  String get rechercherFiche;

  /// No description provided for @resteAAffecter.
  ///
  /// In fr, this message translates to:
  /// **'Reste {reste} / {total} sans machine'**
  String resteAAffecter(int reste, int total);

  /// No description provided for @dejaSurMachines.
  ///
  /// In fr, this message translates to:
  /// **'Déjà sur {n} machine(s)'**
  String dejaSurMachines(int n);

  /// No description provided for @partagerAutreMachine.
  ///
  /// In fr, this message translates to:
  /// **'Partager : + une autre machine'**
  String get partagerAutreMachine;

  /// No description provided for @partagerAide.
  ///
  /// In fr, this message translates to:
  /// **'Même opération sur plusieurs machines en même temps : choisissez machine, ouvrier et quantité, puis « + une autre machine ».'**
  String get partagerAide;

  /// No description provided for @partagerEgal.
  ///
  /// In fr, this message translates to:
  /// **'Partager également'**
  String get partagerEgal;

  /// No description provided for @totalPartage.
  ///
  /// In fr, this message translates to:
  /// **'Total : {total} / {reste}'**
  String totalPartage(int total, int reste);

  /// No description provided for @resteEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'{n} resteront dans « À affecter »'**
  String resteEnAttente(int n);

  /// No description provided for @retirerLigne.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette ligne'**
  String get retirerLigne;

  /// No description provided for @erreurDejaAffectee.
  ///
  /// In fr, this message translates to:
  /// **'Toute la quantité a déjà une machine.'**
  String get erreurDejaAffectee;

  /// No description provided for @erreurQuantiteSansMachine.
  ///
  /// In fr, this message translates to:
  /// **'Quantité trop grande : plus que ce qui reste sans machine.'**
  String get erreurQuantiteSansMachine;

  /// No description provided for @erreurMachineEnDouble.
  ///
  /// In fr, this message translates to:
  /// **'La même machine est choisie deux fois.'**
  String get erreurMachineEnDouble;

  /// No description provided for @erreurProvenance.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la quantité prise du stock et/ou achetée.'**
  String get erreurProvenance;

  /// No description provided for @matierePrete.
  ///
  /// In fr, this message translates to:
  /// **'Matière prête'**
  String get matierePrete;

  /// No description provided for @provenanceMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Provenance de la matière'**
  String get provenanceMatiere;

  /// No description provided for @provenanceAchat.
  ///
  /// In fr, this message translates to:
  /// **'Achetée'**
  String get provenanceAchat;

  /// No description provided for @provenanceStock.
  ///
  /// In fr, this message translates to:
  /// **'Du stock'**
  String get provenanceStock;

  /// No description provided for @provenanceLesDeux.
  ///
  /// In fr, this message translates to:
  /// **'Stock + achat'**
  String get provenanceLesDeux;

  /// No description provided for @quantiteStock.
  ///
  /// In fr, this message translates to:
  /// **'Quantité prise du stock'**
  String get quantiteStock;

  /// No description provided for @valeurStock.
  ///
  /// In fr, this message translates to:
  /// **'Valeur du stock utilisé'**
  String get valeurStock;

  /// No description provided for @valeurStockAide.
  ///
  /// In fr, this message translates to:
  /// **'Optionnel. Compte dans le coût matière de la pièce.'**
  String get valeurStockAide;

  /// No description provided for @resteAAcheter.
  ///
  /// In fr, this message translates to:
  /// **'Reste à acheter : {calcul}'**
  String resteAAcheter(String calcul);

  /// No description provided for @achatDetailStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock : {q}'**
  String achatDetailStock(String q);

  /// No description provided for @achatDetailAchat.
  ///
  /// In fr, this message translates to:
  /// **'Acheté : {q}'**
  String achatDetailAchat(String q);

  /// No description provided for @unite.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get unite;

  /// No description provided for @erreurStockInsuffisant.
  ///
  /// In fr, this message translates to:
  /// **'Pas assez en stock pour cette quantité.'**
  String get erreurStockInsuffisant;

  /// No description provided for @erreurOperationPrecedente.
  ///
  /// In fr, this message translates to:
  /// **'L’opération précédente n’a pas encore toute sa quantité sur des machines.'**
  String get erreurOperationPrecedente;

  /// No description provided for @erreurStockDimension.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez la dimension (ex. Ø50, Plat 40×10).'**
  String get erreurStockDimension;

  /// No description provided for @erreurStockDoublon.
  ///
  /// In fr, this message translates to:
  /// **'Cet article existe déjà : ajoutez la quantité avec « Entrée ».'**
  String get erreurStockDoublon;

  /// No description provided for @erreurStockInactif.
  ///
  /// In fr, this message translates to:
  /// **'Article désactivé.'**
  String get erreurStockInactif;

  /// No description provided for @navStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock'**
  String get navStock;

  /// No description provided for @sousTitreStock.
  ///
  /// In fr, this message translates to:
  /// **'Matière en magasin : stock de départ, restes et chutes des commandes'**
  String get sousTitreStock;

  /// No description provided for @visiteStock.
  ///
  /// In fr, this message translates to:
  /// **'Un article = une matière à une dimension (C45 · Ø50). La quantité = somme des entrées et sorties.\n« Entrée » : stock de départ, reste d’une commande précédente, achat pour le stock.\nAux Achats, « Du stock » fait sortir la matière de la pièce ; un retour arrière la remet.\n« Inventaire » : saisissez ce que vous comptez, l’écart est enregistré.'**
  String get visiteStock;

  /// No description provided for @aucunArticleStock.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article en stock. Ajoutez votre matière : barres, restes des commandes précédentes, chutes.'**
  String get aucunArticleStock;

  /// No description provided for @nouvelArticle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel article'**
  String get nouvelArticle;

  /// No description provided for @modifierArticle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’article'**
  String get modifierArticle;

  /// No description provided for @dimension.
  ///
  /// In fr, this message translates to:
  /// **'Dimension'**
  String get dimension;

  /// No description provided for @dimensionAide.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Ø50, Plat 40×10, Tube 60×5, Tôle ép. 10'**
  String get dimensionAide;

  /// No description provided for @emplacement.
  ///
  /// In fr, this message translates to:
  /// **'Emplacement'**
  String get emplacement;

  /// No description provided for @disponible.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get disponible;

  /// No description provided for @stockEntree.
  ///
  /// In fr, this message translates to:
  /// **'Entrée'**
  String get stockEntree;

  /// No description provided for @stockSortie.
  ///
  /// In fr, this message translates to:
  /// **'Sortie'**
  String get stockSortie;

  /// No description provided for @stockInventaire.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire'**
  String get stockInventaire;

  /// No description provided for @stockMouvements.
  ///
  /// In fr, this message translates to:
  /// **'Mouvements'**
  String get stockMouvements;

  /// No description provided for @quantiteComptee.
  ///
  /// In fr, this message translates to:
  /// **'Quantité comptée'**
  String get quantiteComptee;

  /// No description provided for @ecartInventaire.
  ///
  /// In fr, this message translates to:
  /// **'Écart enregistré : {ecart}'**
  String ecartInventaire(String ecart);

  /// No description provided for @aucunEcart.
  ///
  /// In fr, this message translates to:
  /// **'Aucun écart : rien à corriger.'**
  String get aucunEcart;

  /// No description provided for @origine.
  ///
  /// In fr, this message translates to:
  /// **'Origine'**
  String get origine;

  /// No description provided for @origineInitial.
  ///
  /// In fr, this message translates to:
  /// **'Stock de départ'**
  String get origineInitial;

  /// No description provided for @origineReste.
  ///
  /// In fr, this message translates to:
  /// **'Reste / chute d’une commande'**
  String get origineReste;

  /// No description provided for @origineAchat.
  ///
  /// In fr, this message translates to:
  /// **'Acheté pour le stock'**
  String get origineAchat;

  /// No description provided for @originePiece.
  ///
  /// In fr, this message translates to:
  /// **'Sortie pour une pièce'**
  String get originePiece;

  /// No description provided for @origineInventaire.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire'**
  String get origineInventaire;

  /// No description provided for @origineAnnulation.
  ///
  /// In fr, this message translates to:
  /// **'Retour (annulation)'**
  String get origineAnnulation;

  /// No description provided for @origineManuel.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get origineManuel;

  /// No description provided for @afficherInactifs.
  ///
  /// In fr, this message translates to:
  /// **'Afficher les articles désactivés'**
  String get afficherInactifs;

  /// No description provided for @rechercherStock.
  ///
  /// In fr, this message translates to:
  /// **'Matière, taille, lieu…'**
  String get rechercherStock;

  /// No description provided for @articleStock.
  ///
  /// In fr, this message translates to:
  /// **'Article du magasin'**
  String get articleStock;

  /// No description provided for @articleNonSuivi.
  ///
  /// In fr, this message translates to:
  /// **'Non suivi au magasin'**
  String get articleNonSuivi;

  /// No description provided for @disponibleStock.
  ///
  /// In fr, this message translates to:
  /// **'Disponible : {q}'**
  String disponibleStock(String q);

  /// No description provided for @mettreResteEnStock.
  ///
  /// In fr, this message translates to:
  /// **'Reste → stock'**
  String get mettreResteEnStock;

  /// No description provided for @resteDeLaPiece.
  ///
  /// In fr, this message translates to:
  /// **'Reste de {numero}'**
  String resteDeLaPiece(String numero);

  /// No description provided for @articleExistantOuNouveau.
  ///
  /// In fr, this message translates to:
  /// **'Article (ou créez-en un dans l’écran Stock)'**
  String get articleExistantOuNouveau;

  /// No description provided for @enFluxPretes.
  ///
  /// In fr, this message translates to:
  /// **'En flux : {n} / {total} prêtes ({op})'**
  String enFluxPretes(int n, int total, String op);

  /// No description provided for @enFluxAide.
  ///
  /// In fr, this message translates to:
  /// **'Cette opération peut commencer pendant que la précédente continue : chaque pièce finie passe ici.'**
  String get enFluxAide;

  /// No description provided for @pretesSuivanteBouton.
  ///
  /// In fr, this message translates to:
  /// **'Pièces prêtes pour l’op. suivante'**
  String get pretesSuivanteBouton;

  /// No description provided for @combienPretes.
  ///
  /// In fr, this message translates to:
  /// **'Combien de pièces faites jusqu’ici (prêtes pour l’opération suivante) ?'**
  String get combienPretes;

  /// No description provided for @pretesSignalees.
  ///
  /// In fr, this message translates to:
  /// **'{n} prêtes pour la suite'**
  String pretesSignalees(int n);

  /// No description provided for @pretesEnvoyees.
  ///
  /// In fr, this message translates to:
  /// **'Signalé : la machine suivante voit ces pièces.'**
  String get pretesEnvoyees;

  /// No description provided for @actionPretesSuivante.
  ///
  /// In fr, this message translates to:
  /// **'Pièces prêtes pour l’opération suivante'**
  String get actionPretesSuivante;

  /// No description provided for @actionStockEntree.
  ///
  /// In fr, this message translates to:
  /// **'Entrée en stock'**
  String get actionStockEntree;

  /// No description provided for @actionStockSortie.
  ///
  /// In fr, this message translates to:
  /// **'Sortie de stock'**
  String get actionStockSortie;

  /// No description provided for @motifAttenteIngenieur.
  ///
  /// In fr, this message translates to:
  /// **'Attente ingénieur (problème signalé)'**
  String get motifAttenteIngenieur;

  /// No description provided for @erreurPremiereNonValidee.
  ///
  /// In fr, this message translates to:
  /// **'Faites d’abord contrôler la 1ère pièce.'**
  String get erreurPremiereNonValidee;

  /// No description provided for @erreurPremiereEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce au contrôle : attendez la réponse.'**
  String get erreurPremiereEnAttente;

  /// No description provided for @erreurHorodatage.
  ///
  /// In fr, this message translates to:
  /// **'Heure impossible (dans le futur, ou avant le pointage précédent).'**
  String get erreurHorodatage;

  /// No description provided for @erreurDejaControlee.
  ///
  /// In fr, this message translates to:
  /// **'Le contrôle a déjà décidé : demandez au responsable (retour arrière).'**
  String get erreurDejaControlee;

  /// No description provided for @erreurControleNonTermine.
  ///
  /// In fr, this message translates to:
  /// **'Contrôlez d’abord la pièce (page Contrôle).'**
  String get erreurControleNonTermine;

  /// No description provided for @erreurLivraisonNonTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Livrez d’abord la pièce : créez son BL (page Livraison & paiement).'**
  String get erreurLivraisonNonTerminee;

  /// No description provided for @erreurPaiementNonTermine.
  ///
  /// In fr, this message translates to:
  /// **'Encaissez d’abord le BL (page Livraison & paiement).'**
  String get erreurPaiementNonTermine;

  /// No description provided for @erreurMachineIdentique.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une autre machine ou un autre ouvrier.'**
  String get erreurMachineIdentique;

  /// No description provided for @erreurAccordObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez qui a accepté la dérogation chez le client.'**
  String get erreurAccordObligatoire;

  /// No description provided for @reglageBouton.
  ///
  /// In fr, this message translates to:
  /// **'RÉGLAGE'**
  String get reglageBouton;

  /// No description provided for @reglageAide.
  ///
  /// In fr, this message translates to:
  /// **'Mise en route (montage, outils, programme) : temps compté à part.'**
  String get reglageAide;

  /// No description provided for @enReglage.
  ///
  /// In fr, this message translates to:
  /// **'Réglage en cours'**
  String get enReglage;

  /// No description provided for @debutSerieBouton.
  ///
  /// In fr, this message translates to:
  /// **'DÉBUT SÉRIE'**
  String get debutSerieBouton;

  /// No description provided for @jaiOublieDebut.
  ///
  /// In fr, this message translates to:
  /// **'J’ai oublié DÉBUT : j’ai commencé à…'**
  String get jaiOublieDebut;

  /// No description provided for @heureDeclaree.
  ///
  /// In fr, this message translates to:
  /// **'Heure déclarée : le responsable la vérifiera.'**
  String get heureDeclaree;

  /// No description provided for @premierePreteBouton.
  ///
  /// In fr, this message translates to:
  /// **'1ÈRE PIÈCE PRÊTE'**
  String get premierePreteBouton;

  /// No description provided for @premiereAFaireTexte.
  ///
  /// In fr, this message translates to:
  /// **'Faites la 1ère pièce, puis envoyez-la au contrôle avant la série.'**
  String get premiereAFaireTexte;

  /// No description provided for @premiereAttenteTexte.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce au contrôle : attendez la réponse.'**
  String get premiereAttenteTexte;

  /// No description provided for @premiereRefuseeTexte.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce refusée : corrigez, puis renvoyez une 1ère pièce.'**
  String get premiereRefuseeTexte;

  /// No description provided for @premiereEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce envoyée au contrôle.'**
  String get premiereEnvoyee;

  /// No description provided for @piecesBonnes.
  ///
  /// In fr, this message translates to:
  /// **'Pièces bonnes'**
  String get piecesBonnes;

  /// No description provided for @piecesRatees.
  ///
  /// In fr, this message translates to:
  /// **'Pièces ratées'**
  String get piecesRatees;

  /// No description provided for @motifRebutLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi ? (outil cassé, erreur de réglage…)'**
  String get motifRebutLabel;

  /// No description provided for @signalerProbleme.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get signalerProbleme;

  /// No description provided for @problemeAide.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez le problème : le bureau le reçoit, et la machine passe en attente.'**
  String get problemeAide;

  /// No description provided for @problemeEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Problème envoyé au bureau.'**
  String get problemeEnvoye;

  /// No description provided for @finParErreur.
  ///
  /// In fr, this message translates to:
  /// **'FIN par erreur ? Reprendre'**
  String get finParErreur;

  /// No description provided for @finAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'FIN annulée : le travail reprend.'**
  String get finAnnulee;

  /// No description provided for @dernierTravailTermine.
  ///
  /// In fr, this message translates to:
  /// **'Dernier travail terminé'**
  String get dernierTravailTermine;

  /// No description provided for @releveTitre.
  ///
  /// In fr, this message translates to:
  /// **'Relève : machines de mes collègues'**
  String get releveTitre;

  /// No description provided for @prendreReleve.
  ///
  /// In fr, this message translates to:
  /// **'Prendre la relève'**
  String get prendreReleve;

  /// No description provided for @releveCombien.
  ///
  /// In fr, this message translates to:
  /// **'Combien de pièces l’équipe précédente a-t-elle faites ?'**
  String get releveCombien;

  /// No description provided for @relevePrise.
  ///
  /// In fr, this message translates to:
  /// **'Relève prise : le travail continue à votre nom.'**
  String get relevePrise;

  /// No description provided for @jaiVu.
  ///
  /// In fr, this message translates to:
  /// **'J’ai vu'**
  String get jaiVu;

  /// No description provided for @notifReponse.
  ///
  /// In fr, this message translates to:
  /// **'Réponse du bureau'**
  String get notifReponse;

  /// No description provided for @notifPlanModifie.
  ///
  /// In fr, this message translates to:
  /// **'Plan modifié'**
  String get notifPlanModifie;

  /// No description provided for @notifRetrait.
  ///
  /// In fr, this message translates to:
  /// **'Pièce retirée de votre file'**
  String get notifRetrait;

  /// No description provided for @notifTransfert.
  ///
  /// In fr, this message translates to:
  /// **'Travail transféré'**
  String get notifTransfert;

  /// No description provided for @notifInterruption.
  ///
  /// In fr, this message translates to:
  /// **'Travail interrompu pour une urgence'**
  String get notifInterruption;

  /// No description provided for @notifPremiere.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce à contrôler'**
  String get notifPremiere;

  /// No description provided for @notifPremiereValidee.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce validée : continuez la série'**
  String get notifPremiereValidee;

  /// No description provided for @notifPremiereRefusee.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce refusée'**
  String get notifPremiereRefusee;

  /// No description provided for @notifProbleme.
  ///
  /// In fr, this message translates to:
  /// **'Problème signalé'**
  String get notifProbleme;

  /// No description provided for @notifRebutMachine.
  ///
  /// In fr, this message translates to:
  /// **'Pièces ratées à la machine (matière à prévoir)'**
  String get notifRebutMachine;

  /// No description provided for @notifConflitSynchro.
  ///
  /// In fr, this message translates to:
  /// **'Conflit entre appareils (hors ligne)'**
  String get notifConflitSynchro;

  /// No description provided for @conflitTravailSurRetiree.
  ///
  /// In fr, this message translates to:
  /// **'L’ouvrier a pointé ce travail hors ligne alors que le bureau l’avait retiré. Son temps est gardé : vérifiez si une autre affectation fait maintenant les mêmes pièces en double.'**
  String get conflitTravailSurRetiree;

  /// No description provided for @conflitFinAnnuleeRefusee.
  ///
  /// In fr, this message translates to:
  /// **'« FIN par erreur » faite hors ligne après le contrôle : refusée, la FIN est gardée. Utilisez « Retour arrière » si la pièce doit revenir en fabrication.'**
  String get conflitFinAnnuleeRefusee;

  /// No description provided for @conflitFinDoublon.
  ///
  /// In fr, this message translates to:
  /// **'Deux FIN pour le même travail (téléphone et fiche papier). Celle du téléphone est gardée, l’autre est annulée (visible dans l’historique).'**
  String get conflitFinDoublon;

  /// No description provided for @conflitTropPercu.
  ///
  /// In fr, this message translates to:
  /// **'BL {bl} payé deux fois depuis deux postes hors ligne : {montant} DA en trop, mis au crédit du client.'**
  String conflitTropPercu(String bl, String montant);

  /// No description provided for @horlogeDecalee.
  ///
  /// In fr, this message translates to:
  /// **'Heure de l’appareil décalée de {minutes} min : activez « Heure automatique ».'**
  String horlogeDecalee(int minutes);

  /// No description provided for @codeAnnuleEssais.
  ///
  /// In fr, this message translates to:
  /// **'Code annulé : trop de codes faux reçus. Un appareil inconnu essaie peut-être de se connecter. Affichez un nouveau code.'**
  String get codeAnnuleEssais;

  /// No description provided for @miseAJourRequise.
  ///
  /// In fr, this message translates to:
  /// **'Le PC Serveur et cet appareil n’ont pas la même version d’UsiFlow : mettez à jour les deux. Rien n’est perdu en attendant.'**
  String get miseAJourRequise;

  /// No description provided for @sauvegardeEndommagee.
  ///
  /// In fr, this message translates to:
  /// **'Cette copie est abîmée (coupure pendant l’écriture ?) : choisissez une copie plus ancienne.'**
  String get sauvegardeEndommagee;

  /// No description provided for @conflitDroitsRefuses.
  ///
  /// In fr, this message translates to:
  /// **'Modification refusée par le Serveur : {qui} n’a pas le droit « {quoi} ». Rien n’a été enregistré ; donnez-lui le droit dans Paramètres → Rôles ou refaites-la avec le bon compte.'**
  String conflitDroitsRefuses(String qui, String quoi);

  /// No description provided for @droitPaiement.
  ///
  /// In fr, this message translates to:
  /// **'Encaisser un paiement'**
  String get droitPaiement;

  /// No description provided for @droitPrix.
  ///
  /// In fr, this message translates to:
  /// **'Fixer un prix'**
  String get droitPrix;

  /// No description provided for @droitFacture.
  ///
  /// In fr, this message translates to:
  /// **'Faire une facture'**
  String get droitFacture;

  /// No description provided for @disquePlein.
  ///
  /// In fr, this message translates to:
  /// **'Disque plein : UsiFlow ne peut plus rien enregistrer. Libérez de la place (photos, vidéos, Téléchargements, anciennes copies), puis réessayez. Rien n’est perdu.'**
  String get disquePlein;

  /// No description provided for @disquePleinCourt.
  ///
  /// In fr, this message translates to:
  /// **'Disque plein'**
  String get disquePleinCourt;

  /// No description provided for @sauvegardeEchoueeCourt.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde en panne'**
  String get sauvegardeEchoueeCourt;

  /// No description provided for @sauvegardeEchouee.
  ///
  /// In fr, this message translates to:
  /// **'La dernière sauvegarde automatique a échoué : ouvrez Paramètres → Sauvegarde et vérifiez le dossier et la place libre.'**
  String get sauvegardeEchouee;

  /// No description provided for @erreurDepassePrecedente.
  ///
  /// In fr, this message translates to:
  /// **'Plus de pièces que l’opération précédente n’en a données (faites ou signalées « prêtes »). Vérifiez la quantité, ou demandez au poste précédent de signaler ses pièces prêtes.'**
  String get erreurDepassePrecedente;

  /// No description provided for @depassePrecedenteConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'L’opération précédente n’a pas encore donné autant de pièces. Déclarer quand même ? Le bureau devra vérifier.'**
  String get depassePrecedenteConfirmer;

  /// No description provided for @declarerQuandMeme.
  ///
  /// In fr, this message translates to:
  /// **'Déclarer quand même'**
  String get declarerQuandMeme;

  /// No description provided for @conflitDepassePrecedente.
  ///
  /// In fr, this message translates to:
  /// **'{op} : {n} pièce(s) déclarée(s) de plus que ce que {prec} a donné. La pièce reste en Fabrication : vérifiez dans « Pointages à vérifier » (valider ou corriger la quantité).'**
  String conflitDepassePrecedente(String op, String prec, String n);

  /// No description provided for @corrigerQuantite.
  ///
  /// In fr, this message translates to:
  /// **'Corriger la quantité'**
  String get corrigerQuantite;

  /// No description provided for @excedentFlux.
  ///
  /// In fr, this message translates to:
  /// **'{n} de plus que l’opération précédente'**
  String excedentFlux(int n);

  /// No description provided for @conflitSurplus.
  ///
  /// In fr, this message translates to:
  /// **'{piece} : {n} pièce(s) déclarée(s) en plus des {cible} demandées (un téléphone hors ligne a travaillé sur un travail retiré ou annulé). Rien n\'est compté deux fois : vérifiez la dernière FIN dans « Pointages à vérifier ».'**
  String conflitSurplus(String piece, String n, String cible);

  /// No description provided for @erreurSynchroInterne.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation impossible : erreur sur cet appareil (pas le réseau). Redémarrez l\'application ; si cela continue, appelez le responsable.'**
  String get erreurSynchroInterne;

  /// No description provided for @travailNonEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'{n} action(s) pas encore envoyée(s) au PC depuis {min} min. Ne désinstallez pas l\'application et rapprochez-vous du Wi-Fi de l\'atelier.'**
  String travailNonEnvoye(int n, int min);

  /// No description provided for @appareilPasSynchro.
  ///
  /// In fr, this message translates to:
  /// **'pas synchronisé depuis {h} h : son travail n\'est peut-être pas arrivé'**
  String appareilPasSynchro(int h);

  /// No description provided for @exportExcelEchoueCourt.
  ///
  /// In fr, this message translates to:
  /// **'Excel non exporté'**
  String get exportExcelEchoueCourt;

  /// No description provided for @exportExcelEchoue.
  ///
  /// In fr, this message translates to:
  /// **'L\'export Excel du jour a échoué (dossier introuvable ou clé USB retirée ?). Vérifiez le dossier dans Paramètres → Sauvegarde, puis « Exporter maintenant ».'**
  String get exportExcelEchoue;

  /// No description provided for @erreurMachineAuTravail.
  ///
  /// In fr, this message translates to:
  /// **'Une machine travaille encore sur cette pièce.'**
  String get erreurMachineAuTravail;

  /// No description provided for @machineAuTravailConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Une machine travaille encore sur cette pièce (DÉBUT pointé). Si vous reculez, son travail est retiré de la file et l\'ouvrier est prévenu ; une FIN qui arriverait ensuite sera signalée au bureau. Reculer quand même ?'**
  String get machineAuTravailConfirmer;

  /// No description provided for @reculerQuandMeme.
  ///
  /// In fr, this message translates to:
  /// **'Reculer quand même'**
  String get reculerQuandMeme;

  /// No description provided for @matiereRevientAuStock.
  ///
  /// In fr, this message translates to:
  /// **'De la matière a été prise du magasin pour cette pièce. Revient-elle au stock, ou est-elle déjà coupée / usinée ?'**
  String get matiereRevientAuStock;

  /// No description provided for @matiereRemiseAuStock.
  ///
  /// In fr, this message translates to:
  /// **'Elle revient au stock'**
  String get matiereRemiseAuStock;

  /// No description provided for @matiereDejaUtilisee.
  ///
  /// In fr, this message translates to:
  /// **'Déjà coupée / utilisée'**
  String get matiereDejaUtilisee;

  /// No description provided for @synchroEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Réception des données… {n} lignes'**
  String synchroEnCours(int n);

  /// No description provided for @notifCommandeModifiee.
  ///
  /// In fr, this message translates to:
  /// **'Commande modifiée'**
  String get notifCommandeModifiee;

  /// No description provided for @interrompreUrgence.
  ///
  /// In fr, this message translates to:
  /// **'Interrompre pour urgence…'**
  String get interrompreUrgence;

  /// No description provided for @interrompreAide.
  ///
  /// In fr, this message translates to:
  /// **'Le reste ({n}) revient dans la file, juste après le premier travail en attente.'**
  String interrompreAide(int n);

  /// No description provided for @dejaFaites.
  ///
  /// In fr, this message translates to:
  /// **'Pièces déjà faites'**
  String get dejaFaites;

  /// No description provided for @travailInterrompu.
  ///
  /// In fr, this message translates to:
  /// **'Travail interrompu : le reste attend dans la file.'**
  String get travailInterrompu;

  /// No description provided for @transferer.
  ///
  /// In fr, this message translates to:
  /// **'Transférer…'**
  String get transferer;

  /// No description provided for @transfererTitre.
  ///
  /// In fr, this message translates to:
  /// **'Transférer le travail'**
  String get transfererTitre;

  /// No description provided for @transfererAide.
  ///
  /// In fr, this message translates to:
  /// **'Commencé : le temps est fermé avec la quantité faite, le reste part chez le nouvel ouvrier.'**
  String get transfererAide;

  /// No description provided for @versOuvrier.
  ///
  /// In fr, this message translates to:
  /// **'Vers l’ouvrier'**
  String get versOuvrier;

  /// No description provided for @versMachine.
  ///
  /// In fr, this message translates to:
  /// **'Sur la machine'**
  String get versMachine;

  /// No description provided for @transfertFait.
  ///
  /// In fr, this message translates to:
  /// **'Travail transféré.'**
  String get transfertFait;

  /// No description provided for @deplacerFile.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer la file…'**
  String get deplacerFile;

  /// No description provided for @deplacerFileTitre.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer la file vers une autre machine'**
  String get deplacerFileTitre;

  /// No description provided for @deplacerFileAide.
  ///
  /// In fr, this message translates to:
  /// **'Seuls les travaux pas encore commencés bougent. Un travail commencé se transfère.'**
  String get deplacerFileAide;

  /// No description provided for @memesOuvriers.
  ///
  /// In fr, this message translates to:
  /// **'Mêmes ouvriers'**
  String get memesOuvriers;

  /// No description provided for @fileDeplacee.
  ///
  /// In fr, this message translates to:
  /// **'{n} travaux déplacés.'**
  String fileDeplacee(int n);

  /// No description provided for @annulerFinPc.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la FIN (erreur)'**
  String get annulerFinPc;

  /// No description provided for @premieresAValider.
  ///
  /// In fr, this message translates to:
  /// **'1ères pièces à valider'**
  String get premieresAValider;

  /// No description provided for @controlesIntermediaires.
  ///
  /// In fr, this message translates to:
  /// **'Contrôles après une opération'**
  String get controlesIntermediaires;

  /// No description provided for @controleApresOp.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle après {op}'**
  String controleApresOp(String op);

  /// No description provided for @refuser.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get refuser;

  /// No description provided for @premiereValideeMsg.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce validée : l’ouvrier continue.'**
  String get premiereValideeMsg;

  /// No description provided for @premiereRefuseeMsg.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce refusée : l’ouvrier est prévenu.'**
  String get premiereRefuseeMsg;

  /// No description provided for @decisionRefaire.
  ///
  /// In fr, this message translates to:
  /// **'Rebut à refaire'**
  String get decisionRefaire;

  /// No description provided for @decisionDerogation.
  ///
  /// In fr, this message translates to:
  /// **'Dérogation client'**
  String get decisionDerogation;

  /// No description provided for @derogationAccord.
  ///
  /// In fr, this message translates to:
  /// **'Accepté par (chez le client)'**
  String get derogationAccord;

  /// No description provided for @rejetRefaireAide.
  ///
  /// In fr, this message translates to:
  /// **'{n} pièces perdues seront refaites : la fabrication repart pour elles depuis la 1ère opération.'**
  String rejetRefaireAide(int n);

  /// No description provided for @derogationAide.
  ///
  /// In fr, this message translates to:
  /// **'{n} pièces hors tolérance acceptées par le client : comptées comme bonnes, notées sur le BL.'**
  String derogationAide(int n);

  /// No description provided for @passerEn100.
  ///
  /// In fr, this message translates to:
  /// **'Passer le reste en contrôle 100 %'**
  String get passerEn100;

  /// No description provided for @controleIntermediaireRetoucheAide.
  ///
  /// In fr, this message translates to:
  /// **'{n} pièces repartent en retouche sur la même machine ; l’opération suivante attend.'**
  String controleIntermediaireRetoucheAide(int n);

  /// No description provided for @controleFait.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle enregistré.'**
  String get controleFait;

  /// No description provided for @sousDerogation.
  ///
  /// In fr, this message translates to:
  /// **'dont {n} sous dérogation ({qui})'**
  String sousDerogation(int n, String qui);

  /// No description provided for @optPremiere.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce'**
  String get optPremiere;

  /// No description provided for @optPremiereAide.
  ///
  /// In fr, this message translates to:
  /// **'Le contrôleur valide la 1ère pièce avant la série.'**
  String get optPremiereAide;

  /// No description provided for @optControleApres.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle après'**
  String get optControleApres;

  /// No description provided for @optControleApresAide.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle après cette opération, avant la suivante.'**
  String get optControleApresAide;

  /// No description provided for @messagesAtelier.
  ///
  /// In fr, this message translates to:
  /// **'Messages de l’atelier'**
  String get messagesAtelier;

  /// No description provided for @aucunMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun message de l’atelier.'**
  String get aucunMessage;

  /// No description provided for @repondre.
  ///
  /// In fr, this message translates to:
  /// **'Répondre'**
  String get repondre;

  /// No description provided for @reponseLabel.
  ///
  /// In fr, this message translates to:
  /// **'Réponse à l’ouvrier'**
  String get reponseLabel;

  /// No description provided for @reponseEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'Réponse envoyée à l’ouvrier.'**
  String get reponseEnvoyee;

  /// No description provided for @marquerVu.
  ///
  /// In fr, this message translates to:
  /// **'Vu'**
  String get marquerVu;

  /// No description provided for @tuileMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages de l’atelier'**
  String get tuileMessages;

  /// No description provided for @tuileAideMessages.
  ///
  /// In fr, this message translates to:
  /// **'Problèmes signalés, pièces ratées'**
  String get tuileAideMessages;

  /// No description provided for @tuileControlesAtelier.
  ///
  /// In fr, this message translates to:
  /// **'Contrôles en atelier'**
  String get tuileControlesAtelier;

  /// No description provided for @tuileAideControlesAtelier.
  ///
  /// In fr, this message translates to:
  /// **'1ères pièces, contrôles après une opération'**
  String get tuileAideControlesAtelier;

  /// No description provided for @pointagesAVerifier.
  ///
  /// In fr, this message translates to:
  /// **'Pointages à vérifier'**
  String get pointagesAVerifier;

  /// No description provided for @pointagesAVerifierAide.
  ///
  /// In fr, this message translates to:
  /// **'Hors horaires, ou heure donnée de mémoire'**
  String get pointagesAVerifierAide;

  /// No description provided for @aucunPointageAVerifier.
  ///
  /// In fr, this message translates to:
  /// **'Aucun pointage à vérifier.'**
  String get aucunPointageAVerifier;

  /// No description provided for @corrigerHeure.
  ///
  /// In fr, this message translates to:
  /// **'Corriger l’heure'**
  String get corrigerHeure;

  /// No description provided for @cEstJuste.
  ///
  /// In fr, this message translates to:
  /// **'C’est juste'**
  String get cEstJuste;

  /// No description provided for @pointageCorrige.
  ///
  /// In fr, this message translates to:
  /// **'Heure corrigée (l’ancienne reste dans l’historique).'**
  String get pointageCorrige;

  /// No description provided for @travauxOuverts.
  ///
  /// In fr, this message translates to:
  /// **'Travaux restés ouverts (FIN oubliée ?)'**
  String get travauxOuverts;

  /// No description provided for @fermerALHeure.
  ///
  /// In fr, this message translates to:
  /// **'Fermer à l’heure…'**
  String get fermerALHeure;

  /// No description provided for @depuisLe.
  ///
  /// In fr, this message translates to:
  /// **'depuis {h}'**
  String depuisLe(String h);

  /// No description provided for @typePointage.
  ///
  /// In fr, this message translates to:
  /// **'{t} à {h}'**
  String typePointage(String t, String h);

  /// No description provided for @pointageReglage.
  ///
  /// In fr, this message translates to:
  /// **'Réglage'**
  String get pointageReglage;

  /// No description provided for @pointageReprise.
  ///
  /// In fr, this message translates to:
  /// **'Reprise'**
  String get pointageReprise;

  /// No description provided for @pointagePause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get pointagePause;

  /// No description provided for @pointageFin.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get pointageFin;

  /// No description provided for @pointageDebut.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get pointageDebut;

  /// No description provided for @noteFichePerdue.
  ///
  /// In fr, this message translates to:
  /// **'fiche perdue'**
  String get noteFichePerdue;

  /// No description provided for @noteHeureDeclaree.
  ///
  /// In fr, this message translates to:
  /// **'heure déclarée'**
  String get noteHeureDeclaree;

  /// No description provided for @fichePerdue.
  ///
  /// In fr, this message translates to:
  /// **'Fiche perdue ou illisible : heures données de mémoire'**
  String get fichePerdue;

  /// No description provided for @fichePerdueAide.
  ///
  /// In fr, this message translates to:
  /// **'Les temps seront marqués « à vérifier ».'**
  String get fichePerdueAide;

  /// No description provided for @horairesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Horaires de travail'**
  String get horairesTitre;

  /// No description provided for @horairesAide.
  ///
  /// In fr, this message translates to:
  /// **'Un temps qui sort de ces horaires (FIN oubliée le soir, travail la nuit ou un jour de repos) est marqué « à vérifier ».'**
  String get horairesAide;

  /// No description provided for @heureDebut.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get heureDebut;

  /// No description provided for @heureFin.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get heureFin;

  /// No description provided for @pauseDejeuner.
  ///
  /// In fr, this message translates to:
  /// **'Pause déjeuner (facultative)'**
  String get pauseDejeuner;

  /// No description provided for @joursRepos.
  ///
  /// In fr, this message translates to:
  /// **'Jours de repos'**
  String get joursRepos;

  /// No description provided for @toleranceMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Tolérance (min)'**
  String get toleranceMinutes;

  /// No description provided for @horairesEnregistres.
  ///
  /// In fr, this message translates to:
  /// **'Horaires enregistrés.'**
  String get horairesEnregistres;

  /// No description provided for @heureInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Format HH:MM'**
  String get heureInvalide;

  /// No description provided for @actionReglage.
  ///
  /// In fr, this message translates to:
  /// **'Réglage commencé'**
  String get actionReglage;

  /// No description provided for @actionFinAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'FIN annulée (erreur)'**
  String get actionFinAnnulee;

  /// No description provided for @actionPremierePrete.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce envoyée au contrôle'**
  String get actionPremierePrete;

  /// No description provided for @actionPremiereValidee.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce validée'**
  String get actionPremiereValidee;

  /// No description provided for @actionPremiereRefusee.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce refusée'**
  String get actionPremiereRefusee;

  /// No description provided for @actionInterruption.
  ///
  /// In fr, this message translates to:
  /// **'Interrompu pour une urgence'**
  String get actionInterruption;

  /// No description provided for @actionTransfert.
  ///
  /// In fr, this message translates to:
  /// **'Travail transféré'**
  String get actionTransfert;

  /// No description provided for @actionReleve.
  ///
  /// In fr, this message translates to:
  /// **'Relève d’équipe'**
  String get actionReleve;

  /// No description provided for @actionProblemeSignale.
  ///
  /// In fr, this message translates to:
  /// **'Problème signalé par l’atelier'**
  String get actionProblemeSignale;

  /// No description provided for @actionProblemeTraite.
  ///
  /// In fr, this message translates to:
  /// **'Problème traité par le bureau'**
  String get actionProblemeTraite;

  /// No description provided for @actionPointageCorrige.
  ///
  /// In fr, this message translates to:
  /// **'Heure de pointage corrigée'**
  String get actionPointageCorrige;

  /// No description provided for @actionPointageValide.
  ///
  /// In fr, this message translates to:
  /// **'Pointage vérifié'**
  String get actionPointageValide;

  /// No description provided for @actionControleDerogation.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle : accepté sous dérogation'**
  String get actionControleDerogation;

  /// No description provided for @actionControleRebut.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle : rebut'**
  String get actionControleRebut;

  /// No description provided for @actionControle100.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle passé à 100 %'**
  String get actionControle100;

  /// No description provided for @actionControleIntermediaire.
  ///
  /// In fr, this message translates to:
  /// **'Contrôle après une opération'**
  String get actionControleIntermediaire;

  /// No description provided for @natureUsinage.
  ///
  /// In fr, this message translates to:
  /// **'Usinage'**
  String get natureUsinage;

  /// No description provided for @natureTraitementThermique.
  ///
  /// In fr, this message translates to:
  /// **'Traitement thermique'**
  String get natureTraitementThermique;

  /// No description provided for @natureTraitementSurface.
  ///
  /// In fr, this message translates to:
  /// **'Traitement de surface'**
  String get natureTraitementSurface;

  /// No description provided for @natureRectification.
  ///
  /// In fr, this message translates to:
  /// **'Rectification'**
  String get natureRectification;

  /// No description provided for @natureSoudure.
  ///
  /// In fr, this message translates to:
  /// **'Soudure'**
  String get natureSoudure;

  /// No description provided for @naturePeinture.
  ///
  /// In fr, this message translates to:
  /// **'Peinture'**
  String get naturePeinture;

  /// No description provided for @natureMontage.
  ///
  /// In fr, this message translates to:
  /// **'Montage'**
  String get natureMontage;

  /// No description provided for @natureAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get natureAutre;

  /// No description provided for @natureLabel.
  ///
  /// In fr, this message translates to:
  /// **'Type d’opération'**
  String get natureLabel;

  /// No description provided for @dansAtelier.
  ///
  /// In fr, this message translates to:
  /// **'Atelier'**
  String get dansAtelier;

  /// No description provided for @chezSousTraitant.
  ///
  /// In fr, this message translates to:
  /// **'Sous-traitance'**
  String get chezSousTraitant;

  /// No description provided for @sousTraitantLabel.
  ///
  /// In fr, this message translates to:
  /// **'Sous-traitant'**
  String get sousTraitantLabel;

  /// No description provided for @ongletNaturesOperation.
  ///
  /// In fr, this message translates to:
  /// **'Types d’opération'**
  String get ongletNaturesOperation;

  /// No description provided for @naturesAide.
  ///
  /// In fr, this message translates to:
  /// **'Usinage, traitement thermique, traitement de surface… Choisissez pour chaque type s’il est fait dans l’atelier ou dehors par défaut (modifiable sur chaque gamme).'**
  String get naturesAide;

  /// No description provided for @ajouterNature.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un type'**
  String get ajouterNature;

  /// No description provided for @nouvelleNatureTitre.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau type d’opération'**
  String get nouvelleNatureTitre;

  /// No description provided for @dehorsParDefaut.
  ///
  /// In fr, this message translates to:
  /// **'Dehors par défaut'**
  String get dehorsParDefaut;

  /// No description provided for @sousTraitantHabituel.
  ///
  /// In fr, this message translates to:
  /// **'Sous-traitant habituel'**
  String get sousTraitantHabituel;

  /// No description provided for @naturesEnregistrees.
  ///
  /// In fr, this message translates to:
  /// **'Types d’opération enregistrés.'**
  String get naturesEnregistrees;

  /// No description provided for @navSousTraitance.
  ///
  /// In fr, this message translates to:
  /// **'Sous-traitance'**
  String get navSousTraitance;

  /// No description provided for @sousTitreSousTraitance.
  ///
  /// In fr, this message translates to:
  /// **'Opérations faites dehors : envoi, retour, retards'**
  String get sousTitreSousTraitance;

  /// No description provided for @visiteSousTraitance.
  ///
  /// In fr, this message translates to:
  /// **'À gauche : les pièces prêtes à partir chez un sous-traitant (traitement thermique, zingage…).\nEnvoyer : quantité, sous-traitant, date de retour prévue.\nÀ droite : les lots dehors ; en rouge, le retour est en retard.\nRéception : pièces bonnes et refusées ; les refusées sont à renvoyer.'**
  String get visiteSousTraitance;

  /// No description provided for @aEnvoyerTitre.
  ///
  /// In fr, this message translates to:
  /// **'À envoyer ({n})'**
  String aEnvoyerTitre(int n);

  /// No description provided for @chezSousTraitantsTitre.
  ///
  /// In fr, this message translates to:
  /// **'Chez les sous-traitants ({n})'**
  String chezSousTraitantsTitre(int n);

  /// No description provided for @rienAEnvoyer.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce à envoyer.'**
  String get rienAEnvoyer;

  /// No description provided for @aucunEnvoi.
  ///
  /// In fr, this message translates to:
  /// **'Aucun lot chez un sous-traitant.'**
  String get aucunEnvoi;

  /// No description provided for @envoyer.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get envoyer;

  /// No description provided for @envoyerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer chez le sous-traitant'**
  String get envoyerTitre;

  /// No description provided for @retourPrevu.
  ///
  /// In fr, this message translates to:
  /// **'Retour prévu'**
  String get retourPrevu;

  /// No description provided for @numeroBon.
  ///
  /// In fr, this message translates to:
  /// **'N° de bon (facultatif)'**
  String get numeroBon;

  /// No description provided for @coutDa.
  ///
  /// In fr, this message translates to:
  /// **'Coût (DA)'**
  String get coutDa;

  /// No description provided for @envoyablesTexte.
  ///
  /// In fr, this message translates to:
  /// **'{n} pièces prêtes à partir'**
  String envoyablesTexte(int n);

  /// No description provided for @envoiFait.
  ///
  /// In fr, this message translates to:
  /// **'Lot envoyé.'**
  String get envoiFait;

  /// No description provided for @reception.
  ///
  /// In fr, this message translates to:
  /// **'Réception'**
  String get reception;

  /// No description provided for @receptionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Retour du sous-traitant'**
  String get receptionTitre;

  /// No description provided for @recuesBonnes.
  ///
  /// In fr, this message translates to:
  /// **'Reçues bonnes'**
  String get recuesBonnes;

  /// No description provided for @refuseesARenvoyer.
  ///
  /// In fr, this message translates to:
  /// **'Refusées (à renvoyer)'**
  String get refuseesARenvoyer;

  /// No description provided for @defautConstate.
  ///
  /// In fr, this message translates to:
  /// **'Défaut constaté'**
  String get defautConstate;

  /// No description provided for @receptionFaite.
  ///
  /// In fr, this message translates to:
  /// **'Réception enregistrée.'**
  String get receptionFaite;

  /// No description provided for @resteChezSousTraitant.
  ///
  /// In fr, this message translates to:
  /// **'Le reste ({n}) reste chez le sous-traitant.'**
  String resteChezSousTraitant(int n);

  /// No description provided for @annulerEnvoi.
  ///
  /// In fr, this message translates to:
  /// **'Annuler l’envoi'**
  String get annulerEnvoi;

  /// No description provided for @envoiAnnule.
  ///
  /// In fr, this message translates to:
  /// **'Envoi annulé.'**
  String get envoiAnnule;

  /// No description provided for @retourEnRetard.
  ///
  /// In fr, this message translates to:
  /// **'Retour en retard'**
  String get retourEnRetard;

  /// No description provided for @partiLe.
  ///
  /// In fr, this message translates to:
  /// **'parti le {d}'**
  String partiLe(String d);

  /// No description provided for @retourLe.
  ///
  /// In fr, this message translates to:
  /// **'retour prévu le {d}'**
  String retourLe(String d);

  /// No description provided for @erreurOperationExterne.
  ///
  /// In fr, this message translates to:
  /// **'Cette opération est faite chez un sous-traitant : envoyez-la depuis l’écran Sous-traitance.'**
  String get erreurOperationExterne;

  /// No description provided for @erreurFournisseurObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez le sous-traitant.'**
  String get erreurFournisseurObligatoire;

  /// No description provided for @tuileSousTraitance.
  ///
  /// In fr, this message translates to:
  /// **'Sous-traitance'**
  String get tuileSousTraitance;

  /// No description provided for @tuileAideSousTraitance.
  ///
  /// In fr, this message translates to:
  /// **'Lots à envoyer ou retours en retard'**
  String get tuileAideSousTraitance;

  /// No description provided for @etiquetteSousTraitance.
  ///
  /// In fr, this message translates to:
  /// **'Sous-traitance · {f}'**
  String etiquetteSousTraitance(String f);

  /// No description provided for @actionSousTraitanceEnvoi.
  ///
  /// In fr, this message translates to:
  /// **'Envoyée en sous-traitance'**
  String get actionSousTraitanceEnvoi;

  /// No description provided for @actionSousTraitanceReception.
  ///
  /// In fr, this message translates to:
  /// **'Retour de sous-traitance'**
  String get actionSousTraitanceReception;

  /// No description provided for @actionSousTraitanceAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en sous-traitance annulé'**
  String get actionSousTraitanceAnnulee;

  /// No description provided for @commandesFournisseurTitre.
  ///
  /// In fr, this message translates to:
  /// **'Commandes fournisseur en cours ({n})'**
  String commandesFournisseurTitre(int n);

  /// No description provided for @aucuneCommandeFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande en attente de livraison.'**
  String get aucuneCommandeFournisseur;

  /// No description provided for @besoinAAcheter.
  ///
  /// In fr, this message translates to:
  /// **'Besoin à acheter (outillage…)'**
  String get besoinAAcheter;

  /// No description provided for @besoinExemple.
  ///
  /// In fr, this message translates to:
  /// **'ex. Plaquette CNMG 120408, foret Ø8,5'**
  String get besoinExemple;

  /// No description provided for @besoinNote.
  ///
  /// In fr, this message translates to:
  /// **'Besoin noté aux Achats'**
  String get besoinNote;

  /// No description provided for @outillage.
  ///
  /// In fr, this message translates to:
  /// **'Outillage'**
  String get outillage;

  /// No description provided for @aCommander.
  ///
  /// In fr, this message translates to:
  /// **'À commander'**
  String get aCommander;

  /// No description provided for @commander.
  ///
  /// In fr, this message translates to:
  /// **'Commander'**
  String get commander;

  /// No description provided for @commanderAuFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Commander au fournisseur'**
  String get commanderAuFournisseur;

  /// No description provided for @commanderTitre.
  ///
  /// In fr, this message translates to:
  /// **'Commande au fournisseur'**
  String get commanderTitre;

  /// No description provided for @commandeEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'Commande enregistrée'**
  String get commandeEnvoyee;

  /// No description provided for @quantiteCommandee.
  ///
  /// In fr, this message translates to:
  /// **'Quantité commandée'**
  String get quantiteCommandee;

  /// No description provided for @dateLivraisonPrevue.
  ///
  /// In fr, this message translates to:
  /// **'Livraison promise le'**
  String get dateLivraisonPrevue;

  /// No description provided for @recuSur.
  ///
  /// In fr, this message translates to:
  /// **'reçu {q}'**
  String recuSur(String q);

  /// No description provided for @prevuLe.
  ///
  /// In fr, this message translates to:
  /// **'prévu le {d}'**
  String prevuLe(String d);

  /// No description provided for @livraisonEnRetard.
  ///
  /// In fr, this message translates to:
  /// **'EN RETARD'**
  String get livraisonEnRetard;

  /// No description provided for @nonConformeTexte.
  ///
  /// In fr, this message translates to:
  /// **'{q} non conforme : {motif}'**
  String nonConformeTexte(String q, String motif);

  /// No description provided for @bcfAide.
  ///
  /// In fr, this message translates to:
  /// **'Cochez des lignes d’un même fournisseur pour faire un bon de commande'**
  String get bcfAide;

  /// No description provided for @bcfUnSeulFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Un bon de commande = un seul fournisseur'**
  String get bcfUnSeulFournisseur;

  /// No description provided for @bcfBouton.
  ///
  /// In fr, this message translates to:
  /// **'Bon de commande ({n})'**
  String bcfBouton(int n);

  /// No description provided for @bcfCree.
  ///
  /// In fr, this message translates to:
  /// **'Bon de commande créé'**
  String get bcfCree;

  /// No description provided for @imprimerBcf.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer le bon de commande'**
  String get imprimerBcf;

  /// No description provided for @bonCommandeFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Bon de commande'**
  String get bonCommandeFournisseur;

  /// No description provided for @annulerAchat.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette ligne'**
  String get annulerAchat;

  /// No description provided for @achatAnnule.
  ///
  /// In fr, this message translates to:
  /// **'Ligne annulée'**
  String get achatAnnule;

  /// No description provided for @manqueMatiereTexte.
  ///
  /// In fr, this message translates to:
  /// **'Manque matière : {numero} · {designation} — {machine} ({ouvrier}) depuis {heure}'**
  String manqueMatiereTexte(
    String numero,
    String designation,
    String machine,
    String ouvrier,
    String heure,
  );

  /// No description provided for @resteARecevoir.
  ///
  /// In fr, this message translates to:
  /// **'reste à recevoir {q}'**
  String resteARecevoir(String q);

  /// No description provided for @recuConforme.
  ///
  /// In fr, this message translates to:
  /// **'Reçu conforme'**
  String get recuConforme;

  /// No description provided for @recuNonConforme.
  ///
  /// In fr, this message translates to:
  /// **'Refusé (non conforme)'**
  String get recuNonConforme;

  /// No description provided for @nonConformeAide.
  ///
  /// In fr, this message translates to:
  /// **'Le fournisseur doit la remplacer : elle reste à recevoir.'**
  String get nonConformeAide;

  /// No description provided for @resteAttendu.
  ///
  /// In fr, this message translates to:
  /// **'Encore attendu : {q}'**
  String resteAttendu(String q);

  /// No description provided for @numeroCoulee.
  ///
  /// In fr, this message translates to:
  /// **'N° de coulée'**
  String get numeroCoulee;

  /// No description provided for @numeroCertificat.
  ///
  /// In fr, this message translates to:
  /// **'N° de certificat matière'**
  String get numeroCertificat;

  /// No description provided for @lancerPartielTitre.
  ///
  /// In fr, this message translates to:
  /// **'Lancer avec la matière reçue'**
  String get lancerPartielTitre;

  /// No description provided for @lancerPartielAide.
  ///
  /// In fr, this message translates to:
  /// **'Une partie seulement part en Fabrication ; les autres pièces s’affectent dès que le reste de la matière est reçu.'**
  String get lancerPartielAide;

  /// No description provided for @piecesALancer.
  ///
  /// In fr, this message translates to:
  /// **'Pièces à lancer maintenant'**
  String get piecesALancer;

  /// No description provided for @piecesEnAttenteMatiere.
  ///
  /// In fr, this message translates to:
  /// **'{n} pièce(s) attendront la matière'**
  String piecesEnAttenteMatiere(int n);

  /// No description provided for @lancer.
  ///
  /// In fr, this message translates to:
  /// **'Lancer'**
  String get lancer;

  /// No description provided for @plusDActions.
  ///
  /// In fr, this message translates to:
  /// **'Plus d’actions'**
  String get plusDActions;

  /// No description provided for @lanceePartiellement.
  ///
  /// In fr, this message translates to:
  /// **'Lancée : {n} / {total} (matière attendue)'**
  String lanceePartiellement(int n, int total);

  /// No description provided for @tuileAchatsRetard.
  ///
  /// In fr, this message translates to:
  /// **'Achats à relancer'**
  String get tuileAchatsRetard;

  /// No description provided for @histAchatBesoin.
  ///
  /// In fr, this message translates to:
  /// **'Besoin à acheter noté'**
  String get histAchatBesoin;

  /// No description provided for @histAchatCommande.
  ///
  /// In fr, this message translates to:
  /// **'Commandé au fournisseur'**
  String get histAchatCommande;

  /// No description provided for @histAchatReception.
  ///
  /// In fr, this message translates to:
  /// **'Matière reçue'**
  String get histAchatReception;

  /// No description provided for @histAchatReceptionNonConforme.
  ///
  /// In fr, this message translates to:
  /// **'Matière reçue non conforme'**
  String get histAchatReceptionNonConforme;

  /// No description provided for @histAchatAnnule.
  ///
  /// In fr, this message translates to:
  /// **'Ligne d’achat annulée'**
  String get histAchatAnnule;

  /// No description provided for @histBcfCree.
  ///
  /// In fr, this message translates to:
  /// **'Bon de commande fournisseur créé'**
  String get histBcfCree;

  /// No description provided for @histLancementComplet.
  ///
  /// In fr, this message translates to:
  /// **'Toute la matière est là : toutes les pièces sont lancées'**
  String get histLancementComplet;

  /// No description provided for @tuileAideAchatsRetard.
  ///
  /// In fr, this message translates to:
  /// **'Livraisons en retard, machines sans matière'**
  String get tuileAideAchatsRetard;

  /// No description provided for @reparation.
  ///
  /// In fr, this message translates to:
  /// **'Réparation'**
  String get reparation;

  /// No description provided for @reparationAide.
  ///
  /// In fr, this message translates to:
  /// **'Réparation / modification d’une pièce du client'**
  String get reparationAide;

  /// No description provided for @reparationAideDetail.
  ///
  /// In fr, this message translates to:
  /// **'Pièce apportée par le client : pas d’achat de matière. Ajoutez une photo de la pièce avec le bouton Plan.'**
  String get reparationAideDetail;

  /// No description provided for @etatReception.
  ///
  /// In fr, this message translates to:
  /// **'État à la réception'**
  String get etatReception;

  /// No description provided for @erreurTravailEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Une machine travaille sur cette pièce : terminez ou interrompez d’abord.'**
  String get erreurTravailEnCours;

  /// No description provided for @erreurSousLeDejaFait.
  ///
  /// In fr, this message translates to:
  /// **'Moins que ce qui est déjà fait ou en cours.'**
  String get erreurSousLeDejaFait;

  /// No description provided for @erreurPieceTropAvancee.
  ///
  /// In fr, this message translates to:
  /// **'Pièce trop avancée pour ce changement (contrôlée, livrée ou annulée).'**
  String get erreurPieceTropAvancee;

  /// No description provided for @prixConvenu.
  ///
  /// In fr, this message translates to:
  /// **'Prix convenu / pièce'**
  String get prixConvenu;

  /// No description provided for @prixConvenuGain.
  ///
  /// In fr, this message translates to:
  /// **'Coût réel {cout} par pièce : gain {ecart} par pièce'**
  String prixConvenuGain(String cout, String ecart);

  /// No description provided for @prixConvenuPerte.
  ///
  /// In fr, this message translates to:
  /// **'Coût réel {cout} par pièce : PERTE {ecart} par pièce'**
  String prixConvenuPerte(String cout, String ecart);

  /// No description provided for @erreurDevisDejaConverti.
  ///
  /// In fr, this message translates to:
  /// **'Ce devis est déjà devenu une commande.'**
  String get erreurDevisDejaConverti;

  /// No description provided for @erreurDevisPasModifiable.
  ///
  /// In fr, this message translates to:
  /// **'Devis remplacé, refusé ou déjà converti : faites une nouvelle version.'**
  String get erreurDevisPasModifiable;

  /// No description provided for @motifSaisie.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get motifSaisie;

  /// No description provided for @modifierCommande.
  ///
  /// In fr, this message translates to:
  /// **'Modifier quantité / délai / prix'**
  String get modifierCommande;

  /// No description provided for @modifierCommandeAide.
  ///
  /// In fr, this message translates to:
  /// **'Plus de pièces : elles arrivent dans « À affecter » et un besoin de matière est noté aux Achats. Moins : la file des machines est réduite. Les ouvriers concernés sont prévenus.'**
  String get modifierCommandeAide;

  /// No description provided for @modifierCommandeExemple.
  ///
  /// In fr, this message translates to:
  /// **'ex. Le client passe de 50 à 80 (appel du 15/12)'**
  String get modifierCommandeExemple;

  /// No description provided for @commandeModifiee.
  ///
  /// In fr, this message translates to:
  /// **'Commande modifiée'**
  String get commandeModifiee;

  /// No description provided for @delaiCommande.
  ///
  /// In fr, this message translates to:
  /// **'Délai de la commande'**
  String get delaiCommande;

  /// No description provided for @delaiDeLaCommande.
  ///
  /// In fr, this message translates to:
  /// **'Délai de la commande'**
  String get delaiDeLaCommande;

  /// No description provided for @delaiLigneAide.
  ///
  /// In fr, this message translates to:
  /// **'Délai propre à cette ligne (sinon celui de la commande)'**
  String get delaiLigneAide;

  /// No description provided for @dejaFaitOuEnCours.
  ///
  /// In fr, this message translates to:
  /// **'déjà fait / en cours : {n}'**
  String dejaFaitOuEnCours(int n);

  /// No description provided for @annulerCommande.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la commande'**
  String get annulerCommande;

  /// No description provided for @annulerCommandeAide.
  ///
  /// In fr, this message translates to:
  /// **'Les pièces pas commencées sont annulées ; la matière prise au magasin y revient et les achats en attente sont annulés.'**
  String get annulerCommandeAide;

  /// No description provided for @annulerCommandeFaites.
  ///
  /// In fr, this message translates to:
  /// **'Pour les pièces déjà faites, choisissez :'**
  String get annulerCommandeFaites;

  /// No description provided for @piecesFinies.
  ///
  /// In fr, this message translates to:
  /// **'{n} finie(s)'**
  String piecesFinies(int n);

  /// No description provided for @sortLivrer.
  ///
  /// In fr, this message translates to:
  /// **'Le client les prend'**
  String get sortLivrer;

  /// No description provided for @sortStock.
  ///
  /// In fr, this message translates to:
  /// **'Au magasin'**
  String get sortStock;

  /// No description provided for @sortRebut.
  ///
  /// In fr, this message translates to:
  /// **'Rebut'**
  String get sortRebut;

  /// No description provided for @commandeAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée'**
  String get commandeAnnulee;

  /// No description provided for @commandeAnnuleeCourt.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get commandeAnnuleeCourt;

  /// No description provided for @bcClient.
  ///
  /// In fr, this message translates to:
  /// **'Bon de commande du client'**
  String get bcClient;

  /// No description provided for @bcClientCourt.
  ///
  /// In fr, this message translates to:
  /// **'BC'**
  String get bcClientCourt;

  /// No description provided for @bcClientNumero.
  ///
  /// In fr, this message translates to:
  /// **'N° BC client'**
  String get bcClientNumero;

  /// No description provided for @bcClientAide.
  ///
  /// In fr, this message translates to:
  /// **'Peut être ajouté plus tard ; imprimé sur le BL et la facture'**
  String get bcClientAide;

  /// No description provided for @bcClientManquant.
  ///
  /// In fr, this message translates to:
  /// **'BC client manquant'**
  String get bcClientManquant;

  /// No description provided for @joindreBcClient.
  ///
  /// In fr, this message translates to:
  /// **'Joindre le BC (PDF / photo)'**
  String get joindreBcClient;

  /// No description provided for @bcClientJoint.
  ///
  /// In fr, this message translates to:
  /// **'BC joint'**
  String get bcClientJoint;

  /// No description provided for @ouvrirBcClient.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le BC du client'**
  String get ouvrirBcClient;

  /// No description provided for @commandeOuverte.
  ///
  /// In fr, this message translates to:
  /// **'Commande ouverte'**
  String get commandeOuverte;

  /// No description provided for @commandeOuverteAide.
  ///
  /// In fr, this message translates to:
  /// **'Même pièce livrée par tranches, chaque tranche avec son délai'**
  String get commandeOuverteAide;

  /// No description provided for @ajouterTranche.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une tranche / ligne'**
  String get ajouterTranche;

  /// No description provided for @reprendreLigne.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre la ligne (plan, brut, gamme de départ)'**
  String get reprendreLigne;

  /// No description provided for @trancheAjoutee.
  ///
  /// In fr, this message translates to:
  /// **'Ligne ajoutée : validez-la pour la lancer'**
  String get trancheAjoutee;

  /// No description provided for @repeterEnTranches.
  ///
  /// In fr, this message translates to:
  /// **'Répéter en tranches…'**
  String get repeterEnTranches;

  /// No description provided for @tranchesAide.
  ///
  /// In fr, this message translates to:
  /// **'La ligne est copiée : une tranche par délai (même quantité).'**
  String get tranchesAide;

  /// No description provided for @nombreTranches.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de tranches'**
  String get nombreTranches;

  /// No description provided for @joursEntreTranches.
  ///
  /// In fr, this message translates to:
  /// **'Jours entre deux tranches'**
  String get joursEntreTranches;

  /// No description provided for @devisExpire.
  ///
  /// In fr, this message translates to:
  /// **'Expiré'**
  String get devisExpire;

  /// No description provided for @devisRemplace.
  ///
  /// In fr, this message translates to:
  /// **'Remplacé'**
  String get devisRemplace;

  /// No description provided for @devisARelancer.
  ///
  /// In fr, this message translates to:
  /// **'À relancer'**
  String get devisARelancer;

  /// No description provided for @devisRelance.
  ///
  /// In fr, this message translates to:
  /// **'Client relancé'**
  String get devisRelance;

  /// No description provided for @devisRelanceFaite.
  ///
  /// In fr, this message translates to:
  /// **'Relance notée'**
  String get devisRelanceFaite;

  /// No description provided for @devisNouvelleVersion.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle version'**
  String get devisNouvelleVersion;

  /// No description provided for @devisNouvelleVersionFaite.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle version créée (brouillon)'**
  String get devisNouvelleVersionFaite;

  /// No description provided for @devisModifierLignes.
  ///
  /// In fr, this message translates to:
  /// **'Modifier quantités et prix'**
  String get devisModifierLignes;

  /// No description provided for @refusPourquoi.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi le client refuse ?'**
  String get refusPourquoi;

  /// No description provided for @refusPrix.
  ///
  /// In fr, this message translates to:
  /// **'Prix trop élevé'**
  String get refusPrix;

  /// No description provided for @refusDelai.
  ///
  /// In fr, this message translates to:
  /// **'Délai trop long'**
  String get refusDelai;

  /// No description provided for @refusConcurrent.
  ///
  /// In fr, this message translates to:
  /// **'Pris chez un concurrent'**
  String get refusConcurrent;

  /// No description provided for @refusProjetAnnule.
  ///
  /// In fr, this message translates to:
  /// **'Projet annulé'**
  String get refusProjetAnnule;

  /// No description provided for @refusSansReponse.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réponse'**
  String get refusSansReponse;

  /// No description provided for @refusAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get refusAutre;

  /// No description provided for @refusExemple.
  ///
  /// In fr, this message translates to:
  /// **'ex. Concurrent à 4 000 DA'**
  String get refusExemple;

  /// No description provided for @conversionAide.
  ///
  /// In fr, this message translates to:
  /// **'Décochez les lignes que le client ne prend pas ; changez la quantité si besoin. Le prix du devis devient le prix convenu.'**
  String get conversionAide;

  /// No description provided for @tuileDevisARelancer.
  ///
  /// In fr, this message translates to:
  /// **'Devis à relancer'**
  String get tuileDevisARelancer;

  /// No description provided for @tuileAideDevisARelancer.
  ///
  /// In fr, this message translates to:
  /// **'Envoyés sans réponse depuis plusieurs jours'**
  String get tuileAideDevisARelancer;

  /// No description provided for @joursRelanceDevis.
  ///
  /// In fr, this message translates to:
  /// **'Relancer un devis sans réponse après (jours)'**
  String get joursRelanceDevis;

  /// No description provided for @histCommandeModifiee.
  ///
  /// In fr, this message translates to:
  /// **'Commande modifiée'**
  String get histCommandeModifiee;

  /// No description provided for @histCommandeAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Commande annulée'**
  String get histCommandeAnnulee;

  /// No description provided for @histPieceAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Ligne annulée'**
  String get histPieceAnnulee;

  /// No description provided for @histLigneAjoutee.
  ///
  /// In fr, this message translates to:
  /// **'Ligne ajoutée'**
  String get histLigneAjoutee;

  /// No description provided for @histBcClient.
  ///
  /// In fr, this message translates to:
  /// **'N° BC client'**
  String get histBcClient;

  /// No description provided for @droitLivrerSansPrix.
  ///
  /// In fr, this message translates to:
  /// **'Livrer sans prix (prix fixé plus tard)'**
  String get droitLivrerSansPrix;

  /// No description provided for @acompte.
  ///
  /// In fr, this message translates to:
  /// **'Acompte'**
  String get acompte;

  /// No description provided for @acompteAide.
  ///
  /// In fr, this message translates to:
  /// **'Argent reçu avant la livraison. Il devient du crédit client, déduit automatiquement de ses prochains BL.'**
  String get acompteAide;

  /// No description provided for @acompteEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Acompte de {montant} enregistré'**
  String acompteEnregistre(String montant);

  /// No description provided for @ajouterFraisDivers.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des frais divers (transport, emballage…)'**
  String get ajouterFraisDivers;

  /// No description provided for @fraisDiversLibelle.
  ///
  /// In fr, this message translates to:
  /// **'Frais divers'**
  String get fraisDiversLibelle;

  /// No description provided for @facturerRetouche.
  ///
  /// In fr, this message translates to:
  /// **'Facturer la retouche ({min} min)'**
  String facturerRetouche(String min);

  /// No description provided for @facturerRetoucheAide.
  ///
  /// In fr, this message translates to:
  /// **'Par défaut, le temps de retouche n’est pas facturé au client (erreur de l’atelier).'**
  String get facturerRetoucheAide;

  /// No description provided for @annulerBl.
  ///
  /// In fr, this message translates to:
  /// **'Annuler le BL'**
  String get annulerBl;

  /// No description provided for @annulerBlAide.
  ///
  /// In fr, this message translates to:
  /// **'Le numéro reste, marqué « annulé ». Les pièces redeviennent « à livrer ». Sa facture est annulée aussi. Si des paiements existent, annulez-les d’abord.'**
  String get annulerBlAide;

  /// No description provided for @blAnnule.
  ///
  /// In fr, this message translates to:
  /// **'ANNULÉ'**
  String get blAnnule;

  /// No description provided for @blAnnuleOk.
  ///
  /// In fr, this message translates to:
  /// **'{bl} annulé'**
  String blAnnuleOk(String bl);

  /// No description provided for @aucunClientARelancer.
  ///
  /// In fr, this message translates to:
  /// **'Aucun client ne doit d’argent'**
  String get aucunClientARelancer;

  /// No description provided for @chequeEcheance.
  ///
  /// In fr, this message translates to:
  /// **'Échéance'**
  String get chequeEcheance;

  /// No description provided for @chequeEncaisse.
  ///
  /// In fr, this message translates to:
  /// **'Encaissé'**
  String get chequeEncaisse;

  /// No description provided for @chequeNonEncaisse.
  ///
  /// In fr, this message translates to:
  /// **'chèque pas encore encaissé'**
  String get chequeNonEncaisse;

  /// No description provided for @chequeRejete.
  ///
  /// In fr, this message translates to:
  /// **'Rejeté'**
  String get chequeRejete;

  /// No description provided for @chequesEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'Chèques à passer à la banque ({n})'**
  String chequesEnAttente(int n);

  /// No description provided for @commandeFacultative.
  ///
  /// In fr, this message translates to:
  /// **'Commande (facultatif)'**
  String get commandeFacultative;

  /// No description provided for @credit.
  ///
  /// In fr, this message translates to:
  /// **'Crédit'**
  String get credit;

  /// No description provided for @debit.
  ///
  /// In fr, this message translates to:
  /// **'Débit'**
  String get debit;

  /// No description provided for @solde.
  ///
  /// In fr, this message translates to:
  /// **'Solde'**
  String get solde;

  /// No description provided for @soldeDu.
  ///
  /// In fr, this message translates to:
  /// **'Solde dû'**
  String get soldeDu;

  /// No description provided for @soldeInitial.
  ///
  /// In fr, this message translates to:
  /// **'Solde au début'**
  String get soldeInitial;

  /// No description provided for @decisionRetour.
  ///
  /// In fr, this message translates to:
  /// **'Décision'**
  String get decisionRetour;

  /// No description provided for @encaissementGlobal.
  ///
  /// In fr, this message translates to:
  /// **'Encaissement global'**
  String get encaissementGlobal;

  /// No description provided for @encaissementGlobalAide.
  ///
  /// In fr, this message translates to:
  /// **'Un seul versement pour plusieurs BL : il règle les plus anciens d’abord. Ce qui dépasse devient du crédit client.'**
  String get encaissementGlobalAide;

  /// No description provided for @versementReparti.
  ///
  /// In fr, this message translates to:
  /// **'Réparti sur {n} BL ; crédit client : {credit}'**
  String versementReparti(int n, String credit);

  /// No description provided for @enregistrerQuandMeme.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer quand même'**
  String get enregistrerQuandMeme;

  /// No description provided for @modifConcurrenteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Modifiée entre-temps'**
  String get modifConcurrenteTitre;

  /// No description provided for @modifConcurrenteTexte.
  ///
  /// In fr, this message translates to:
  /// **'{qui} a modifié cette pièce à {heure}, pendant que cette fenêtre était ouverte. Vos changements peuvent remplacer les siens.'**
  String modifConcurrenteTexte(String qui, String heure);

  /// No description provided for @erreurBlDejaFacture.
  ///
  /// In fr, this message translates to:
  /// **'BL déjà facturé : la remise ne peut plus changer.'**
  String get erreurBlDejaFacture;

  /// No description provided for @erreurBlDejaPaye.
  ///
  /// In fr, this message translates to:
  /// **'Des paiements existent sur ce BL : annulez-les d’abord.'**
  String get erreurBlDejaPaye;

  /// No description provided for @erreurBlPrixManquant.
  ///
  /// In fr, this message translates to:
  /// **'Une ligne du BL n’a pas encore de prix : fixez-le en Tarification avant la facture.'**
  String get erreurBlPrixManquant;

  /// No description provided for @erreurLivraisonSansPrix.
  ///
  /// In fr, this message translates to:
  /// **'Pièce sans prix : il faut le droit « Livrer sans prix » (demandez au responsable).'**
  String get erreurLivraisonSansPrix;

  /// No description provided for @erreurPasUnCheque.
  ///
  /// In fr, this message translates to:
  /// **'Ce paiement n’est pas un chèque en attente.'**
  String get erreurPasUnCheque;

  /// No description provided for @erreurRemise.
  ///
  /// In fr, this message translates to:
  /// **'Remise invalide (négative, plus grande que le BL ou que ce qui reste après les paiements).'**
  String get erreurRemise;

  /// No description provided for @erreurRienARegler.
  ///
  /// In fr, this message translates to:
  /// **'Rien à régler sur ce BL.'**
  String get erreurRienARegler;

  /// No description provided for @licenceCopierDemandeTransfert.
  ///
  /// In fr, this message translates to:
  /// **'Copier la demande de transfert'**
  String get licenceCopierDemandeTransfert;

  /// No description provided for @licenceTransfertTitre.
  ///
  /// In fr, this message translates to:
  /// **'Licence d’un autre PC'**
  String get licenceTransfertTitre;

  /// No description provided for @licenceTransfertAide.
  ///
  /// In fr, this message translates to:
  /// **'Les données viennent d’un autre PC (changement de PC, restauration). Envoyez la demande de transfert à l’éditeur : il renvoie une clé pour ce PC, même date de fin. Installez-la ci-dessous.'**
  String get licenceTransfertAide;

  /// No description provided for @licenceTransfertAlerte.
  ///
  /// In fr, this message translates to:
  /// **'Licence d’un autre PC : encore {n} jour(s) pour la transférer'**
  String licenceTransfertAlerte(int n);

  /// No description provided for @licenceBandeauTransfert.
  ///
  /// In fr, this message translates to:
  /// **'Licence à transférer : {n} j'**
  String licenceBandeauTransfert(int n);

  /// No description provided for @modeAvoir.
  ///
  /// In fr, this message translates to:
  /// **'Avoir'**
  String get modeAvoir;

  /// No description provided for @modeCredit.
  ///
  /// In fr, this message translates to:
  /// **'Crédit client'**
  String get modeCredit;

  /// No description provided for @modePerte.
  ///
  /// In fr, this message translates to:
  /// **'Passé en perte'**
  String get modePerte;

  /// No description provided for @montantAvoir.
  ///
  /// In fr, this message translates to:
  /// **'Montant de l’avoir'**
  String get montantAvoir;

  /// No description provided for @ongletClientsARelancer.
  ///
  /// In fr, this message translates to:
  /// **'Clients à relancer'**
  String get ongletClientsARelancer;

  /// No description provided for @passerEnPerte.
  ///
  /// In fr, this message translates to:
  /// **'Créance irrécouvrable'**
  String get passerEnPerte;

  /// No description provided for @passerEnPerteAide.
  ///
  /// In fr, this message translates to:
  /// **'Le client ne paiera pas les {montant} restants : ils sont passés en perte, le BL est clos et ses pièces archivées. Hors des totaux encaissés.'**
  String passerEnPerteAide(String montant);

  /// No description provided for @piece.
  ///
  /// In fr, this message translates to:
  /// **'Pièce'**
  String get piece;

  /// No description provided for @quantiteRevenue.
  ///
  /// In fr, this message translates to:
  /// **'Quantité revenue'**
  String get quantiteRevenue;

  /// No description provided for @surLivrees.
  ///
  /// In fr, this message translates to:
  /// **'sur {n} livrée(s) dans ce BL'**
  String surLivrees(int n);

  /// No description provided for @recuLe.
  ///
  /// In fr, this message translates to:
  /// **'reçu le'**
  String get recuLe;

  /// No description provided for @releveCompte.
  ///
  /// In fr, this message translates to:
  /// **'Relevé de compte'**
  String get releveCompte;

  /// No description provided for @remise.
  ///
  /// In fr, this message translates to:
  /// **'Remise'**
  String get remise;

  /// No description provided for @remiseAide.
  ///
  /// In fr, this message translates to:
  /// **'0 = pas de remise. Elle apparaît sur le BL et la facture.'**
  String get remiseAide;

  /// No description provided for @remiseBl.
  ///
  /// In fr, this message translates to:
  /// **'Remise sur le BL'**
  String get remiseBl;

  /// No description provided for @remiseEnregistree.
  ///
  /// In fr, this message translates to:
  /// **'Remise enregistrée'**
  String get remiseEnregistree;

  /// No description provided for @resteDu.
  ///
  /// In fr, this message translates to:
  /// **'Reste dû'**
  String get resteDu;

  /// No description provided for @retourAvoir.
  ///
  /// In fr, this message translates to:
  /// **'Avoir (rien n’est refait)'**
  String get retourAvoir;

  /// No description provided for @retourAvoirAide.
  ///
  /// In fr, this message translates to:
  /// **'Le montant est déduit de ce que le client doit ; le surplus devient du crédit.'**
  String get retourAvoirAide;

  /// No description provided for @retourClient.
  ///
  /// In fr, this message translates to:
  /// **'Retour client'**
  String get retourClient;

  /// No description provided for @retourEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Retour client enregistré'**
  String get retourEnregistre;

  /// No description provided for @retourRefabrication.
  ///
  /// In fr, this message translates to:
  /// **'Refaire les pièces'**
  String get retourRefabrication;

  /// No description provided for @retourRefabricationAide.
  ///
  /// In fr, this message translates to:
  /// **'Refaites depuis la 1ère opération, puis relivrées sans nouvelle facture.'**
  String get retourRefabricationAide;

  /// No description provided for @retourRetouche.
  ///
  /// In fr, this message translates to:
  /// **'Retoucher'**
  String get retourRetouche;

  /// No description provided for @retourRetoucheAide.
  ///
  /// In fr, this message translates to:
  /// **'Retour en Fabrication (comme un rejet au contrôle), puis contrôle et relivraison sans nouvelle facture.'**
  String get retourRetoucheAide;

  /// No description provided for @relivreesSansFacture.
  ///
  /// In fr, this message translates to:
  /// **'{n} à relivrer sans facture'**
  String relivreesSansFacture(int n);

  /// No description provided for @sansPrix.
  ///
  /// In fr, this message translates to:
  /// **'sans prix'**
  String get sansPrix;

  /// No description provided for @sansPrixAide.
  ///
  /// In fr, this message translates to:
  /// **'Le prix sera fixé plus tard en Tarification ; il sera reporté sur ce BL avant la facture.'**
  String get sansPrixAide;

  /// No description provided for @total.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @totalBrut.
  ///
  /// In fr, this message translates to:
  /// **'Total brut'**
  String get totalBrut;

  /// No description provided for @tranche0a30.
  ///
  /// In fr, this message translates to:
  /// **'0–30 j'**
  String get tranche0a30;

  /// No description provided for @tranche31a60.
  ///
  /// In fr, this message translates to:
  /// **'31–60 j'**
  String get tranche31a60;

  /// No description provided for @tranche61a90.
  ///
  /// In fr, this message translates to:
  /// **'61–90 j'**
  String get tranche61a90;

  /// No description provided for @trancheplus90.
  ///
  /// In fr, this message translates to:
  /// **'> 90 j'**
  String get trancheplus90;

  /// No description provided for @utiliserCredit.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser le crédit ({montant})'**
  String utiliserCredit(String montant);

  /// No description provided for @chequesAEncaisser.
  ///
  /// In fr, this message translates to:
  /// **'Chèques à encaisser'**
  String get chequesAEncaisser;

  /// No description provided for @tuileAideChequesEchus.
  ///
  /// In fr, this message translates to:
  /// **'Chèques échus à passer à la banque'**
  String get tuileAideChequesEchus;

  /// No description provided for @histBlAnnule.
  ///
  /// In fr, this message translates to:
  /// **'BL annulé'**
  String get histBlAnnule;

  /// No description provided for @histChequeEncaisse.
  ///
  /// In fr, this message translates to:
  /// **'Chèque encaissé'**
  String get histChequeEncaisse;

  /// No description provided for @histChequeRejete.
  ///
  /// In fr, this message translates to:
  /// **'Chèque rejeté'**
  String get histChequeRejete;

  /// No description provided for @afficherPlus.
  ///
  /// In fr, this message translates to:
  /// **'Afficher plus ({n} affichées)'**
  String afficherPlus(int n);

  /// No description provided for @devisSupprimerBrouillon.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le brouillon'**
  String get devisSupprimerBrouillon;

  /// No description provided for @devisSupprimerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le devis {numero} ?'**
  String devisSupprimerTitre(String numero);

  /// No description provided for @devisSupprimerTexte.
  ///
  /// In fr, this message translates to:
  /// **'Le devis est retiré de la liste. S\'il remplaçait une version précédente, celle-ci redevient un brouillon modifiable.'**
  String get devisSupprimerTexte;

  /// No description provided for @devisSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon supprimé'**
  String get devisSupprime;

  /// No description provided for @effacerRecherche.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get effacerRecherche;

  /// No description provided for @effacerFiltre.
  ///
  /// In fr, this message translates to:
  /// **'Enlever ce filtre'**
  String get effacerFiltre;

  /// No description provided for @effacerFiltres.
  ///
  /// In fr, this message translates to:
  /// **'Effacer les filtres'**
  String get effacerFiltres;

  /// No description provided for @rechercherDansListe.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher dans la liste…'**
  String get rechercherDansListe;

  /// No description provided for @filtreTous.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get filtreTous;

  /// No description provided for @filtreEnRetard.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get filtreEnRetard;

  /// No description provided for @aucunResultatFiltre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat avec cette recherche ou ces filtres'**
  String get aucunResultatFiltre;

  /// No description provided for @allerALaPiece.
  ///
  /// In fr, this message translates to:
  /// **'Aller à la pièce'**
  String get allerALaPiece;

  /// No description provided for @fichePieceTitre.
  ///
  /// In fr, this message translates to:
  /// **'Fiche de la pièce'**
  String get fichePieceTitre;

  /// No description provided for @alertesAide.
  ///
  /// In fr, this message translates to:
  /// **'Clic sur une pièce : aller à sa place dans le programme. Le calendrier change son délai.'**
  String get alertesAide;

  /// No description provided for @changerDelai.
  ///
  /// In fr, this message translates to:
  /// **'Changer le délai'**
  String get changerDelai;

  /// No description provided for @delaiActuel.
  ///
  /// In fr, this message translates to:
  /// **'Délai actuel : {date}'**
  String delaiActuel(String date);

  /// No description provided for @nouveauDelai.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau délai : {date}'**
  String nouveauDelai(String date);

  /// No description provided for @choisirNouvelleDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la nouvelle date'**
  String get choisirNouvelleDate;

  /// No description provided for @delaiCettePiece.
  ///
  /// In fr, this message translates to:
  /// **'Cette pièce seulement'**
  String get delaiCettePiece;

  /// No description provided for @delaiTouteCommande.
  ///
  /// In fr, this message translates to:
  /// **'Toute la commande ({n} pièces)'**
  String delaiTouteCommande(int n);

  /// No description provided for @delaiAussiPropres.
  ///
  /// In fr, this message translates to:
  /// **'Aussi pour les {n} lignes qui ont leur propre délai'**
  String delaiAussiPropres(int n);

  /// No description provided for @pourquoi.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi ?'**
  String get pourquoi;

  /// No description provided for @raisonDelaiClient.
  ///
  /// In fr, this message translates to:
  /// **'Demande du client'**
  String get raisonDelaiClient;

  /// No description provided for @raisonDelaiMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Matière en retard'**
  String get raisonDelaiMatiere;

  /// No description provided for @raisonDelaiAtelier.
  ///
  /// In fr, this message translates to:
  /// **'Retard de l\'atelier'**
  String get raisonDelaiAtelier;

  /// No description provided for @delaiChange.
  ///
  /// In fr, this message translates to:
  /// **'{numero} : nouveau délai le {date}'**
  String delaiChange(String numero, String date);

  /// No description provided for @notifBureauPause.
  ///
  /// In fr, this message translates to:
  /// **'Le bureau a mis ce travail en pause'**
  String get notifBureauPause;

  /// No description provided for @notifBureauFin.
  ///
  /// In fr, this message translates to:
  /// **'Le bureau a terminé ce travail'**
  String get notifBureauFin;

  /// No description provided for @premiereAuControle.
  ///
  /// In fr, this message translates to:
  /// **'1ère pièce au contrôle : attendre la réponse'**
  String get premiereAuControle;

  /// No description provided for @pcDemarrer.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer'**
  String get pcDemarrer;

  /// No description provided for @pcReprendre.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get pcReprendre;

  /// No description provided for @pcPause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get pcPause;

  /// No description provided for @pcTerminer.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get pcTerminer;

  /// No description provided for @pcDebutEtFin.
  ///
  /// In fr, this message translates to:
  /// **'Début et fin'**
  String get pcDebutEtFin;

  /// No description provided for @pcDemarrerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer le travail'**
  String get pcDemarrerTitre;

  /// No description provided for @pcReprendreTitre.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre le travail'**
  String get pcReprendreTitre;

  /// No description provided for @pcPauseTitre.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en pause'**
  String get pcPauseTitre;

  /// No description provided for @pcTerminerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Terminer le travail'**
  String get pcTerminerTitre;

  /// No description provided for @pcFaitDemarrer.
  ///
  /// In fr, this message translates to:
  /// **'{numero} : le temps tourne'**
  String pcFaitDemarrer(String numero);

  /// No description provided for @pcFaitPause.
  ///
  /// In fr, this message translates to:
  /// **'{numero} : en pause'**
  String pcFaitPause(String numero);

  /// No description provided for @pcFaitTerminer.
  ///
  /// In fr, this message translates to:
  /// **'{numero} : travail terminé'**
  String pcFaitTerminer(String numero);

  /// No description provided for @pcEnPauseDepuis.
  ///
  /// In fr, this message translates to:
  /// **'En pause depuis {heure}'**
  String pcEnPauseDepuis(String heure);

  /// No description provided for @pcEnMarcheDepuis.
  ///
  /// In fr, this message translates to:
  /// **'En marche depuis {heure}'**
  String pcEnMarcheDepuis(String heure);

  /// No description provided for @pcQuand.
  ///
  /// In fr, this message translates to:
  /// **'À quelle heure ?'**
  String get pcQuand;

  /// No description provided for @pcMaintenant.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get pcMaintenant;

  /// No description provided for @pcAutreHeure.
  ///
  /// In fr, this message translates to:
  /// **'Autre heure'**
  String get pcAutreHeure;

  /// No description provided for @pcHeureFuture.
  ///
  /// In fr, this message translates to:
  /// **'Cette heure n\'est pas encore arrivée.'**
  String get pcHeureFuture;

  /// No description provided for @pcHeureAvant.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une heure après {heure} (dernier pointage).'**
  String pcHeureAvant(String heure);

  /// No description provided for @pcQuantiteBonne.
  ///
  /// In fr, this message translates to:
  /// **'Pièces bonnes faites'**
  String get pcQuantiteBonne;

  /// No description provided for @pcResteRevient.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 pièce pas faite : elle revient dans « À affecter ».} other{{n} pièces pas faites : elles reviennent dans « À affecter ».}}'**
  String pcResteRevient(int n);

  /// No description provided for @pcTerminerAide.
  ///
  /// In fr, this message translates to:
  /// **'Le temps s\'arrête. Si c\'était la dernière opération, la pièce passe à l\'étape suivante.'**
  String get pcTerminerAide;

  /// No description provided for @finLeLendemain.
  ///
  /// In fr, this message translates to:
  /// **'le lendemain'**
  String get finLeLendemain;

  /// No description provided for @rechercherTravail.
  ///
  /// In fr, this message translates to:
  /// **'N°, client, ouvrier…'**
  String get rechercherTravail;

  /// No description provided for @trouvees.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{aucune trouvée} =1{1 trouvée} other{{n} trouvées}}'**
  String trouvees(int n);

  /// No description provided for @aucunDansCetteFile.
  ///
  /// In fr, this message translates to:
  /// **'Rien ici avec cette recherche'**
  String get aucunDansCetteFile;

  /// No description provided for @suiviLimite.
  ///
  /// In fr, this message translates to:
  /// **'Les {n} pièces les plus urgentes sont affichées. Utilisez la recherche ou les filtres pour les autres.'**
  String suiviLimite(int n);

  /// No description provided for @etatNonPaye.
  ///
  /// In fr, this message translates to:
  /// **'Non payé'**
  String get etatNonPaye;

  /// No description provided for @etatPartiel.
  ///
  /// In fr, this message translates to:
  /// **'Payé en partie'**
  String get etatPartiel;

  /// No description provided for @etatPaye.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get etatPaye;

  /// No description provided for @etatPerte.
  ///
  /// In fr, this message translates to:
  /// **'En perte'**
  String get etatPerte;

  /// No description provided for @etatChequeAttente.
  ///
  /// In fr, this message translates to:
  /// **'Chèque en attente'**
  String get etatChequeAttente;

  /// No description provided for @resteAPayer.
  ///
  /// In fr, this message translates to:
  /// **'reste {montant}'**
  String resteAPayer(String montant);

  /// No description provided for @rechercherLivraison.
  ///
  /// In fr, this message translates to:
  /// **'N°, BL, client, pièce…'**
  String get rechercherLivraison;

  /// No description provided for @toutLivrer.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get toutLivrer;

  /// No description provided for @rienLivrer.
  ///
  /// In fr, this message translates to:
  /// **'Rien'**
  String get rienLivrer;

  /// No description provided for @allerEncaisser.
  ///
  /// In fr, this message translates to:
  /// **'Aller à l\'encaissement'**
  String get allerEncaisser;

  /// No description provided for @prixParPiece.
  ///
  /// In fr, this message translates to:
  /// **'Prix par pièce'**
  String get prixParPiece;

  /// No description provided for @prixQuantiteTotale.
  ///
  /// In fr, this message translates to:
  /// **'Prix pour les {n} pièces'**
  String prixQuantiteTotale(int n);

  /// No description provided for @prixTotalHt.
  ///
  /// In fr, this message translates to:
  /// **'Prix total HT (DA)'**
  String get prixTotalHt;

  /// No description provided for @prixSoitTotal.
  ///
  /// In fr, this message translates to:
  /// **'Soit {montant} HT pour les {n} pièces'**
  String prixSoitTotal(String montant, int n);

  /// No description provided for @prixSoitUnitaire.
  ///
  /// In fr, this message translates to:
  /// **'Soit {montant} HT par pièce (× {n})'**
  String prixSoitUnitaire(String montant, int n);

  /// No description provided for @rechercherAchat.
  ///
  /// In fr, this message translates to:
  /// **'Matière, fournisseur, pièce, BCF…'**
  String get rechercherAchat;

  /// No description provided for @rechercherSousTraitance.
  ///
  /// In fr, this message translates to:
  /// **'N°, client, sous-traitant…'**
  String get rechercherSousTraitance;

  /// No description provided for @rechercherDevis.
  ///
  /// In fr, this message translates to:
  /// **'N°, client, désignation…'**
  String get rechercherDevis;

  /// No description provided for @actionPointageBureau.
  ///
  /// In fr, this message translates to:
  /// **'Temps saisi au bureau (PC)'**
  String get actionPointageBureau;

  /// No description provided for @tempsNonSaisiListe.
  ///
  /// In fr, this message translates to:
  /// **'Pièces passées « sans temps » : leur coût réel est incomplet. Vérifiez leur prix en Tarification.'**
  String get tempsNonSaisiListe;

  /// No description provided for @rechercheParametres.
  ///
  /// In fr, this message translates to:
  /// **'Nom, rôle, machine…'**
  String get rechercheParametres;

  /// No description provided for @historiqueVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun mouvement pour l\'instant.'**
  String get historiqueVide;

  /// No description provided for @retirerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Retirer « {nom} » ?'**
  String retirerTitre(String nom);

  /// No description provided for @retirerArchive.
  ///
  /// In fr, this message translates to:
  /// **'Déjà utilisé : il sera archivé. Son historique reste et vous pourrez le réactiver avec « Afficher les archivés ».'**
  String get retirerArchive;

  /// No description provided for @retirerSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Jamais utilisé : il sera supprimé. Vous aurez quelques secondes pour annuler.'**
  String get retirerSupprime;

  /// No description provided for @desactiverAppareilTitre.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver « {nom} » ?'**
  String desactiverAppareilTitre(String nom);

  /// No description provided for @desactiverAppareilTexte.
  ///
  /// In fr, this message translates to:
  /// **'Cet appareil ne pourra plus se connecter tant que vous ne le réactivez pas ici.'**
  String get desactiverAppareilTexte;

  /// No description provided for @pausePremiere.
  ///
  /// In fr, this message translates to:
  /// **'Pause : début'**
  String get pausePremiere;

  /// No description provided for @pauseDerniere.
  ///
  /// In fr, this message translates to:
  /// **'Pause : fin'**
  String get pauseDerniere;

  /// No description provided for @rechercherCourt.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher…'**
  String get rechercherCourt;

  /// No description provided for @alertesAppareil.
  ///
  /// In fr, this message translates to:
  /// **'Alertes de cet ordinateur'**
  String get alertesAppareil;

  /// No description provided for @deconnexionCourt.
  ///
  /// In fr, this message translates to:
  /// **'Sortir'**
  String get deconnexionCourt;

  /// No description provided for @formeRond.
  ///
  /// In fr, this message translates to:
  /// **'Rond'**
  String get formeRond;

  /// No description provided for @formeCarre.
  ///
  /// In fr, this message translates to:
  /// **'Carré'**
  String get formeCarre;

  /// No description provided for @formeHexagone.
  ///
  /// In fr, this message translates to:
  /// **'Hexagone'**
  String get formeHexagone;

  /// No description provided for @formePlat.
  ///
  /// In fr, this message translates to:
  /// **'Plat'**
  String get formePlat;

  /// No description provided for @formeTube.
  ///
  /// In fr, this message translates to:
  /// **'Tube'**
  String get formeTube;

  /// No description provided for @formeTole.
  ///
  /// In fr, this message translates to:
  /// **'Tôle / plaque'**
  String get formeTole;

  /// No description provided for @formeAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get formeAutre;

  /// No description provided for @coteDiametre.
  ///
  /// In fr, this message translates to:
  /// **'Diamètre Ø (mm)'**
  String get coteDiametre;

  /// No description provided for @coteDiametreExt.
  ///
  /// In fr, this message translates to:
  /// **'Ø extérieur (mm)'**
  String get coteDiametreExt;

  /// No description provided for @coteCote.
  ///
  /// In fr, this message translates to:
  /// **'Côté (mm)'**
  String get coteCote;

  /// No description provided for @coteEntrePlats.
  ///
  /// In fr, this message translates to:
  /// **'Entre plats (mm)'**
  String get coteEntrePlats;

  /// No description provided for @coteLargeur.
  ///
  /// In fr, this message translates to:
  /// **'Largeur (mm)'**
  String get coteLargeur;

  /// No description provided for @coteEpaisseur.
  ///
  /// In fr, this message translates to:
  /// **'Épaisseur (mm)'**
  String get coteEpaisseur;

  /// No description provided for @dimensionLibre.
  ///
  /// In fr, this message translates to:
  /// **'Description de la dimension'**
  String get dimensionLibre;

  /// No description provided for @dimensionLibreAide.
  ///
  /// In fr, this message translates to:
  /// **'Ex. Cornière 40×40×4, brut de fonderie'**
  String get dimensionLibreAide;

  /// No description provided for @nombreDimensions.
  ///
  /// In fr, this message translates to:
  /// **'{n} dimensions'**
  String nombreDimensions(int n);

  /// No description provided for @sansMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Matière non précisée'**
  String get sansMatiere;

  /// No description provided for @stockVide.
  ///
  /// In fr, this message translates to:
  /// **'Vide'**
  String get stockVide;

  /// No description provided for @toutesLesFormes.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les formes'**
  String get toutesLesFormes;

  /// No description provided for @formeStock.
  ///
  /// In fr, this message translates to:
  /// **'Forme'**
  String get formeStock;

  /// No description provided for @rechercherMatiere.
  ///
  /// In fr, this message translates to:
  /// **'Matière, forme…'**
  String get rechercherMatiere;

  /// No description provided for @rechercherMachine.
  ///
  /// In fr, this message translates to:
  /// **'Machine, type, ouvrier…'**
  String get rechercherMachine;

  /// No description provided for @anneePrecedente.
  ///
  /// In fr, this message translates to:
  /// **'Année précédente'**
  String get anneePrecedente;

  /// No description provided for @anneeSuivante.
  ///
  /// In fr, this message translates to:
  /// **'Année suivante'**
  String get anneeSuivante;

  /// No description provided for @touteLAnnee.
  ///
  /// In fr, this message translates to:
  /// **'Toute l’année {an}'**
  String touteLAnnee(String an);

  /// No description provided for @entreDeuxDates.
  ///
  /// In fr, this message translates to:
  /// **'Du … au …'**
  String get entreDeuxDates;

  /// No description provided for @dateDeCommande.
  ///
  /// In fr, this message translates to:
  /// **'Date de commande'**
  String get dateDeCommande;

  /// No description provided for @dateDuDevis.
  ///
  /// In fr, this message translates to:
  /// **'Date du devis'**
  String get dateDuDevis;

  /// No description provided for @dateDuBl.
  ///
  /// In fr, this message translates to:
  /// **'Date du BL'**
  String get dateDuBl;

  /// No description provided for @livreeLe.
  ///
  /// In fr, this message translates to:
  /// **'Livrée le {date}'**
  String livreeLe(String date);

  /// No description provided for @archiveeLe.
  ///
  /// In fr, this message translates to:
  /// **'Archivée le {date}'**
  String archiveeLe(String date);

  /// No description provided for @commandeeLe.
  ///
  /// In fr, this message translates to:
  /// **'Commandée le {date}'**
  String commandeeLe(String date);

  /// No description provided for @commandesEnCours.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get commandesEnCours;

  /// No description provided for @commandesTerminees.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get commandesTerminees;

  /// No description provided for @commandesToutes.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get commandesToutes;

  /// No description provided for @chercherPartout.
  ///
  /// In fr, this message translates to:
  /// **'Chercher dans toutes les commandes'**
  String get chercherPartout;

  /// No description provided for @delaiPropre.
  ///
  /// In fr, this message translates to:
  /// **'Délai propre'**
  String get delaiPropre;

  /// No description provided for @delaiPropreLe.
  ///
  /// In fr, this message translates to:
  /// **'Délai : {date}'**
  String delaiPropreLe(String date);

  /// No description provided for @enTranches.
  ///
  /// In fr, this message translates to:
  /// **'Répéter en tranches'**
  String get enTranches;

  /// No description provided for @reparationCourt.
  ///
  /// In fr, this message translates to:
  /// **'Réparation'**
  String get reparationCourt;

  /// No description provided for @sectionAAffecter.
  ///
  /// In fr, this message translates to:
  /// **'Première opération'**
  String get sectionAAffecter;

  /// No description provided for @sectionOperationsSuivantes.
  ///
  /// In fr, this message translates to:
  /// **'Opérations suivantes'**
  String get sectionOperationsSuivantes;

  /// No description provided for @affecterOp.
  ///
  /// In fr, this message translates to:
  /// **'Affecter Op. {n}'**
  String affecterOp(int n);

  /// No description provided for @affecterReste.
  ///
  /// In fr, this message translates to:
  /// **'Affecter le reste ({n})'**
  String affecterReste(int n);

  /// No description provided for @affecterOpReste.
  ///
  /// In fr, this message translates to:
  /// **'Op. {op} : le reste ({n})'**
  String affecterOpReste(String op, int n);

  /// No description provided for @autresActions.
  ///
  /// In fr, this message translates to:
  /// **'Autres actions'**
  String get autresActions;

  /// No description provided for @bienDemarrerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Bien démarrer'**
  String get bienDemarrerTitre;

  /// No description provided for @bienDemarrerAide.
  ///
  /// In fr, this message translates to:
  /// **'Suivez ces étapes une fois. La carte disparaît quand tout est fait.'**
  String get bienDemarrerAide;

  /// No description provided for @bienDemarrerEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise : nom, adresse, téléphone'**
  String get bienDemarrerEntreprise;

  /// No description provided for @bienDemarrerMachines.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter vos machines'**
  String get bienDemarrerMachines;

  /// No description provided for @bienDemarrerUtilisateurs.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter les utilisateurs et leurs rôles'**
  String get bienDemarrerUtilisateurs;

  /// No description provided for @bienDemarrerTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Relier un téléphone (QR)'**
  String get bienDemarrerTelephone;

  /// No description provided for @bienDemarrerCommande.
  ///
  /// In fr, this message translates to:
  /// **'Créer la première commande'**
  String get bienDemarrerCommande;

  /// No description provided for @bienDemarrerDemo.
  ///
  /// In fr, this message translates to:
  /// **'Essayer d\'abord avec la démo'**
  String get bienDemarrerDemo;

  /// No description provided for @bienDemarrerMasquer.
  ///
  /// In fr, this message translates to:
  /// **'Masquer'**
  String get bienDemarrerMasquer;

  /// No description provided for @bienDemarrerFaites.
  ///
  /// In fr, this message translates to:
  /// **'{n} sur 5'**
  String bienDemarrerFaites(int n);

  /// No description provided for @telSuivi.
  ///
  /// In fr, this message translates to:
  /// **'Suivi'**
  String get telSuivi;

  /// No description provided for @telMonTravail.
  ///
  /// In fr, this message translates to:
  /// **'Mon travail'**
  String get telMonTravail;

  /// No description provided for @telPlus.
  ///
  /// In fr, this message translates to:
  /// **'Plus'**
  String get telPlus;

  /// No description provided for @telLectureSeule.
  ///
  /// In fr, this message translates to:
  /// **'Lecture seule : demandez au responsable le droit « Modifier » pour cet écran.'**
  String get telLectureSeule;

  /// No description provided for @telSansEcran.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte n’a pas encore d’écran sur téléphone.'**
  String get telSansEcran;

  /// No description provided for @telSansEcranAide.
  ///
  /// In fr, this message translates to:
  /// **'Le responsable l’ouvre sur le PC : Paramètres → Utilisateurs → Accès.'**
  String get telSansEcranAide;

  /// No description provided for @telHorsLigne.
  ///
  /// In fr, this message translates to:
  /// **'PC injoignable. Voici la liste de {h}.'**
  String telHorsLigne(String h);

  /// No description provided for @telHorsLigneVide.
  ///
  /// In fr, this message translates to:
  /// **'PC injoignable. Cet écran a besoin du Wi-Fi de l’atelier.'**
  String get telHorsLigneVide;

  /// No description provided for @telReponsePerdue.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réponse du PC. Appuyez encore : l’action ne sera pas faite deux fois.'**
  String get telReponsePerdue;

  /// No description provided for @telDroitRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Vous n’avez plus ce droit. Demandez au responsable.'**
  String get telDroitRefuse;

  /// No description provided for @telDejaFait.
  ///
  /// In fr, this message translates to:
  /// **'La pièce a déjà avancé (faite au PC ou sur un autre téléphone).'**
  String get telDejaFait;

  /// No description provided for @telMiseAJourPc.
  ///
  /// In fr, this message translates to:
  /// **'Mettez à jour UsiFlow sur le PC pour utiliser cet écran.'**
  String get telMiseAJourPc;

  /// No description provided for @telEnRetard.
  ///
  /// In fr, this message translates to:
  /// **'Pièces en retard ({n})'**
  String telEnRetard(int n);

  /// No description provided for @telAucunRetard.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce en retard.'**
  String get telAucunRetard;

  /// No description provided for @telMachineLibre.
  ///
  /// In fr, this message translates to:
  /// **'Libre'**
  String get telMachineLibre;

  /// No description provided for @telRien.
  ///
  /// In fr, this message translates to:
  /// **'Rien à faire ici pour l’instant.'**
  String get telRien;

  /// No description provided for @telAffecterA.
  ///
  /// In fr, this message translates to:
  /// **'Affecter à'**
  String get telAffecterA;

  /// No description provided for @telReste.
  ///
  /// In fr, this message translates to:
  /// **'Reste {n}'**
  String telReste(int n);

  /// No description provided for @telAffectee.
  ///
  /// In fr, this message translates to:
  /// **'{numero} affectée à {ouvrier}'**
  String telAffectee(String numero, String ouvrier);

  /// No description provided for @telAucuneMachine.
  ///
  /// In fr, this message translates to:
  /// **'Aucune machine disponible avec un ouvrier.'**
  String get telAucuneMachine;

  /// No description provided for @telCommentaire.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire'**
  String get telCommentaire;

  /// No description provided for @telCommentaires.
  ///
  /// In fr, this message translates to:
  /// **'Commentaires'**
  String get telCommentaires;

  /// No description provided for @telCommentaireAjoute.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire ajouté'**
  String get telCommentaireAjoute;

  /// No description provided for @telPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get telPhoto;

  /// No description provided for @telPrendrePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get telPrendrePhoto;

  /// No description provided for @telChoisirPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get telChoisirPhoto;

  /// No description provided for @telPhotoAjoutee.
  ///
  /// In fr, this message translates to:
  /// **'Photo jointe à la pièce'**
  String get telPhotoAjoutee;

  /// No description provided for @telPhotoDefaut.
  ///
  /// In fr, this message translates to:
  /// **'Photo du défaut'**
  String get telPhotoDefaut;

  /// No description provided for @telPhotoPrete.
  ///
  /// In fr, this message translates to:
  /// **'Photo prête'**
  String get telPhotoPrete;

  /// No description provided for @telPhotoImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Photo impossible. Autorisez l’appareil photo dans les réglages du téléphone.'**
  String get telPhotoImpossible;

  /// No description provided for @telControler.
  ///
  /// In fr, this message translates to:
  /// **'Contrôler'**
  String get telControler;

  /// No description provided for @telAControler.
  ///
  /// In fr, this message translates to:
  /// **'À contrôler : {n}'**
  String telAControler(int n);

  /// No description provided for @telPretes.
  ///
  /// In fr, this message translates to:
  /// **'Prêtes : {n}'**
  String telPretes(int n);

  /// No description provided for @telLivrer.
  ///
  /// In fr, this message translates to:
  /// **'Livrer'**
  String get telLivrer;

  /// No description provided for @telLivrerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer la livraison'**
  String get telLivrerTitre;

  /// No description provided for @telClientMasque.
  ///
  /// In fr, this message translates to:
  /// **'Client (nom masqué)'**
  String get telClientMasque;

  /// No description provided for @accesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Accès de {nom}'**
  String accesTitre(String nom);

  /// No description provided for @accesBouton.
  ///
  /// In fr, this message translates to:
  /// **'Accès (PC et téléphone)'**
  String get accesBouton;

  /// No description provided for @accesAide.
  ///
  /// In fr, this message translates to:
  /// **'Le rôle donne le départ. Ici, vous réglez cette personne seulement. Chaque changement est noté dans l’historique.'**
  String get accesAide;

  /// No description provided for @accesPc.
  ///
  /// In fr, this message translates to:
  /// **'Sur le PC'**
  String get accesPc;

  /// No description provided for @accesDroits.
  ///
  /// In fr, this message translates to:
  /// **'Droits particuliers'**
  String get accesDroits;

  /// No description provided for @accesTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Sur le téléphone'**
  String get accesTelephone;

  /// No description provided for @accesTelephoneAide.
  ///
  /// In fr, this message translates to:
  /// **'Tarification, Paiement et Devis montrent les prix : cachés pour tous tant que vous ne les ouvrez pas ici. Il faut aussi un code PIN.'**
  String get accesTelephoneAide;

  /// No description provided for @accesResponsable.
  ///
  /// In fr, this message translates to:
  /// **'Le responsable garde tous les droits sur le PC.'**
  String get accesResponsable;

  /// No description provided for @niveauCache.
  ///
  /// In fr, this message translates to:
  /// **'Caché'**
  String get niveauCache;

  /// No description provided for @niveauVoir.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get niveauVoir;

  /// No description provided for @niveauModifier.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get niveauModifier;

  /// No description provided for @accesCommeRole.
  ///
  /// In fr, this message translates to:
  /// **'Revenir au rôle'**
  String get accesCommeRole;

  /// No description provided for @accesEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Accès de {nom} enregistré'**
  String accesEnregistre(String nom);

  /// No description provided for @accesRegle.
  ///
  /// In fr, this message translates to:
  /// **'Accès réglé'**
  String get accesRegle;

  /// No description provided for @actionCommentaire.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire'**
  String get actionCommentaire;

  /// No description provided for @actionPhotoAjoutee.
  ///
  /// In fr, this message translates to:
  /// **'Photo ajoutée'**
  String get actionPhotoAjoutee;

  /// No description provided for @telReconnecter.
  ///
  /// In fr, this message translates to:
  /// **'Votre code PIN a changé ou la connexion est finie. Changez d’utilisateur puis entrez votre code.'**
  String get telReconnecter;

  /// No description provided for @telPinAbsent.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte n’a pas de code PIN. Le responsable l’ajoute sur le PC : Paramètres → Utilisateurs.'**
  String get telPinAbsent;

  /// No description provided for @telConnexionPc.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte se connecte par le PC : vérifiez le Wi-Fi de l’atelier.'**
  String get telConnexionPc;

  /// No description provided for @demoGrandePrete.
  ///
  /// In fr, this message translates to:
  /// **'Grande démo chargée. Pour changer de compte : déconnectez-vous, puis touchez un compte.'**
  String get demoGrandePrete;

  /// No description provided for @demoAncienne.
  ///
  /// In fr, this message translates to:
  /// **'Cette démo vient d\'une ancienne version : il lui manque les comptes du bureau ou leurs écrans sur téléphone. Rechargez-la (vos vraies données restent).'**
  String get demoAncienne;

  /// No description provided for @demoRecharger.
  ///
  /// In fr, this message translates to:
  /// **'Recharger la démo'**
  String get demoRecharger;

  /// No description provided for @telPreparer.
  ///
  /// In fr, this message translates to:
  /// **'Préparer la gamme'**
  String get telPreparer;

  /// No description provided for @telModifierGamme.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la gamme'**
  String get telModifierGamme;

  /// No description provided for @telEnvoyerSuite.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer à l’étape suivante'**
  String get telEnvoyerSuite;

  /// No description provided for @telEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'{numero} envoyée à l’étape suivante'**
  String telEnvoyee(String numero);

  /// No description provided for @telSansGamme.
  ///
  /// In fr, this message translates to:
  /// **'Aucune opération notée : l’atelier ne saura pas quoi faire. Envoyer quand même ?'**
  String get telSansGamme;

  /// No description provided for @telPhotoPlan.
  ///
  /// In fr, this message translates to:
  /// **'Photo du plan'**
  String get telPhotoPlan;

  /// No description provided for @telPhotoPiece.
  ///
  /// In fr, this message translates to:
  /// **'Photo de la pièce'**
  String get telPhotoPiece;

  /// No description provided for @telPlanAjoute.
  ///
  /// In fr, this message translates to:
  /// **'Plan ajouté à la pièce'**
  String get telPlanAjoute;

  /// No description provided for @telModifiee.
  ///
  /// In fr, this message translates to:
  /// **'La pièce a été modifiée au PC ou par un collègue pendant votre saisie.'**
  String get telModifiee;

  /// No description provided for @telOperationN.
  ///
  /// In fr, this message translates to:
  /// **'Opération {n}'**
  String telOperationN(int n);

  /// No description provided for @telMatierePrete.
  ///
  /// In fr, this message translates to:
  /// **'Matière prête'**
  String get telMatierePrete;

  /// No description provided for @telMotifRetour.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi la renvoyer ?'**
  String get telMotifRetour;

  /// No description provided for @telPlusOptions.
  ///
  /// In fr, this message translates to:
  /// **'Plus de réglages'**
  String get telPlusOptions;

  /// No description provided for @telQueFaire.
  ///
  /// In fr, this message translates to:
  /// **'Que faire ?'**
  String get telQueFaire;

  /// No description provided for @loginChoisirNom.
  ///
  /// In fr, this message translates to:
  /// **'Choisir mon nom dans la liste'**
  String get loginChoisirNom;

  /// No description provided for @loginChercherNom.
  ///
  /// In fr, this message translates to:
  /// **'Chercher un nom…'**
  String get loginChercherNom;

  /// No description provided for @demoIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Le chargement de la démo s\'est arrêté avant la fin : elle est vide ou incomplète. Rechargez-la d\'un clic.'**
  String get demoIncomplete;

  /// No description provided for @demoEchec.
  ///
  /// In fr, this message translates to:
  /// **'La démo n\'a pas pu être chargée ou retirée : {erreur}'**
  String demoEchec(String erreur);

  /// No description provided for @demoAvecTravail.
  ///
  /// In fr, this message translates to:
  /// **'De vraies commandes existent : retirez la démo pour ne pas la mélanger à votre travail. Vos commandes ne seront pas touchées.'**
  String get demoAvecTravail;

  /// No description provided for @telPersonnes.
  ///
  /// In fr, this message translates to:
  /// **'Personnes'**
  String get telPersonnes;

  /// No description provided for @telClientsMasques.
  ///
  /// In fr, this message translates to:
  /// **'Le nom des clients est caché pour ce compte.'**
  String get telClientsMasques;

  /// No description provided for @telLicenceExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Licence expirée : plus de nouvelle commande ni de devis.'**
  String get telLicenceExpiree;

  /// No description provided for @telChoisirClient.
  ///
  /// In fr, this message translates to:
  /// **'Choisir le client'**
  String get telChoisirClient;

  /// No description provided for @telDateLivraison.
  ///
  /// In fr, this message translates to:
  /// **'Date de livraison'**
  String get telDateLivraison;

  /// No description provided for @telPourquoiDelai.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi le délai change ?'**
  String get telPourquoiDelai;

  /// No description provided for @telChangerDelai.
  ///
  /// In fr, this message translates to:
  /// **'Changer le délai'**
  String get telChangerDelai;

  /// No description provided for @telEnregistrerEnvoyer.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer et envoyer'**
  String get telEnregistrerEnvoyer;

  /// No description provided for @telEnregistrerSeul.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer sans envoyer'**
  String get telEnregistrerSeul;

  /// No description provided for @telCommandeCreee.
  ///
  /// In fr, this message translates to:
  /// **'Commande {numero} créée'**
  String telCommandeCreee(String numero);

  /// No description provided for @telPieceN.
  ///
  /// In fr, this message translates to:
  /// **'Pièce {n}'**
  String telPieceN(int n);

  /// No description provided for @telReparation.
  ///
  /// In fr, this message translates to:
  /// **'Réparation d’une pièce du client'**
  String get telReparation;

  /// No description provided for @telStockEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Stock enregistré : {q}'**
  String telStockEnregistre(String q);

  /// No description provided for @telQuantiteDepart.
  ///
  /// In fr, this message translates to:
  /// **'Quantité de départ'**
  String get telQuantiteDepart;

  /// No description provided for @telAvecSousTraitant.
  ///
  /// In fr, this message translates to:
  /// **'Chez les sous-traitants'**
  String get telAvecSousTraitant;

  /// No description provided for @telPrixFixe.
  ///
  /// In fr, this message translates to:
  /// **'Prix fixé pour {numero}'**
  String telPrixFixe(String numero);

  /// No description provided for @telAucunPaiement.
  ///
  /// In fr, this message translates to:
  /// **'Tout est payé.'**
  String get telAucunPaiement;

  /// No description provided for @telResteTotal.
  ///
  /// In fr, this message translates to:
  /// **'Reste à encaisser : {montant}'**
  String telResteTotal(String montant);

  /// No description provided for @telPayeSur.
  ///
  /// In fr, this message translates to:
  /// **'Payé : {paye} sur {montant}'**
  String telPayeSur(String paye, String montant);

  /// No description provided for @telEcheanceCheque.
  ///
  /// In fr, this message translates to:
  /// **'Date du chèque'**
  String get telEcheanceCheque;

  /// No description provided for @telCalculerPrix.
  ///
  /// In fr, this message translates to:
  /// **'Proposer le prix'**
  String get telCalculerPrix;

  /// No description provided for @telDevisCree.
  ///
  /// In fr, this message translates to:
  /// **'Devis {numero} créé'**
  String telDevisCree(String numero);

  /// No description provided for @telAPreparer.
  ///
  /// In fr, this message translates to:
  /// **'Prêt à partir'**
  String get telAPreparer;

  /// No description provided for @telPiecesDuClient.
  ///
  /// In fr, this message translates to:
  /// **'Déjà faites pour ce client'**
  String get telPiecesDuClient;

  /// No description provided for @telSansPin.
  ///
  /// In fr, this message translates to:
  /// **'Pas de code PIN : ne peut pas encore entrer sur le téléphone.'**
  String get telSansPin;

  /// No description provided for @telReglerAcces.
  ///
  /// In fr, this message translates to:
  /// **'Régler les accès'**
  String get telReglerAcces;

  /// No description provided for @accesMontrePrix.
  ///
  /// In fr, this message translates to:
  /// **'montre les prix'**
  String get accesMontrePrix;

  /// No description provided for @pcAMettreAJour.
  ///
  /// In fr, this message translates to:
  /// **'Le PC a encore la version {pc} : installez la {ici} sur le PC aussi.'**
  String pcAMettreAJour(String pc, String ici);

  /// No description provided for @appareilAMettreAJour.
  ///
  /// In fr, this message translates to:
  /// **'Le PC a la version {pc} : mettez à jour cet appareil (version {ici}).'**
  String appareilAMettreAJour(String pc, String ici);

  /// No description provided for @tuileAAffecterDetail.
  ///
  /// In fr, this message translates to:
  /// **'{n} sans machine · {total} opérations suivantes'**
  String tuileAAffecterDetail(int n, int total);

  /// No description provided for @compteBl.
  ///
  /// In fr, this message translates to:
  /// **'{n} BL'**
  String compteBl(int n);

  /// No description provided for @ratees.
  ///
  /// In fr, this message translates to:
  /// **'{n} pièce(s)'**
  String ratees(int n);

  /// No description provided for @erreurQuantiteMax.
  ///
  /// In fr, this message translates to:
  /// **'{piece} : {n} au maximum'**
  String erreurQuantiteMax(String piece, int n);

  /// No description provided for @prixRebutDeduit.
  ///
  /// In fr, this message translates to:
  /// **'{n} pièce(s) en rebut, non livrée(s) : le prix est pour les {total} bonnes.'**
  String prixRebutDeduit(int n, int total);

  /// No description provided for @telChoisirOuvrier.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez l’ouvrier'**
  String get telChoisirOuvrier;

  /// No description provided for @telAucunOuvrierAide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun ouvrier ne sait travailler sur cette machine. Choisissez une autre machine, ou ajoutez-la à un ouvrier dans Paramètres, sur le PC.'**
  String get telAucunOuvrierAide;

  /// No description provided for @telBonjour.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {nom}'**
  String telBonjour(String nom);

  /// No description provided for @telAutresRoles.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 autre rôle} other{{n} autres rôles}}'**
  String telAutresRoles(int n);

  /// No description provided for @telAccueil.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get telAccueil;

  /// No description provided for @telMesEcrans.
  ///
  /// In fr, this message translates to:
  /// **'Mes écrans'**
  String get telMesEcrans;

  /// No description provided for @telMesEcransAide.
  ///
  /// In fr, this message translates to:
  /// **'Seulement ce qui vous est ouvert'**
  String get telMesEcransAide;

  /// No description provided for @telScanner.
  ///
  /// In fr, this message translates to:
  /// **'Scanner'**
  String get telScanner;

  /// No description provided for @telConnecte.
  ///
  /// In fr, this message translates to:
  /// **'Connecté'**
  String get telConnecte;

  /// No description provided for @telAEnvoyer.
  ///
  /// In fr, this message translates to:
  /// **'{n} à envoyer'**
  String telAEnvoyer(int n);

  /// No description provided for @telChercherPiece.
  ///
  /// In fr, this message translates to:
  /// **'Chercher une pièce, un client…'**
  String get telChercherPiece;

  /// No description provided for @telChercherPieceSeule.
  ///
  /// In fr, this message translates to:
  /// **'Chercher une pièce…'**
  String get telChercherPieceSeule;

  /// No description provided for @telAFaire.
  ///
  /// In fr, this message translates to:
  /// **'À faire maintenant'**
  String get telAFaire;

  /// No description provided for @telToutFait.
  ///
  /// In fr, this message translates to:
  /// **'Rien n’attend. Tout est à jour.'**
  String get telToutFait;

  /// No description provided for @telRetards.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get telRetards;

  /// No description provided for @telPlusAncienne.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{la plus ancienne : 1 jour} other{la plus ancienne : {n} jours}}'**
  String telPlusAncienne(int n);

  /// No description provided for @telTitreAffectation.
  ///
  /// In fr, this message translates to:
  /// **'À affecter'**
  String get telTitreAffectation;

  /// No description provided for @telAideAffectation.
  ///
  /// In fr, this message translates to:
  /// **'prêtes, sans machine'**
  String get telAideAffectation;

  /// No description provided for @telTitrePreparation.
  ///
  /// In fr, this message translates to:
  /// **'À préparer'**
  String get telTitrePreparation;

  /// No description provided for @telAidePreparation.
  ///
  /// In fr, this message translates to:
  /// **'plan, gamme, brut'**
  String get telAidePreparation;

  /// No description provided for @telTitreAchats.
  ///
  /// In fr, this message translates to:
  /// **'À acheter'**
  String get telTitreAchats;

  /// No description provided for @telAideAchats.
  ///
  /// In fr, this message translates to:
  /// **'matière manquante'**
  String get telAideAchats;

  /// No description provided for @telTitreControle.
  ///
  /// In fr, this message translates to:
  /// **'À contrôler'**
  String get telTitreControle;

  /// No description provided for @telAideControle.
  ///
  /// In fr, this message translates to:
  /// **'finies par les ouvriers'**
  String get telAideControle;

  /// No description provided for @telTitreLivraison.
  ///
  /// In fr, this message translates to:
  /// **'À livrer'**
  String get telTitreLivraison;

  /// No description provided for @telAideLivraison.
  ///
  /// In fr, this message translates to:
  /// **'contrôlées, prêtes'**
  String get telAideLivraison;

  /// No description provided for @telTitreCommandes.
  ///
  /// In fr, this message translates to:
  /// **'Commandes à valider'**
  String get telTitreCommandes;

  /// No description provided for @telAideCommandes.
  ///
  /// In fr, this message translates to:
  /// **'pas encore envoyées à l’atelier'**
  String get telAideCommandes;

  /// No description provided for @telTitreSousTraitance.
  ///
  /// In fr, this message translates to:
  /// **'Sous-traitance'**
  String get telTitreSousTraitance;

  /// No description provided for @telAideSousTraitance.
  ///
  /// In fr, this message translates to:
  /// **'à envoyer, ou retour en retard'**
  String get telAideSousTraitance;

  /// No description provided for @telTitreTarification.
  ///
  /// In fr, this message translates to:
  /// **'Prix à fixer'**
  String get telTitreTarification;

  /// No description provided for @telAideTarification.
  ///
  /// In fr, this message translates to:
  /// **'contrôlées, sans prix'**
  String get telAideTarification;

  /// No description provided for @telTitrePaiement.
  ///
  /// In fr, this message translates to:
  /// **'À encaisser'**
  String get telTitrePaiement;

  /// No description provided for @telAidePaiement.
  ///
  /// In fr, this message translates to:
  /// **'bons de livraison pas payés'**
  String get telAidePaiement;

  /// No description provided for @telAtelierMaintenant.
  ///
  /// In fr, this message translates to:
  /// **'Atelier en ce moment'**
  String get telAtelierMaintenant;

  /// No description provided for @telEnMarche.
  ///
  /// In fr, this message translates to:
  /// **'en marche'**
  String get telEnMarche;

  /// No description provided for @telEnPauseMin.
  ///
  /// In fr, this message translates to:
  /// **'en pause'**
  String get telEnPauseMin;

  /// No description provided for @telLibres.
  ///
  /// In fr, this message translates to:
  /// **'libres'**
  String get telLibres;

  /// No description provided for @telEnPanne.
  ///
  /// In fr, this message translates to:
  /// **'en panne'**
  String get telEnPanne;

  /// No description provided for @telGroupeAtelier.
  ///
  /// In fr, this message translates to:
  /// **'Atelier'**
  String get telGroupeAtelier;

  /// No description provided for @telGroupeCommandes.
  ///
  /// In fr, this message translates to:
  /// **'Commandes et matière'**
  String get telGroupeCommandes;

  /// No description provided for @telGroupeArgent.
  ///
  /// In fr, this message translates to:
  /// **'Argent'**
  String get telGroupeArgent;

  /// No description provided for @telGroupeReglages.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get telGroupeReglages;

  /// No description provided for @telRetardJours.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{En retard de 1 jour} other{En retard de {n} jours}}'**
  String telRetardJours(int n);

  /// No description provided for @telAujourdhui.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get telAujourdhui;

  /// No description provided for @telDansJours.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Dans 1 jour} other{Dans {n} jours}}'**
  String telDansJours(int n);

  /// No description provided for @telNbPieces.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 pièce} other{{n} pièces}}'**
  String telNbPieces(int n);

  /// No description provided for @telPlanJoint.
  ///
  /// In fr, this message translates to:
  /// **'Plan joint'**
  String get telPlanJoint;

  /// No description provided for @telPiecesMot.
  ///
  /// In fr, this message translates to:
  /// **'pièces'**
  String get telPiecesMot;

  /// No description provided for @telMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{n} min'**
  String telMinutes(int n);

  /// No description provided for @telParPiece.
  ///
  /// In fr, this message translates to:
  /// **'par pièce'**
  String get telParPiece;

  /// No description provided for @telEnsuite.
  ///
  /// In fr, this message translates to:
  /// **'Ensuite'**
  String get telEnsuite;

  /// No description provided for @telMinutesTexte.
  ///
  /// In fr, this message translates to:
  /// **'{m} min'**
  String telMinutesTexte(String m);

  /// No description provided for @demoMasqueeTravail.
  ///
  /// In fr, this message translates to:
  /// **'Masqué : {n} commande(s) en cours. Le mode démo revient quand elles sont terminées ou annulées, pour ne pas se mélanger à votre travail.'**
  String demoMasqueeTravail(int n);

  /// No description provided for @pinSansTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Vide : sans téléphone, fiche papier'**
  String get pinSansTelephone;

  /// No description provided for @receptionFournisseurTitre.
  ///
  /// In fr, this message translates to:
  /// **'Réception de la matière'**
  String get receptionFournisseurTitre;

  /// No description provided for @auMaximum.
  ///
  /// In fr, this message translates to:
  /// **'{n} au maximum'**
  String auMaximum(int n);

  /// No description provided for @tropRecues.
  ///
  /// In fr, this message translates to:
  /// **'{recues} saisies, mais seulement {envoyees} envoyées'**
  String tropRecues(int recues, int envoyees);

  /// No description provided for @remiseTropGrande.
  ///
  /// In fr, this message translates to:
  /// **'La remise dépasse le total du BL'**
  String get remiseTropGrande;

  /// No description provided for @controleReste.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{{n} acceptée} other{{n} acceptées}}, {m, plural, =1{{m} reste à contrôler} other{{m} restent à contrôler}}'**
  String controleReste(int n, int m);

  /// No description provided for @photoDu.
  ///
  /// In fr, this message translates to:
  /// **'Photo du {date}'**
  String photoDu(String date);

  /// No description provided for @voirPhotos.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Voir la photo} other{Voir les {n} photos}}'**
  String voirPhotos(int n);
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
