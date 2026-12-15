import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../domain/etapes.dart';
import '../db/database.dart';
import 'flux_repository.dart';
import 'historique_repository.dart';
import 'journee_repository.dart';

/// Pièce en Fabrication qui attend une machine.
class PieceAAffecter {
  const PieceAAffecter({
    required this.piece,
    required this.societe,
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
  });
  final Piece piece;
  final String societe;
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

  /// Quantité visée par l'opération en cours (pièce, ou à retoucher).
  int get quantiteVisee => rejetee ? (piece.quantite - piece.quantiteAcceptee).clamp(0, piece.quantite) : piece.quantite;

  /// Une partie est déjà sur une machine, le reste attend.
  bool get partielle => reste < quantiteVisee;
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
  });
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

  bool get enPause => dernierPointage == 'pause';
  bool get enCours => dernierPointage == 'debut' || dernierPointage == 'reprise';
}

/// Une ligne d'un partage sur plusieurs machines.
class LigneAffectation {
  const LigneAffectation({required this.machineId, required this.ouvrierId, required this.quantite});
  final String machineId;
  final String ouvrierId;
  final int quantite;
}

class FileMachine {
  const FileMachine(this.machine, this.travaux);
  final Machine machine;
  final List<TravailEnFile> travaux;
}

/// Affectation (files par machine) et pointage des ouvriers (Début / Pause / Fin).
class AtelierRepository {
  AtelierRepository(this.db, this.historique, this.flux, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final HistoriqueRepository historique;
  final FluxRepository flux;
  final Horloge horloge;

  static const _selectTravail = '''
SELECT a.*, p.id AS piece_id, IFNULL(p.numero, '—') AS numero, p.designation, p.priorite, p.brut, p.quantite AS qte_cmd,
  o.description AS operation, c.delai AS delai, m.nom AS machine_nom, u.nom AS ouvrier_nom,
  (SELECT pt.type FROM pointage pt WHERE pt.affectation_id = a.id AND pt.supprime = 0 ORDER BY pt.horodatage DESC LIMIT 1) AS dernier,
  (SELECT pt.horodatage FROM pointage pt WHERE pt.affectation_id = a.id AND pt.supprime = 0 ORDER BY pt.horodatage DESC LIMIT 1) AS dernier_h,
  (SELECT pt.motif_pause_id FROM pointage pt WHERE pt.affectation_id = a.id AND pt.supprime = 0 ORDER BY pt.horodatage DESC LIMIT 1) AS dernier_motif
FROM affectation a
JOIN operation o ON o.id = a.operation_id
JOIN piece p ON p.id = o.piece_id
JOIN commande c ON c.id = p.commande_id
JOIN machine m ON m.id = a.machine_id
LEFT JOIN utilisateur u ON u.id = a.ouvrier_id
WHERE a.supprime = 0 AND a.statut IN ('en_file', 'en_cours')''';

  TravailEnFile _travail(QueryRow r) => TravailEnFile(
    affectation: db.affectations.map(r.data),
    pieceId: r.read<String>('piece_id'),
    numero: r.read<String>('numero'),
    designation: r.read<String>('designation'),
    operation: r.read<String>('operation'),
    priorite: r.read<String>('priorite'),
    delai: DateTime.parse(r.read<String>('delai')),
    machineNom: r.read<String>('machine_nom'),
    ouvrierNom: r.readNullable<String>('ouvrier_nom'),
    brut: r.readNullable<String>('brut'),
    dernierPointage: r.readNullable<String>('dernier'),
    dernierHorodatage: switch (r.readNullable<String>('dernier_h')) {
      null => null,
      final h => DateTime.parse(h),
    },
    motifPauseId: r.readNullable<String>('dernier_motif'),
    quantiteCommande: r.read<int>('qte_cmd'),
  );

  Set<ResultSetImplementation<dynamic, dynamic>> get _tables => {
    db.affectations,
    db.operations,
    db.pieces,
    db.commandes,
    db.machines,
    db.utilisateurs,
    db.pointages,
  };

  // ---------------------------------------------------------------- À affecter
  /// Pièces en Fabrication et, pour chacune, la quantité de l'opération en cours
  /// qui n'a encore AUCUNE machine (multi-affectation : 500 = 250 sur Tour 1 + 250
  /// sur Tour 2, en même temps). Une seule requête sert à la liste et aux contrôles
  /// d'[affecter] / [fin], pour que l'écran et les règles disent la même chose.
  ///
  /// - quantité engagée (normal)   = Σ quantités en file / en cours (hors retouche)
  ///                                 + Σ quantités FAITES des affectations terminées
  /// - quantité engagée (retouche) = Σ quantités des affectations de retouche créées
  ///                                 depuis le dernier contrôle
  static String _sqlAAffecter(String filtre) => '''
SELECT x.*,
  (SELECT IFNULL(SUM(a.quantite), 0) FROM affectation a
     WHERE a.operation_id = x.op_id AND a.supprime = 0 AND a.retouche = 0 AND a.statut IN ('en_file','en_cours'))
  + (SELECT IFNULL(SUM(pt.quantite_faite), 0) FROM pointage pt JOIN affectation a ON a.id = pt.affectation_id
     WHERE a.operation_id = x.op_id AND a.supprime = 0 AND a.retouche = 0 AND a.statut = 'terminee'
       AND pt.type = 'fin' AND pt.supprime = 0) AS engage_normal,
  (SELECT IFNULL(SUM(a.quantite), 0) FROM affectation a
     WHERE a.operation_id = x.op_id AND a.supprime = 0 AND a.retouche = 1 AND a.statut IN ('en_file','en_cours','terminee')
       AND (x.ctl_date IS NULL OR julianday(a.created_at) >= julianday(x.ctl_date))) AS engage_retouche,
  (SELECT COUNT(*) FROM affectation a
     WHERE a.operation_id = x.op_id AND a.supprime = 0 AND a.statut IN ('en_file','en_cours')) AS nb_actives
FROM (
SELECT p.*, cl.societe AS societe, c.delai AS delai,
  (SELECT ct.resultat FROM controle ct WHERE ct.piece_id = p.id AND ct.supprime = 0 ORDER BY ct.date DESC LIMIT 1) AS dernier_controle,
  (SELECT ct.date FROM controle ct WHERE ct.piece_id = p.id AND ct.supprime = 0 ORDER BY ct.date DESC LIMIT 1) AS ctl_date,
  (SELECT ct.quantite_rejetee FROM controle ct WHERE ct.piece_id = p.id AND ct.supprime = 0 ORDER BY ct.date DESC LIMIT 1) AS rejet_qte,
  (SELECT ct.motif_texte FROM controle ct WHERE ct.piece_id = p.id AND ct.supprime = 0 ORDER BY ct.date DESC LIMIT 1) AS rejet_texte,
  (SELECT m.libelle FROM controle ct JOIN motif m ON m.id = ct.motif_id WHERE ct.piece_id = p.id AND ct.supprime = 0 ORDER BY ct.date DESC LIMIT 1) AS rejet_motif_lib,
  (SELECT m.code FROM controle ct JOIN motif m ON m.id = ct.motif_id WHERE ct.piece_id = p.id AND ct.supprime = 0 ORDER BY ct.date DESC LIMIT 1) AS rejet_motif_code,
  (SELECT o.id FROM operation o WHERE o.piece_id = p.id AND o.supprime = 0 AND o.statut <> 'terminee' ORDER BY o.ordre LIMIT 1) AS op_id,
  (SELECT o.description FROM operation o WHERE o.piece_id = p.id AND o.supprime = 0 AND o.statut <> 'terminee' ORDER BY o.ordre LIMIT 1) AS op,
  (SELECT o.type_machine FROM operation o WHERE o.piece_id = p.id AND o.supprime = 0 AND o.statut <> 'terminee' ORDER BY o.ordre LIMIT 1) AS op_type,
  (SELECT COUNT(*) FROM operation o WHERE o.piece_id = p.id AND o.supprime = 0) AS nb_ops,
  (SELECT COUNT(*) FROM operation o WHERE o.piece_id = p.id AND o.supprime = 0 AND o.statut = 'terminee') AS ops_faites
FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'fabrication' $filtre
  AND (NOT EXISTS (SELECT 1 FROM operation o WHERE o.piece_id = p.id AND o.supprime = 0)
       OR EXISTS (SELECT 1 FROM operation o WHERE o.piece_id = p.id AND o.supprime = 0 AND o.statut <> 'terminee'))
) x
ORDER BY CASE x.priorite WHEN 'urgente' THEN 0 WHEN 'normale' THEN 1 ELSE 2 END, x.delai''';

  Set<ResultSetImplementation<dynamic, dynamic>> get _tablesAAffecter =>
      {db.pieces, db.commandes, db.clients, db.operations, db.affectations, db.controles, db.motifs, db.pointages};

  PieceAAffecter _pieceAAffecter(QueryRow r) {
    final piece = db.pieces.map(r.data);
    final rejetee = r.readNullable<String>('dernier_controle') == 'non_conforme';
    return PieceAAffecter(
      piece: piece,
      societe: r.read<String>('societe'),
      delai: DateTime.parse(r.read<String>('delai')),
      rejetee: rejetee,
      operationId: r.readNullable<String>('op_id'),
      operation: r.readNullable<String>('op') ?? '',
      typeMachine: r.readNullable<String>('op_type'),
      nbOperations: r.read<int>('nb_ops'),
      operationsFaites: r.read<int>('ops_faites'),
      rejetQuantite: r.readNullable<int>('rejet_qte') ?? 0,
      rejetMotifLibelle: r.readNullable<String>('rejet_motif_lib'),
      rejetMotifCode: r.readNullable<String>('rejet_motif_code'),
      rejetTexte: r.readNullable<String>('rejet_texte'),
      reste: calculerReste(
        quantitePiece: piece.quantite,
        quantiteAcceptee: piece.quantiteAcceptee,
        retouche: rejetee,
        engageNormal: r.read<int>('engage_normal'),
        engageRetouche: r.read<int>('engage_retouche'),
      ),
      affectationsActives: r.read<int>('nb_actives'),
    );
  }

  /// Quantité de l'opération en cours qui n'a pas encore de machine (calcul pur, testé).
  /// Retouche : à refaire = quantité − acceptées ; sinon : la quantité de la pièce.
  static int calculerReste({
    required int quantitePiece,
    required int quantiteAcceptee,
    required bool retouche,
    required int engageNormal,
    required int engageRetouche,
  }) {
    final r = retouche ? (quantitePiece - quantiteAcceptee) - engageRetouche : quantitePiece - engageNormal;
    return r < 0 ? 0 : r;
  }

  /// Pièces dont une partie au moins attend encore une machine.
  Stream<List<PieceAAffecter>> surveillerAAffecter() => db
      .customSelect(_sqlAAffecter(''), readsFrom: _tablesAAffecter)
      .watch()
      .map((rows) => [for (final r in rows) _pieceAAffecter(r)].where((p) => p.reste > 0).toList());

  /// Situation « à affecter » d'une pièce (null si elle n'est pas en Fabrication).
  Future<PieceAAffecter?> aAffecter(String pieceId) async {
    final r = await db
        .customSelect(_sqlAAffecter('AND p.id = ?1'), variables: [Variable.withString(pieceId)], readsFrom: _tablesAAffecter)
        .getSingleOrNull();
    return r == null ? null : _pieceAAffecter(r);
  }

  Stream<List<FileMachine>> surveillerFiles() {
    final machines =
        (db.select(db.machines)
              ..where((m) => m.supprime.equals(false) & m.actif.equals(true))
              ..orderBy([(m) => OrderingTerm.asc(m.nom)]))
            .watch();
    return machines.asyncExpand(
      (ms) => db.customSelect('$_selectTravail ORDER BY a.rang_file', readsFrom: _tables).watch().map((rows) {
        final travaux = [for (final r in rows) _travail(r)];
        return [
          for (final m in ms)
            FileMachine(m, [
              for (final t in travaux)
                if (t.affectation.machineId == m.id) t,
            ]),
        ];
      }),
    );
  }

  /// Travaux d'un ouvrier, dans l'ordre où il doit les faire (en cours d'abord).
  Stream<List<TravailEnFile>> surveillerTravauxOuvrier(String ouvrierId) => db
      .customSelect(
        "$_selectTravail AND a.ouvrier_id = ?1 ORDER BY CASE a.statut WHEN 'en_cours' THEN 0 ELSE 1 END, "
        "CASE p.priorite WHEN 'urgente' THEN 0 WHEN 'normale' THEN 1 ELSE 2 END, a.rang_file",
        variables: [Variable.withString(ouvrierId)],
        readsFrom: _tables,
      )
      .watch()
      .map((rows) => [for (final r in rows) _travail(r)]);

  // ---------------------------------------------------------------- Affecter
  /// Met la pièce dans la file d'une machine, pour un ouvrier habilité.
  Future<String> affecter({
    required String pieceId,
    required String machineId,
    required String ouvrierId,
    int? quantite,
    bool enPremier = false,
    required Acteur acteur,
  }) => db.transaction(() async {
    final now = horloge.maintenant();
    final machine = await (db.select(db.machines)..where((m) => m.id.equals(machineId))).getSingle();
    if (machine.statut == 'en_panne') throw const FluxException(ErreurFlux.machineEnPanne);
    final habilite = await (db.select(
      db.utilisateurMachines,
    )..where((l) => l.utilisateurId.equals(ouvrierId) & l.machineId.equals(machineId) & l.supprime.equals(false))).getSingleOrNull();
    if (habilite == null) throw const FluxException(ErreurFlux.ouvrierNonHabilite);
    final p = await flux.piece(pieceId);
    if (quantite != null && quantite <= 0) throw const FluxException(ErreurFlux.quantiteInvalide);
    // Ce qui n'a pas encore de machine : on peut partager (250 + 250), jamais dépasser.
    final situation = await aAffecter(pieceId);
    final reste = situation?.reste ?? p.quantite;
    if (reste <= 0) throw const FluxException(ErreurFlux.dejaAffectee);
    if (quantite != null && quantite > reste) throw const FluxException(ErreurFlux.depasseReste);

    // Prochaine opération ; gamme vide → une opération « Usinage » est créée.
    final ops = await flux.operations(pieceId);
    var op = ops.where((o) => o.statut != 'terminee').firstOrNull;
    if (op == null && ops.isEmpty) {
      final id =
          (await db
                  .into(db.operations)
                  .insertReturning(
                    OperationsCompanion.insert(
                      pieceId: pieceId,
                      ordre: 10,
                      description: 'Usinage',
                      createdAt: Value(now),
                      updatedAt: Value(now),
                      appareilOrigine: Value(acteur.appareilId),
                    ),
                  ))
              .id;
      op = await (db.select(db.operations)..where((o) => o.id.equals(id))).getSingle();
    }
    if (op == null) throw const FluxException(ErreurFlux.affectationTerminee);

    final retouche = await db
        .customSelect(
          "SELECT resultat FROM controle WHERE piece_id = ?1 AND supprime = 0 ORDER BY date DESC LIMIT 1",
          variables: [Variable.withString(pieceId)],
        )
        .getSingleOrNull();
    final estRetouche = retouche?.read<String>('resultat') == 'non_conforme';

    final dernierRang = await db
        .customSelect(
          "SELECT IFNULL(MAX(rang_file), 0) AS r FROM affectation WHERE machine_id = ?1 AND supprime = 0 AND statut IN ('en_file','en_cours')",
          variables: [Variable.withString(machineId)],
        )
        .getSingle();
    final id =
        (await db
                .into(db.affectations)
                .insertReturning(
                  AffectationsCompanion.insert(
                    operationId: op.id,
                    machineId: machineId,
                    ouvrierId: Value(ouvrierId),
                    quantite: quantite ?? reste,
                    rangFile: dernierRang.read<int>('r') + 1,
                    retouche: Value(estRetouche),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    if (enPremier) await mettreEnPremier(id, acteur: acteur);
    await historique.journaliser(
      acteur: acteur,
      entite: 'affectation',
      entiteId: id,
      pieceId: pieceId,
      action: estRetouche ? 'affectation_retouche' : 'affectation',
      details: {
        'machine': machine.nom,
        'ouvrier': ouvrierId,
        'operation': op.description,
        'quantite': quantite ?? reste,
        if ((quantite ?? reste) < reste || (situation?.partielle ?? false)) 'partage': true,
      },
    );
    return id;
  });

  /// Partage d'une même opération sur plusieurs machines EN MÊME TEMPS
  /// (ex. 500 pièces : 250 sur Tour 1 + 250 sur Tour 2). Tout ou rien : si une
  /// ligne est refusée (machine en panne, ouvrier non habilité, total trop grand),
  /// aucune n'est créée. La somme peut être inférieure au reste : le reste attend
  /// dans « À affecter ».
  Future<List<String>> affecterPlusieurs({
    required String pieceId,
    required List<LigneAffectation> lignes,
    bool enPremier = false,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (lignes.isEmpty || lignes.any((x) => x.quantite <= 0)) throw const FluxException(ErreurFlux.quantiteInvalide);
    final machines = {for (final x in lignes) x.machineId};
    if (machines.length != lignes.length) throw const FluxException(ErreurFlux.machineEnDouble);
    final reste = (await aAffecter(pieceId))?.reste ?? (await flux.piece(pieceId)).quantite;
    final total = lignes.fold<int>(0, (t, x) => t + x.quantite);
    if (total > reste) throw const FluxException(ErreurFlux.depasseReste);
    return [
      for (final x in lignes)
        await affecter(
          pieceId: pieceId,
          machineId: x.machineId,
          ouvrierId: x.ouvrierId,
          quantite: x.quantite,
          enPremier: enPremier,
          acteur: acteur,
        ),
    ];
  });

  /// Partage équitable de [total] sur [n] machines : 500 / 3 → 167, 167, 166.
  static List<int> partagerEgal(int total, int n) {
    if (n <= 0 || total <= 0) return const [];
    final base = total ~/ n;
    final plus = total % n;
    return [for (var i = 0; i < n; i++) base + (i < plus ? 1 : 0)];
  }

  /// « ⚡ En premier » : passe en tête de la file de sa machine (après celui en cours).
  Future<void> mettreEnPremier(String affectationId, {required Acteur acteur}) => _reordonner(affectationId, null, acteur);

  /// Monter (-1) ou descendre (+1) dans la file.
  Future<void> deplacer(String affectationId, int sens, {required Acteur acteur}) => _reordonner(affectationId, sens, acteur);

  Future<void> _reordonner(String affectationId, int? sens, Acteur acteur) => db.transaction(() async {
    final a = await (db.select(db.affectations)..where((x) => x.id.equals(affectationId))).getSingle();
    final file =
        await (db.select(db.affectations)
              ..where((x) => x.machineId.equals(a.machineId) & x.supprime.equals(false) & x.statut.isIn(['en_file', 'en_cours']))
              ..orderBy([(x) => OrderingTerm.asc(x.rangFile)]))
            .get();
    final liste = [...file];
    final i = liste.indexWhere((x) => x.id == affectationId);
    if (i < 0) return;
    final el = liste.removeAt(i);
    if (sens == null) {
      final enCours = liste.where((x) => x.statut == 'en_cours').length;
      liste.insert(enCours, el);
    } else {
      liste.insert((i + sens).clamp(0, liste.length), el);
    }
    final now = horloge.maintenant();
    for (var k = 0; k < liste.length; k++) {
      if (liste[k].rangFile != k + 1) {
        await (db.update(db.affectations)..where((x) => x.id.equals(liste[k].id))).write(
          AffectationsCompanion(rangFile: Value(k + 1), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
    }
  });

  /// Retirer de la file (pas encore commencé) : la pièce revient dans « À affecter ».
  Future<void> retirer(String affectationId, {required Acteur acteur}) => db.transaction(() async {
    final a = await (db.select(db.affectations)..where((x) => x.id.equals(affectationId))).getSingle();
    if (a.statut != 'en_file') throw const FluxException(ErreurFlux.dejaEnCours);
    await (db.update(db.affectations)..where((x) => x.id.equals(affectationId))).write(
      AffectationsCompanion(
        statut: const Value('retiree'),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'affectation', entiteId: affectationId, action: 'retrait');
  });

  // ---------------------------------------------------------------- Pointage
  Future<void> _pointer(
    Affectation a,
    String type,
    Acteur acteur, {
    String? motifPauseId,
    int? quantite,
    DateTime? horodatage,
    bool saisie = false,
  }) async {
    final now = horloge.maintenant();
    await db
        .into(db.pointages)
        .insert(
          PointagesCompanion.insert(
            affectationId: a.id,
            // Saisie d'une fiche papier : le temps appartient à l'ouvrier, pas à celui qui tape.
            ouvrierId: saisie ? (a.ouvrierId ?? acteur.utilisateurId ?? '') : (acteur.utilisateurId ?? a.ouvrierId ?? ''),
            type: type,
            motifPauseId: Value(motifPauseId),
            horodatage: horodatage ?? now,
            quantiteFaite: Value(quantite),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
  }

  Future<Affectation> _affectation(String id) => (db.select(db.affectations)..where((x) => x.id.equals(id))).getSingle();

  Future<String?> _dernier(String affectationId) async {
    final r = await db
        .customSelect(
          'SELECT type FROM pointage WHERE affectation_id = ?1 AND supprime = 0 ORDER BY horodatage DESC LIMIT 1',
          variables: [Variable.withString(affectationId)],
        )
        .getSingleOrNull();
    return r?.read<String>('type');
  }

  /// DÉBUT : l'ouvrier commence (la pièce passe « en cours » sur sa machine).
  Future<void> debut(String affectationId, {required Acteur acteur, DateTime? horodatage, bool saisie = false}) => db.transaction(() async {
    final a = await _affectation(affectationId);
    if (a.statut == 'terminee' || a.statut == 'retiree') throw const FluxException(ErreurFlux.affectationTerminee);
    final d = await _dernier(affectationId);
    if (d == 'debut' || d == 'reprise') throw const FluxException(ErreurFlux.dejaEnCours);
    final now = horloge.maintenant();
    await _pointer(a, d == 'pause' ? 'reprise' : 'debut', acteur, horodatage: horodatage, saisie: saisie);
    // Premier DÉBUT sans « Début de journée » : la journée s'ouvre toute seule.
    if (!saisie && acteur.utilisateurId != null) {
      await JourneeRepository(db, historique, horloge: horloge).commencerSiBesoin(acteur.utilisateurId!, acteur: acteur);
    }
    await (db.update(db.affectations)..where((x) => x.id.equals(a.id))).write(
      AffectationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await (db.update(db.operations)..where((o) => o.id.equals(a.operationId) & o.statut.equals('a_faire'))).write(
      OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
  });

  /// PAUSE avec motif (panne, manque matière, réglage…) : sert plus tard au TRS.
  Future<void> pause(String affectationId, {required String motifId, required Acteur acteur}) => db.transaction(() async {
    final a = await _affectation(affectationId);
    final d = await _dernier(affectationId);
    if (d != 'debut' && d != 'reprise') throw const FluxException(ErreurFlux.pasEnCours);
    await _pointer(a, 'pause', acteur, motifPauseId: motifId);
  });

  /// FIN avec la quantité faite. Quand toutes les opérations sont terminées,
  /// la pièce passe au Contrôle.
  Future<void> fin(String affectationId, {required int quantite, required Acteur acteur, DateTime? horodatage, bool saisie = false}) =>
      db.transaction(() async {
        if (quantite < 0) throw const FluxException(ErreurFlux.quantiteInvalide);
        final a = await _affectation(affectationId);
        // Jamais plus que la quantité affectée (faute de frappe : 22423 au lieu de 2).
        if (quantite > a.quantite) throw const FluxException(ErreurFlux.quantiteInvalide);
        final d = await _dernier(affectationId);
        if (d == null || d == 'fin') throw const FluxException(ErreurFlux.pasEnCours);
        final now = horloge.maintenant();
        await _pointer(a, 'fin', acteur, quantite: quantite, horodatage: horodatage, saisie: saisie);
        await _solderFiches(a.id, saisie ? 'saisie' : 'remplacee_par_telephone', acteur);
        await (db.update(db.affectations)..where((x) => x.id.equals(a.id))).write(
          AffectationsCompanion(statut: const Value('terminee'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
        final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
        final restantes = await db
            .customSelect(
              "SELECT COUNT(*) AS n FROM affectation WHERE operation_id = ?1 AND supprime = 0 AND statut IN ('en_file','en_cours')",
              variables: [Variable.withString(op.id)],
            )
            .getSingle();
        final p = await flux.piece(op.pieceId);
        // Quantité faite sur cette opération (hors retouches).
        final faite = await db
            .customSelect(
              "SELECT IFNULL(SUM(pt.quantite_faite), 0) AS q FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id "
              "WHERE af.operation_id = ?1 AND af.retouche = 0 AND pt.type = 'fin' AND pt.supprime = 0",
              variables: [Variable.withString(op.id)],
            )
            .getSingle();
        final qOp = faite.read<int>('q');
        // Opération finie quand plus aucune machine n'y travaille ET que tout est fait
        // (partage : la dernière machine qui finit la termine). Retouche : quand toute
        // la quantité à retoucher a eu sa machine.
        final resteRetouche = a.retouche ? ((await aAffecter(p.id))?.reste ?? 0) : 0;
        if (restantes.read<int>('n') == 0 && (a.retouche ? resteRetouche <= 0 : qOp >= p.quantite)) {
          await (db.update(db.operations)..where((o) => o.id.equals(op.id))).write(
            OperationsCompanion(statut: const Value('terminee'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
          );
        }
        final ops = await flux.operations(op.pieceId);
        final estDerniere = ops.isNotEmpty && ops.last.id == op.id;
        if (estDerniere && !a.retouche) {
          await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
            PiecesCompanion(quantiteFaite: Value(qOp), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
          );
        }
        await historique.journaliser(
          acteur: acteur,
          entite: 'affectation',
          entiteId: a.id,
          pieceId: p.id,
          action: 'fin',
          details: {'quantite': quantite, 'operation': op.description},
        );
        final toutesFinies = (await flux.operations(op.pieceId)).every((o) => o.statut == 'terminee');
        if (toutesFinies && p.etapeActuelle == EtapeCode.fabrication.name) {
          await flux.avancer(p.id, acteur: acteur);
        }
      });

  /// Saisie d'une fiche suiveuse papier (PC) : Début et Fin écrits par l'ouvrier.
  Future<void> saisirFiche(
    String affectationId, {
    required DateTime debut,
    required DateTime fin,
    required int quantite,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (!fin.isAfter(debut)) throw const FluxException(ErreurFlux.heuresInvalides);
    await this.debut(affectationId, acteur: acteur, horodatage: debut, saisie: true);
    await this.fin(affectationId, quantite: quantite, acteur: acteur, horodatage: fin, saisie: true);
  });

  // ---------------------------------------------------------------- Fiches papier
  /// Note l'impression des fiches suiveuses (« fiches non rendues » tant qu'elles ne sont pas saisies).
  Future<void> enregistrerImpressions(List<TravailEnFile> travaux, {String format = 'A5', required Acteur acteur}) => db.transaction(
    () async {
      final now = horloge.maintenant();
      for (final t in travaux) {
        // Réimpression : l'ancienne fiche en attente est remplacée, pas comptée deux fois.
        await (db.update(db.fichesImprimees)..where((f) => f.affectationId.equals(t.affectation.id) & f.statut.equals('en_attente'))).write(
          FichesImprimeesCompanion(statut: const Value('ignoree'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
        await db
            .into(db.fichesImprimees)
            .insert(
              FichesImprimeesCompanion.insert(
                pieceId: t.pieceId,
                affectationId: Value(t.affectation.id),
                ouvrierId: Value(t.affectation.ouvrierId),
                dateImpression: now,
                format: Value(format),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ),
            );
      }
    },
  );

  Future<void> _solderFiches(String affectationId, String statut, Acteur acteur) =>
      (db.update(db.fichesImprimees)..where((f) => f.affectationId.equals(affectationId) & f.statut.equals('en_attente'))).write(
        FichesImprimeesCompanion(statut: Value(statut), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)),
      );

  /// Affectations dont une fiche papier imprimée attend d'être saisie.
  Stream<Set<String>> surveillerFichesEnAttente() =>
      (db.select(db.fichesImprimees)..where((f) => f.statut.equals('en_attente') & f.supprime.equals(false) & f.affectationId.isNotNull()))
          .watch()
          .map((l) => {for (final f in l) f.affectationId!});
}
