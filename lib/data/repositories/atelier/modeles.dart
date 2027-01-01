part of '../atelier_repository.dart';

// Modèles affichés par les écrans d'atelier (files, travaux, à affecter, sous-traitance).

/// Pièce en Fabrication qui attend une machine.
class PieceAAffecter {
  const PieceAAffecter({
    required this.piece,
    required this.societe,
    required this.clientId,
    required this.delai,
    required this.rejetee,
    required this.operationId,
    required this.operation,
    this.typeMachine,
    this.nbOperations = 0,
    this.operationsFaites = 0,
    this.rejetQuantite = 0,
    this.rejetMotifLibelle,
    this.rejetMotifCode,
    this.rejetTexte,
    this.reste = 0,
    this.affectationsActives = 0,
    this.rang = 1,
    this.premiere = true,
    this.operationPrecedente,
    this.pretesPrecedente,
    this.bloqueControle = false,
    this.externe = false,
    this.fournisseurPrevu,
    this.nature = 'usinage',
  });
  final Piece piece;
  final String societe, clientId;
  final DateTime delai;

  /// Revenue du contrôle (retouche).
  final bool rejetee;

  /// Prochaine opération à faire (créée « Usinage » si la gamme est vide).
  final String? operationId;
  final String operation;
  final String? typeMachine;

  /// Gamme : nombre d'opérations et opérations terminées (les suivantes s'affectent
  /// une fois la précédente finie).
  final int nbOperations;
  final int operationsFaites;

  /// Dernier rejet au contrôle (retouche) : quantité et motif.
  final int rejetQuantite;
  final String? rejetMotifLibelle;
  final String? rejetMotifCode;
  final String? rejetTexte;

  /// Quantité de l'opération en cours qui n'a encore aucune machine.
  final int reste;

  /// Affectations en file / en cours sur cette opération (> 0 : déjà partagée).
  final int affectationsActives;

  /// Quantité visée par l'opération en cours (pièce + à refaire, ou à retoucher).
  int get quantiteVisee => rejetee ? (piece.quantite - piece.quantiteAcceptee).clamp(0, piece.quantite) : quantiteLancee(piece);

  /// Lancée avec une partie de la matière (A3) : seules ces pièces peuvent partir sur
  /// les machines ; les autres attendent la matière.
  static int quantiteLancee(Piece p) => (p.quantiteLancee ?? p.quantite) + p.quantiteARefaire;

  /// L'opération précédente demande un contrôle (« contrôle après ») pas encore fait :
  /// celle-ci attend (pas de travail en flux).
  final bool bloqueControle;

  /// Une partie est déjà sur une machine, le reste attend.
  bool get partielle => reste < quantiteVisee;

  /// Position de l'opération dans la gamme (1 = Op. 1).
  final int rang;

  /// Première opération pas terminée de la pièce (sinon : opération suivante en flux).
  final bool premiere;

  /// Travail en flux : l'opération précédente n'est pas finie ; ses pièces déjà faites
  /// ([pretesPrecedente]) peuvent passer sur cette opération. null = pas en flux.
  final String? operationPrecedente;
  final int? pretesPrecedente;
  bool get enFlux => pretesPrecedente != null;

  /// Opération chez un sous-traitant : elle part par l'écran Sous-traitance, pas sur une machine.
  final bool externe;
  final String? fournisseurPrevu;
  final String nature;

  /// Sous-traitance : pièces qu'on peut envoyer maintenant (en flux : celles que
  /// l'opération précédente a déjà faites).
  int get envoyables {
    if (!enFlux) return reste;
    final dejaPartis = quantiteVisee - reste;
    return (pretesPrecedente! - dejaPartis).clamp(0, reste);
  }

  PieceAAffecter copieAvec({required bool premiere}) => PieceAAffecter(
    clientId: clientId,
    piece: piece,
    societe: societe,
    delai: delai,
    rejetee: rejetee,
    operationId: operationId,
    operation: operation,
    typeMachine: typeMachine,
    nbOperations: nbOperations,
    operationsFaites: operationsFaites,
    rejetQuantite: rejetQuantite,
    rejetMotifLibelle: rejetMotifLibelle,
    rejetMotifCode: rejetMotifCode,
    rejetTexte: rejetTexte,
    reste: reste,
    affectationsActives: affectationsActives,
    rang: rang,
    premiere: premiere,
    operationPrecedente: operationPrecedente,
    pretesPrecedente: pretesPrecedente,
    bloqueControle: bloqueControle,
    externe: externe,
    fournisseurPrevu: fournisseurPrevu,
    nature: nature,
  );
}

