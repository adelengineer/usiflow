/// Toutes les constantes réglables d'UsiFlow, au même endroit.
///
/// Règle de maintenance : une valeur qui peut changer (durée, port, bornes…)
/// vit ici et nulle part ailleurs. Les listes métier modifiables par l'atelier
/// (motifs, étapes, priorités…) ne sont PAS ici : elles sont en base et se
/// modifient depuis Paramètres.
abstract final class AppConfig {
  /// Nom du produit (affiché dans la barre latérale et les titres).
  static const String nomProduit = 'UsiFlow';

  /// Version du protocole réseau Serveur ↔ appareils. Un appareil dont la
  /// version diffère doit être mis à jour avant de synchroniser.
  static const int versionProtocole = 1;

  // ---------------------------------------------------------------- Réseau
  /// Port TCP du Serveur sur le réseau local de l'atelier.
  static const int portServeur = 8742;

  /// Recherche automatique du Serveur sur le Wi-Fi (UDP).
  static const int portDecouverte = 8743;

  /// Délai maximal d'une requête vers le Serveur.
  static const Duration delaiRequete = Duration(seconds: 8);

  /// Téléchargement d'un plan (PDF scanné de plusieurs Mo sur Wi-Fi faible).
  static const Duration delaiTelechargement = Duration(seconds: 90);

  /// Intervalle de synchronisation automatique des appareils.
  static const Duration intervalleSynchronisation = Duration(seconds: 20);

  /// Nombre de lignes maximum par table et par page de synchronisation.
  static const int tailleLotSynchronisation = 500;

  /// Lignes au plus par table et par page envoyée PAR le Serveur (1ère synchro d'un poste :
  /// moins de pages, moins d'allers-retours).
  static const int tailleLotTirage = 2000;

  /// Après une restauration du Serveur : délai pendant lequel les appareils peuvent lui
  /// rendre les lignes qu'il a perdues (R1), et ancienneté des lignes renvoyées.
  static const Duration dureeRenvoiRestauration = Duration(days: 3);

  /// J1 — travail pas envoyé depuis plus longtemps : bandeau rouge sur l'appareil.
  static const Duration alerteNonEnvoye = Duration(minutes: 15);

  /// J1 — appareil actif pas synchronisé depuis plus longtemps : alerte au PC.
  static const Duration alerteAppareilMuet = Duration(hours: 2);

  /// J4 — le téléphone ne reçoit pas les pièces archivées depuis plus longtemps.
  static const Duration historiqueTelephone = Duration(days: 30);

  /// Durée de validité d'un code d'appairage affiché sur le Serveur.
  static const Duration validiteCodeAppairage = Duration(minutes: 10);

  // -------------------------------------------------------------- Sécurité
  /// Longueur du PIN des téléphones (cahier des charges : 4 chiffres).
  static const int longueurPin = 4;

  /// Longueur minimale d'un mot de passe PC.
  static const int longueurMinMotDePasse = 6;

  /// Échecs de connexion autorisés avant verrouillage temporaire.
  static const int echecsAvantVerrouillage = 5;

  /// Durée du verrouillage après trop d'échecs.
  static const Duration dureeVerrouillage = Duration(minutes: 5);

  /// Itérations PBKDF2-HMAC-SHA256 pour les mots de passe PC.
  static const int iterationsMotDePasse = 120000;

  /// Itérations PBKDF2 pour les PIN (téléphones modestes : calcul plus court ;
  /// la vraie protection d'un PIN à 4 chiffres est le verrouillage).
  static const int iterationsPin = 30000;

  // ------------------------------------------------------------- Interface
  /// Durée du bandeau « Annuler » après chaque action (avant Retour arrière).
  static const Duration dureeAnnuler = Duration(seconds: 8);

  /// Durée d'un message sans bouton.
  static const Duration dureeMessage = Duration(seconds: 5);

  /// Largeur en dessous de laquelle l'interface bureau passe en mise en page compacte.
  static const double largeurCompacte = 900;

  /// Largeur sans le menu à partir de laquelle les alertes tiennent à côté de la recherche.
  static const double largeurAlertesEnLigne = 1600;

  /// Nombre de résultats affichés dans la recherche globale.
  static const int resultatsRecherche = 8;

  // ------------------------------------------------------- Sauvegarde / n°
  /// Nombre de sauvegardes quotidiennes conservées par défaut (modifiable dans Paramètres).
  static const int sauvegardesConservees = 7;

  /// Contrôle de santé : place libre (octets) sous laquelle on prévient, puis on alerte en rouge.
  static const int espaceDisqueAttention = 2 * 1024 * 1024 * 1024;
  static const int espaceDisqueDanger = 500 * 1024 * 1024;

  /// Contrôle de santé refait pendant que l'application reste ouverte.
  static const Duration intervalleControleSante = Duration(hours: 6);

  /// Alerte « bientôt en retard » : jours avant le délai (modifiable dans Paramètres → Entreprise).
  static const int alerteDelaiJours = 2;

  /// Prix de la licence annuelle (décision d'Adel 2026-12-11), affiché dans Paramètres → Licence.
  static const String prixLicenceAnnuelle = '80 000';

  /// Préfixes de numérotation par défaut (modifiables dans Paramètres).
  static const String prefixeCommande = 'CMD';
  static const String prefixeBonLivraison = 'BL';
  static const String prefixeFacture = 'FAC';
  static const String prefixeDevis = 'DEV';

  /// Nombre de chiffres de la séquence annuelle : CMD-2026-00123.
  static const int chiffresSequence = 5;

  /// Nombre de chiffres du numéro de ligne de pièce : CMD-2026-00123-02.
  static const int chiffresLignePiece = 2;

  /// Nom du fichier de base de données (dans le dossier de l'application).
  static const String nomBaseDeDonnees = 'usiflow';
}
