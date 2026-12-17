import 'package:drift/drift.dart';

import 'commun.dart';
import 'reference.dart';

// Flux de production : commande → pièce → lots → opérations → affectations → pointages.
// Cœur du suivi (§ 6) : Pièce (quoi), Opération/Affectation (où, qui), Pointage (quand, combien).

/// Pièce déjà fabriquée pour une société : source des suggestions à la commande.
@TableIndex(name: 'idx_article_client', columns: {#clientId, #designation})
class ArticlesClient extends Table with ColonnesSync {
  @override
  String get tableName => 'article_client';

  TextColumn get clientId => text().references(Clients, #id)();
  TextColumn get designation => text()();
  TextColumn get reference => text().nullable()();
  TextColumn get matiereId => text().nullable().references(Matieres, #id)();
  TextColumn get brut => text().nullable()();

  /// Gamme type (JSON : liste d'opérations) copiée dans une nouvelle pièce.
  TextColumn get gammeType => text().nullable()();
  TextColumn get photoFichier => text().nullable()();
}

/// Plan (PDF) ou photo, avec indice de révision (A, B, …). L'ancien reste conservé.
@TableIndex(name: 'idx_plan_article', columns: {#articleClientId})
@TableIndex(name: 'idx_plan_piece', columns: {#pieceId})
class Plans extends Table with ColonnesSync {
  @override
  String get tableName => 'plan';

  TextColumn get articleClientId => text().nullable().references(ArticlesClient, #id)();

  /// Pièce à laquelle le fichier a été joint (v3). Les fichiers CAO restent attachés à la pièce
  /// sans devenir son plan affiché.
  TextColumn get pieceId => text().nullable()();

  /// Nom du fichier tel qu'il a été choisi (v3), pour l'export et le téléchargement.
  TextColumn get nomOriginal => text().nullable()();

  /// Chemin relatif du fichier dans le dossier des plans (hors base de données).
  TextColumn get fichier => text()();

  /// `pdf`, `image` ou `cao` (DXF, DWG, STEP… : à ouvrir avec le logiciel du PC).
  TextColumn get typeFichier => text()();
  TextColumn get miniature => text().nullable()();
  TextColumn get indice => text().withDefault(const Constant('A'))();
  DateTimeColumn get date => dateTime()();
}

@TableIndex(name: 'idx_commande_client', columns: {#clientId})
@TableIndex(name: 'idx_commande_delai', columns: {#delai})
@TableIndex(name: 'idx_commande_date', columns: {#dateCommande})
@TableIndex(name: 'idx_commande_rev', columns: {#rev})
class Commandes extends Table with ColonnesSync {
  @override
  String get tableName => 'commande';

  /// Numéro définitif (CMD-2026-00123), attribué par le Serveur uniquement.
  TextColumn get numero => text().nullable().unique()();

  /// Numéro provisoire d'une commande créée hors ligne.
  TextColumn get numeroProvisoire => text().nullable()();
  TextColumn get clientId => text().references(Clients, #id)();
  TextColumn get contactId => text().nullable().references(ClientContacts, #id)();
  DateTimeColumn get dateCommande => dateTime()();
  DateTimeColumn get delai => dateTime()();

  /// Matière fournie par le client : Achats est sauté et la matière n'est pas comptée.
  BoolColumn get matiereClient => boolean().withDefault(const Constant(false))();

  /// `active`, `modifiee`, `annulee`.
  TextColumn get statut => text().withDefault(const Constant('active'))();
  TextColumn get motifAnnulation => text().nullable()();
  TextColumn get creeParId => text().nullable().references(Utilisateurs, #id)();

  /// v13 — C3 : N° du bon de commande du client (arrive souvent après l'appel) et son
  /// fichier (PDF / photo, chemin relatif au dossier Plans). Imprimé sur le BL et la facture.
  TextColumn get bcClient => text().nullable()();
  TextColumn get bcClientFichier => text().nullable()();

  /// v13 — C8 : commande ouverte (cadre) : une quantité totale livrée par tranches,
  /// chaque tranche est une ligne avec son propre délai.
  BoolColumn get ouverte => boolean().withDefault(const Constant(false))();
}

@TableIndex(name: 'idx_piece_etape', columns: {#etapeActuelle})
@TableIndex(name: 'idx_piece_commande', columns: {#commandeId})
@TableIndex(name: 'idx_piece_designation', columns: {#designation})
@TableIndex(name: 'idx_piece_statut', columns: {#statut})
@TableIndex(name: 'idx_piece_rev', columns: {#rev})
class Pieces extends Table with ColonnesSync {
  @override
  String get tableName => 'piece';

  /// CMD-2026-00123-02 (null tant que la commande a un numéro provisoire).
  TextColumn get numero => text().nullable().unique()();
  TextColumn get commandeId => text().references(Commandes, #id)();
  IntColumn get ligne => integer()();
  TextColumn get articleClientId => text().nullable().references(ArticlesClient, #id)();
  TextColumn get designation => text()();
  TextColumn get reference => text().nullable()();

  /// Quantité commandée (pièces).
  IntColumn get quantite => integer()();

  /// Code de l'étape la plus en amont où se trouve la pièce (les lots peuvent être ailleurs).
  TextColumn get etapeActuelle => text().withDefault(const Constant('commande'))();
  TextColumn get planId => text().nullable().references(Plans, #id)();
  TextColumn get photoFichier => text().nullable()();
  TextColumn get matiereId => text().nullable().references(Matieres, #id)();

  /// Brut en texte libre, ex. « Ø50 × 120 mm ».
  TextColumn get brut => text().nullable()();
  BoolColumn get matiereDisponible => boolean().withDefault(const Constant(false))();

  /// Code du niveau de priorité.
  TextColumn get priorite => text().withDefault(const Constant('normale'))();

  /// `100` (contrôle 100 %) ou `echantillon`.
  TextColumn get modeControle => text().withDefault(const Constant('100'))();
  BoolColumn get tempsNonSaisi => boolean().withDefault(const Constant(false))();
  IntColumn get quantiteFaite => integer().withDefault(const Constant(0))();
  IntColumn get quantiteAcceptee => integer().withDefault(const Constant(0))();
  IntColumn get quantiteLivree => integer().withDefault(const Constant(0))();

  /// v9 — Pièces à refaire en plus de [quantite] (rebut au contrôle ou à la machine,
  /// retour client) : la fabrication vise quantite + quantiteARefaire.
  IntColumn get quantiteARefaire => integer().withDefault(const Constant(0))();

  /// v11 — Lancée avec une partie de la matière seulement (elle arrive par lots) :
  /// la fabrication ne vise que ce nombre ; null = toute la quantité.
  IntColumn get quantiteLancee => integer().nullable()();

  /// v12 — Réparation / modification d'une pièce apportée par le client (sans plan
  /// souvent) : pas d'achat de matière ; état noté à la réception.
  BoolColumn get reparation => boolean().withDefault(const Constant(false))();
  TextColumn get etatReception => text().nullable()();

  /// v13 — C4 : délai propre à la ligne (null = délai de la commande).
  DateTimeColumn get delai => dateTime().nullable()();

  /// v13 — D4 / R3 : prix unitaire convenu (devis accepté, prix fixe) : proposé en premier en Tarification.
  RealColumn get prixConvenu => real().nullable()();

  /// v14 — L2 : pièces revenues du client et refaites / retouchées : relivrées sans
  /// être facturées une 2e fois (ligne de BL à 0 DA).
  IntColumn get quantiteSansFacture => integer().withDefault(const Constant(0))();

  /// Prix final en DA, écrit par une personne (la méthode ne fait que proposer).
  RealColumn get prixFinal => real().nullable()();

  /// `active`, `annulee`, `rebut`, `archivee`, `hors_atelier`.
  TextColumn get statut => text().withDefault(const Constant('active'))();
}

/// Lot : partie d'une pièce qui avance séparément (30 sur 50 passent au fraisage…).
@TableIndex(name: 'idx_lot_piece', columns: {#pieceId})
@TableIndex(name: 'idx_lot_etape', columns: {#etape})
class Lots extends Table with ColonnesSync {
  @override
  String get tableName => 'lot';

  TextColumn get pieceId => text().references(Pieces, #id)();
  IntColumn get quantite => integer()();
  TextColumn get etape => text()();
  TextColumn get operationActuelleId => text().nullable()();
}

/// Opération de la gamme (Op.10 tournage, Op.20 fraisage…).
@TableIndex(name: 'idx_operation_piece', columns: {#pieceId, #ordre})
class Operations extends Table with ColonnesSync {
  @override
  String get tableName => 'operation';

  TextColumn get pieceId => text().references(Pieces, #id)();
  IntColumn get ordre => integer()();
  TextColumn get description => text()();

  /// Type de machine requis (même vocabulaire que `machine.type`).
  TextColumn get typeMachine => text().nullable()();

  /// Temps ESTIMÉ par pièce pour cette opération, en minutes (v5, optionnel) :
  /// sert à « estimé vs réel » et à la performance du TRS.
  RealColumn get minutesEstimees => real().nullable()();

  /// `a_faire`, `en_cours`, `terminee`.
  TextColumn get statut => text().withDefault(const Constant('a_faire'))();

  /// v9 — Contrôle de la 1ère pièce : l'ouvrier fait une pièce, le contrôleur la
  /// valide, puis la série continue.
  BoolColumn get controlePremiere => boolean().withDefault(const Constant(false))();

  /// v9 — Contrôle après cette opération (avant la suivante), ex. après tournage.
  BoolColumn get controleApres => boolean().withDefault(const Constant(false))();

  /// v10 — Nature : `usinage`, `traitement_thermique`, `traitement_surface`… ou un
  /// type ajouté par l'atelier (Paramètres → Types d'opération).
  TextColumn get nature => text().withDefault(const Constant('usinage'))();

  /// v10 — Faite hors de l'atelier, chez un sous-traitant (pas de machine, pas
  /// d'ouvrier) : envoi puis réception dans l'écran Sous-traitance.
  BoolColumn get externe => boolean().withDefault(const Constant(false))();

  /// v10 — Sous-traitant prévu (proposé à l'envoi).
  TextColumn get fournisseur => text().nullable()();
}

/// Affectation : (opération, lot) → machine + ouvrier + rang dans la file.
/// Une opération peut être répartie sur plusieurs machines (250 + 250).
@TableIndex(name: 'idx_affectation_machine', columns: {#machineId, #statut, #rangFile})
@TableIndex(name: 'idx_affectation_ouvrier', columns: {#ouvrierId, #statut})
@TableIndex(name: 'idx_affectation_operation', columns: {#operationId})
@TableIndex(name: 'idx_affectation_rev', columns: {#rev})
class Affectations extends Table with ColonnesSync {
  @override
  String get tableName => 'affectation';

  TextColumn get operationId => text().references(Operations, #id)();
  TextColumn get lotId => text().nullable().references(Lots, #id)();
  TextColumn get machineId => text().references(Machines, #id)();
  TextColumn get ouvrierId => text().nullable().references(Utilisateurs, #id)();
  IntColumn get quantite => integer()();

  /// Position dans la file de la machine (1 = en tête).
  IntColumn get rangFile => integer()();

  /// `en_file`, `en_cours`, `terminee`, `retiree`, `transferee`.
  TextColumn get statut => text().withDefault(const Constant('en_file'))();

  /// Affectation de retouche après rejet (temps compté séparément).
  BoolColumn get retouche => boolean().withDefault(const Constant(false))();

  /// v9 — Contrôle de la 1ère pièce : null (pas demandé ou pas encore), `attente`,
  /// `validee`, `refusee`.
  TextColumn get premiereStatut => text().nullable()();
}

/// Pointage : AJOUT seulement, jamais modifié (pas de conflit de synchronisation).
/// Une correction = nouvelle ligne qui référence la ligne corrigée.
@TableIndex(name: 'idx_pointage_affectation', columns: {#affectationId, #horodatage})
@TableIndex(name: 'idx_pointage_ouvrier', columns: {#ouvrierId, #horodatage})
@TableIndex(name: 'idx_pointage_rev', columns: {#rev})
class Pointages extends Table with ColonnesSync {
  @override
  String get tableName => 'pointage';

  TextColumn get affectationId => text().references(Affectations, #id)();
  TextColumn get ouvrierId => text().references(Utilisateurs, #id)();

  /// `reglage` (v9 : mise en route de la machine), `debut`, `pause`, `reprise`, `fin`.
  TextColumn get type => text()();
  TextColumn get motifPauseId => text().nullable().references(Motifs, #id)();

  /// Horodatage à la seconde, pris sur l'appareil (comparé à l'heure du Serveur à la synchro).
  DateTimeColumn get horodatage => dateTime()();
  IntColumn get quantiteFaite => integer().nullable()();
  TextColumn get note => text().nullable()();

  /// Ligne corrigée par cette ligne (correction depuis le PC, reste visible).
  TextColumn get corrigeLigneId => text().nullable()();
  TextColumn get corrigeParId => text().nullable().references(Utilisateurs, #id)();

  /// `application`, `fiche_suiveuse`, `pc`.
  TextColumn get source => text().withDefault(const Constant('application'))();
  TextColumn get saisiParId => text().nullable().references(Utilisateurs, #id)();

  /// Hors des horaires de travail : « à vérifier ».
  BoolColumn get aVerifier => boolean().withDefault(const Constant(false))();

  /// v9 — FIN : pièces ratées sur la machine (outil cassé, erreur de réglage), en
  /// plus des bonnes ([quantiteFaite]) ; elles sont à refaire.
  IntColumn get quantiteRebut => integer().nullable()();
  TextColumn get motifRebut => text().nullable()();

  /// v16 — J6 : FIN d'une opération qui déclare PLUS de pièces que l'opération précédente
  /// n'en a données (faites ou signalées « prêtes ») : l'excédent. Tant que le pointage est
  /// « à vérifier », l'opération ne se termine pas (la pièce reste en Fabrication).
  IntColumn get ecartFlux => integer().nullable()();
}

/// Présence de l'ouvrier (v4) : « Début de journée » / « Fin de journée » sur le téléphone.
@TableIndex(name: 'idx_presence_ouvrier', columns: {#ouvrierId, #debut})
class Presences extends Table with ColonnesSync {
  @override
  String get tableName => 'presence';

  TextColumn get ouvrierId => text().references(Utilisateurs, #id)();
  DateTimeColumn get debut => dateTime()();
  DateTimeColumn get fin => dateTime().nullable()();

  /// `application` (téléphone) ou `pc` (saisie par le responsable).
  TextColumn get source => text().withDefault(const Constant('application'))();
}

@TableIndex(name: 'idx_controle_piece', columns: {#pieceId, #date})
class Controles extends Table with ColonnesSync {
  @override
  String get tableName => 'controle';

  TextColumn get pieceId => text().references(Pieces, #id)();
  TextColumn get lotId => text().nullable().references(Lots, #id)();
  TextColumn get controleurId => text().references(Utilisateurs, #id)();

  /// `conforme`, `non_conforme`, `rebut`, `derogation` (v9 : hors tolérance accepté par le client).
  TextColumn get resultat => text()();

  /// Motif obligatoire pour un rejet (liste + texte libre).
  TextColumn get motifId => text().nullable().references(Motifs, #id)();
  TextColumn get motifTexte => text().nullable()();
  IntColumn get quantiteControlee => integer()();
  IntColumn get quantiteRejetee => integer().withDefault(const Constant(0))();

  /// `100` ou `echantillon`.
  TextColumn get mode => text()();
  TextColumn get photoDefaut => text().nullable()();
  DateTimeColumn get date => dateTime()();

  /// v9 — `final` (avant Tarification), `intermediaire` (après une opération),
  /// `premiere` (1ère pièce d'une affectation).
  TextColumn get type => text().withDefault(const Constant('final'))();

  /// v9 — Opération contrôlée (contrôle intermédiaire / 1ère pièce).
  TextColumn get operationId => text().nullable()();
  TextColumn get affectationId => text().nullable()();

  /// v9 — Rebut : les pièces sont à refaire (sinon on livre moins).
  BoolColumn get refaire => boolean().withDefault(const Constant(false))();

  /// v9 — Dérogation : qui, chez le client, a accepté la pièce hors tolérance.
  TextColumn get derogationAccord => text().nullable()();
}

/// Cote mesurée (optionnelle), toutes les valeurs en mm.
class Mesures extends Table with ColonnesSync {
  @override
  String get tableName => 'mesure';

  TextColumn get controleId => text().references(Controles, #id)();
  TextColumn get libelle => text().nullable()();
  RealColumn get coteNominaleMm => real()();
  RealColumn get toleranceMinMm => real()();
  RealColumn get toleranceMaxMm => real()();
  RealColumn get valeurMesureeMm => real()();
}

@TableIndex(name: 'idx_achat_piece', columns: {#pieceId})
class Achats extends Table with ColonnesSync {
  @override
  String get tableName => 'achat';

  TextColumn get pieceId => text().nullable().references(Pieces, #id)();
  TextColumn get matiereId => text().nullable().references(Matieres, #id)();
  TextColumn get fournisseur => text().nullable()();

  /// Quantité réellement achetée (obligatoire pour confirmer), dans `unite`.
  RealColumn get quantite => real()();
  TextColumn get unite => text().withDefault(const Constant('kg'))();

  /// Prix total en DA.
  RealColumn get prix => real().nullable()();
  DateTimeColumn get dateReception => dateTime().nullable()();

  /// `valide` ou `annule` (Retour arrière : jamais effacé).
  TextColumn get statut => text().withDefault(const Constant('valide'))();

  /// v7 — d'où vient la matière : `achat` (achetée chez [fournisseur]) ou `stock`
  /// (prise dans le magasin de l'atelier ; [prix] = valeur du stock utilisé, optionnelle).
  /// Une pièce peut avoir les deux : 2 m du stock + 1 m acheté.
  TextColumn get origine => text().withDefault(const Constant('achat'))();

  /// v11 — `matiere` ou `outillage` (outil, montage spécial à acheter pour la pièce).
  TextColumn get nature => text().withDefault(const Constant('matiere'))();

  /// v11 — Ce qu'il faut acheter (outillage : « Foret Ø6,8 carbure »).
  TextColumn get designation => text().nullable()();

  /// v11 — Commandé chez le fournisseur (statut `commande`) : date promise, puis
  /// réceptions (bonnes / non conformes avec motif). `besoin` = à commander.
  DateTimeColumn get dateLivraisonPrevue => dateTime().nullable()();
  RealColumn get quantiteRecue => real().withDefault(const Constant(0))();
  RealColumn get quantiteNonConforme => real().withDefault(const Constant(0))();
  TextColumn get motifNonConforme => text().nullable()();

  /// v11 — Traçabilité : N° de coulée et N° du certificat matière (3.1).
  TextColumn get numeroCoulee => text().nullable()();
  TextColumn get numeroCertificat => text().nullable()();

  /// v11 — Bon de commande fournisseur (BCF-AAAA-NNNNN) qui regroupe la ligne.
  TextColumn get commandeFournisseurId => text().nullable()();
}

/// v11 — Bon de commande fournisseur : plusieurs lignes d'achat chez un même fournisseur.
@DataClassName('CommandeFournisseur')
class CommandesFournisseur extends Table with ColonnesSync {
  @override
  String get tableName => 'commande_fournisseur';

  TextColumn get numero => text()();
  TextColumn get fournisseur => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();

  /// `envoyee`, `annulee`.
  TextColumn get statut => text().withDefault(const Constant('envoyee'))();
}

/// Hors atelier : traitement thermique, zingage… chez un sous-traitant.
@TableIndex(name: 'idx_sous_traitance_op', columns: {#operationId, #statut})
class SousTraitances extends Table with ColonnesSync {
  @override
  String get tableName => 'sous_traitance';

  TextColumn get pieceId => text().references(Pieces, #id)();
  TextColumn get fournisseur => text()();
  TextColumn get objet => text().nullable()();
  DateTimeColumn get dateSortie => dateTime()();
  DateTimeColumn get retourPrevu => dateTime().nullable()();
  DateTimeColumn get dateRetour => dateTime().nullable()();

  /// Coût en DA (entre dans les frais externes).
  RealColumn get cout => real().nullable()();

  /// v10 — Opération de la gamme faite chez le sous-traitant (un envoi par lot :
  /// 100 pièces peuvent partir en 2 fois).
  TextColumn get operationId => text().nullable().references(Operations, #id)();

  /// v10 — Pièces envoyées, reçues bonnes, reçues refusées (à renvoyer).
  IntColumn get quantite => integer().withDefault(const Constant(0))();
  IntColumn get quantiteRecue => integer().withDefault(const Constant(0))();
  IntColumn get quantiteRejetee => integer().withDefault(const Constant(0))();
  TextColumn get motifRejet => text().nullable()();

  /// v10 — `envoye`, `recu`, `annule`.
  TextColumn get statut => text().withDefault(const Constant('envoye'))();

  /// v10 — N° du bon d'envoi (BE-AAAA-NNNNN) ou du bon du sous-traitant.
  TextColumn get numeroBon => text().nullable()();
}

/// Fiche suiveuse papier imprimée, à saisir ensuite sur le PC.
@TableIndex(name: 'idx_fiche_statut', columns: {#statut})
class FichesImprimees extends Table with ColonnesSync {
  @override
  String get tableName => 'fiche_imprimee';

  TextColumn get pieceId => text().references(Pieces, #id)();
  TextColumn get affectationId => text().nullable().references(Affectations, #id)();
  TextColumn get ouvrierId => text().nullable().references(Utilisateurs, #id)();
  DateTimeColumn get dateImpression => dateTime()();

  /// `A5` ou `A4`.
  TextColumn get format => text().withDefault(const Constant('A5'))();

  /// `en_attente`, `saisie`, `remplacee_par_telephone`, `ignoree`.
  TextColumn get statut => text().withDefault(const Constant('en_attente'))();
}

class Commentaires extends Table with ColonnesSync {
  @override
  String get tableName => 'commentaire';

  TextColumn get pieceId => text().references(Pieces, #id)();
  TextColumn get auteurId => text().references(Utilisateurs, #id)();
  TextColumn get texte => text()();
  TextColumn get photo => text().nullable()();
  DateTimeColumn get date => dateTime()();
}

/// v8 — Article du magasin : une matière à une dimension (ex. « C45 · Ø50 », « S235 · Plat 40×10 »).
/// La quantité en stock n'est PAS stockée ici : c'est la somme des [MouvementsStock]
/// (ajout seulement, donc sans conflit de synchronisation entre PC).
@DataClassName('ArticleStock')
@TableIndex(name: 'idx_article_stock_matiere', columns: {#matiereId})
class ArticlesStock extends Table with ColonnesSync {
  @override
  String get tableName => 'article_stock';

  TextColumn get matiereId => text().nullable().references(Matieres, #id)();

  /// Dimension / forme en texte libre : « Ø50 », « Plat 40×10 », « Tube 60×5 ».
  TextColumn get dimension => text()();

  /// Unité de la quantité : `m`, `kg` ou `piece` (chutes comptées à la pièce).
  TextColumn get unite => text().withDefault(const Constant('m'))();
  TextColumn get emplacement => text().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

/// v8 — Mouvement de stock (AJOUT seulement) : + entrée, − sortie.
@DataClassName('MouvementStock')
@TableIndex(name: 'idx_mouvement_stock_article', columns: {#articleId, #date})
@TableIndex(name: 'idx_mouvement_stock_achat', columns: {#achatId})
class MouvementsStock extends Table with ColonnesSync {
  @override
  String get tableName => 'mouvement_stock';

  TextColumn get articleId => text().references(ArticlesStock, #id)();

  /// Signée, dans l'unité de l'article : +2 = entrée de 2, −1,5 = sortie de 1,5.
  RealColumn get quantite => real()();

  /// `initial` (stock de départ), `reste` (reste / chute d'une commande), `achat`
  /// (acheté pour le stock), `piece` (sortie pour une pièce), `inventaire`
  /// (écart de comptage), `annulation` (retour arrière d'une sortie), `manuel`.
  TextColumn get origine => text()();
  TextColumn get pieceId => text().nullable().references(Pieces, #id)();
  TextColumn get achatId => text().nullable().references(Achats, #id)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get date => dateTime()();
  TextColumn get utilisateurId => text().nullable().references(Utilisateurs, #id)();
}

/// v8 — Travail en flux : « X pièces faites, prêtes pour l'opération suivante »,
/// signalé par l'ouvrier PENDANT le travail (la machine B commence sans attendre
/// que la machine A ait tout fini). AJOUT seulement ; la dernière ligne fait foi.
@DataClassName('TransfertOperation')
@TableIndex(name: 'idx_transfert_affectation', columns: {#affectationId, #date})
class TransfertsOperation extends Table with ColonnesSync {
  @override
  String get tableName => 'transfert_operation';

  TextColumn get affectationId => text().references(Affectations, #id)();
  TextColumn get ouvrierId => text().nullable().references(Utilisateurs, #id)();

  /// Total fait jusqu'ici sur cette affectation (pas un ajout : 4 puis 7 = 7 prêtes).
  IntColumn get quantite => integer()();
  DateTimeColumn get date => dateTime()();
}

/// v9 — Message de l'atelier : problème signalé par un ouvrier (au bureau), plan
/// modifié, pièce retirée, 1ère pièce refusée, réponse du bureau (à un ouvrier)…
/// [destinataireId] null = pour le bureau.
@DataClassName('NotificationAtelier')
@TableIndex(name: 'idx_notification_dest', columns: {#destinataireId, #lu})
class NotificationsAtelier extends Table with ColonnesSync {
  @override
  String get tableName => 'notification';

  TextColumn get destinataireId => text().nullable().references(Utilisateurs, #id)();
  TextColumn get auteurId => text().nullable().references(Utilisateurs, #id)();

  /// `probleme`, `reponse`, `plan_modifie`, `retrait`, `premiere_refusee`,
  /// `premiere_validee`, `transfert`, `commande_modifiee`.
  TextColumn get type => text()();
  TextColumn get pieceId => text().nullable().references(Pieces, #id)();
  TextColumn get affectationId => text().nullable()();
  TextColumn get texte => text().nullable()();
  TextColumn get photo => text().nullable()();
  DateTimeColumn get date => dateTime()();
  BoolColumn get lu => boolean().withDefault(const Constant(false))();

  /// Problème signalé : `ouvert` puis `traite` (avec la réponse du bureau).
  TextColumn get statut => text().withDefault(const Constant('ouvert'))();
  TextColumn get reponse => text().nullable()();
  TextColumn get traiteParId => text().nullable()();
}