/// Une ligne de file d'attente (machine ou ouvrier).
class TravailEnFile {
  const TravailEnFile({
    required this.affectation,
    required this.pieceId,
    required this.numero,
    required this.designation,
    required this.operation,
    required this.priorite,
    required this.delai,
    required this.machineNom,
    this.ouvrierNom,
    this.brut,
    this.dernierPointage,
    this.dernierHorodatage,
    this.motifPauseId,
    this.quantiteCommande = 0,
    this.rang = 1,
    this.nbOperations = 1,
    this.aSuivante = false,
    this.pretesSignalees,
    this.operationPrecedente,
    this.pretesPrecedente,
    this.controlePremiere = false,
    this.operationId,
    required this.clientId,
    this.societe = '',
    this.reference,
    this.minutesEstimees,
  });
  final String clientId, societe;
  final String? reference;

  /// Temps prévu par pièce (gamme), en minutes.
  final double? minutesEstimees;
  final Affectation affectation;
  final String pieceId;
  final String numero;
  final String designation;
  final String operation;
  final String priorite;
  final DateTime delai;
  final String machineNom;
  final String? ouvrierNom;
  final String? brut;

  /// `debut`, `pause`, `reprise`, `fin` ou null (pas commencé).
  final String? dernierPointage;

  /// Heure du dernier pointage (début de l'état actuel : en marche / en pause).
  final DateTime? dernierHorodatage;

  /// Motif de la pause en cours.
  final String? motifPauseId;
  final int quantiteCommande;

  /// Position de l'opération dans la gamme et nombre d'opérations.
  final int rang;
  final int nbOperations;

  /// Une opération suit celle-ci : l'ouvrier peut signaler « X prêtes » pendant le travail.
  final bool aSuivante;

  /// Dernier « X prêtes pour l'opération suivante » signalé sur ce travail.
  final int? pretesSignalees;

  /// Travail en flux : pièces déjà faites par l'opération précédente (pas encore finie).
  final String? operationPrecedente;
  final int? pretesPrecedente;

  /// L'opération demande le contrôle de la 1ère pièce.
  final bool controlePremiere;
  final String? operationId;

  bool get enPause => dernierPointage == 'pause';

  /// La machine travaille (réglage compris).
  bool get enCours => dernierPointage == 'debut' || dernierPointage == 'reprise' || dernierPointage == 'reglage';

  /// Réglage en cours (avant la série).
  bool get enReglage => dernierPointage == 'reglage';

  /// 1ère pièce à faire contrôler avant de continuer la série.
  bool get premiereAFaire =>
      controlePremiere && !affectation.retouche && affectation.quantite > 1 && affectation.premiereStatut != 'validee';
  bool get premiereEnAttente => affectation.premiereStatut == 'attente';
}

/// Une ligne d'un partage sur plusieurs machines.
class LigneAffectation {
  const LigneAffectation({required this.machineId, required this.ouvrierId, required this.quantite});
  final String machineId;
  final String ouvrierId;
  final int quantite;
}

/// Pointage hors horaires, avec de quoi le reconnaître.
class PointageAVerifier {
  const PointageAVerifier({
    required this.pointage,
    required this.pieceId,
    required this.ouvrier,
    required this.numero,
    required this.designation,
    required this.operation,
    required this.machine,
    this.precedent,
  });
  final Pointage pointage;
  final String pieceId;
  final String ouvrier;
  final String numero;
  final String designation;
  final String operation;
  final String machine;

  /// Heure du pointage d'avant (le début du temps fermé par celui-ci).
  final DateTime? precedent;
}

/// Lot chez un sous-traitant, avec sa pièce.
class EnvoiSousTraitance {
  const EnvoiSousTraitance({
    required this.envoi,
    required this.numero,
    required this.designation,
    required this.operation,
    required this.nature,
    required this.clientId,
    required this.societe,
    required this.delai,
  });
  final SousTraitance envoi;
  final String clientId;
  final String numero;
  final String designation;
  final String operation;
  final String nature;
  final String societe;
  final DateTime delai;

  /// Retour prévu dépassé (jour local fini).
  bool enRetard(DateTime maintenant) {
    final r = envoi.retourPrevu?.toLocal();
    if (r == null) return false;
    final m = maintenant.toLocal();
    return DateTime(r.year, r.month, r.day).isBefore(DateTime(m.year, m.month, m.day));
  }
}

class FileMachine {
  const FileMachine(this.machine, this.travaux);
  final Machine machine;
  final List<TravailEnFile> travaux;
}

/// Affectation (files par machine) et pointage des ouvriers (Début / Pause / Fin).
