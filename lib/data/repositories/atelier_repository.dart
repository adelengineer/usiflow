import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../core/util/ids.dart';
import '../../domain/etapes.dart';
import '../../domain/horaires.dart';
import '../db/database.dart';
import 'flux_repository.dart';
import 'historique_repository.dart';
import 'journee_repository.dart';
import 'notifications_repository.dart';
import 'parametres_repository.dart';

part 'atelier/pointage_bureau.dart';
part 'atelier/modeles.dart';
part 'atelier/sous_traitance.dart';
part 'atelier/cas_reels.dart';
part 'atelier/verification_fiches.dart';

/// Affectation, files machines et pointages. Le reste est dans `atelier/` (extensions du même fichier).
class AtelierRepository {
  /// Nom stocké de l'opération créée d'office quand la gamme est vide (traduit à l'affichage).
  static const operationParDefaut = 'Usinage';

  AtelierRepository(this.db, this.historique, this.flux, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final HistoriqueRepository historique;
  final FluxRepository flux;
  final Horloge horloge;

  static final _selectTravail =
      '''
SELECT a.*, p.id AS piece_id, IFNULL(p.numero, '—') AS numero, p.designation, p.priorite, p.brut, p.quantite AS qte_cmd,
  o.description AS operation, o.minutes_estimees AS op_minutes, o.controle_premiere AS op_premiere, IFNULL(p.delai, c.delai) AS delai_eff, m.nom AS machine_nom, u.nom AS ouvrier_nom,
  (SELECT COUNT(*) FROM operation o2 WHERE o2.piece_id = o.piece_id AND o2.supprime = 0 AND o2.ordre <= o.ordre) AS op_rang,
  (SELECT COUNT(*) FROM operation o2 WHERE o2.piece_id = o.piece_id AND o2.supprime = 0) AS nb_ops,
  EXISTS (SELECT 1 FROM operation o2 WHERE o2.piece_id = o.piece_id AND o2.supprime = 0 AND o2.ordre > o.ordre) AS a_suivante,
  (SELECT t.quantite FROM transfert_operation t WHERE t.affectation_id = a.id AND t.supprime = 0 ORDER BY t.date DESC, t.created_at DESC LIMIT 1) AS signale,
  ${_sqlPrecedente('statut')} AS prev_statut,
  ${_sqlPrecedente('description')} AS prev_desc,
  ${sqlFaitOperation(_sqlPrecedente('id'))} AS prev_fait,
  (SELECT pt.type FROM pointage pt WHERE pt.affectation_id = a.id AND pt.supprime = 0 ORDER BY pt.horodatage DESC LIMIT 1) AS dernier,
  (SELECT pt.horodatage FROM pointage pt WHERE pt.affectation_id = a.id AND pt.supprime = 0 ORDER BY pt.horodatage DESC LIMIT 1) AS dernier_h,
  (SELECT pt.motif_pause_id FROM pointage pt WHERE pt.affectation_id = a.id AND pt.supprime = 0 ORDER BY pt.horodatage DESC LIMIT 1) AS dernier_motif,
  c.client_id AS client_id, (SELECT cl.societe FROM client cl WHERE cl.id = c.client_id) AS societe, p.reference AS p_reference
FROM affectation a
JOIN operation o ON o.id = a.operation_id
JOIN piece p ON p.id = o.piece_id
JOIN commande c ON c.id = p.commande_id
JOIN machine m ON m.id = a.machine_id
LEFT JOIN utilisateur u ON u.id = a.ouvrier_id
WHERE a.supprime = 0 AND a.statut IN ('en_file', 'en_cours') AND p.supprime = 0 AND c.supprime = 0''';

  TravailEnFile _travail(QueryRow r) => TravailEnFile(
    affectation: db.affectations.map(r.data),
    pieceId: r.read<String>('piece_id'),
    numero: r.read<String>('numero'),
    designation: r.read<String>('designation'),
    operation: r.read<String>('operation'),
    priorite: r.read<String>('priorite'),
    delai: DateTime.parse(r.read<String>('delai_eff')),
    machineNom: r.read<String>('machine_nom'),
    ouvrierNom: r.readNullable<String>('ouvrier_nom'),
    brut: r.readNullable<String>('brut'),
    minutesEstimees: r.readNullable<double>('op_minutes'),
    dernierPointage: r.readNullable<String>('dernier'),
    dernierHorodatage: switch (r.readNullable<String>('dernier_h')) {
      null => null,
      final h => DateTime.parse(h),
    },
    motifPauseId: r.readNullable<String>('dernier_motif'),
    quantiteCommande: r.read<int>('qte_cmd'),
    rang: r.read<int>('op_rang'),
    nbOperations: r.read<int>('nb_ops'),
    aSuivante: r.read<bool>('a_suivante'),
    pretesSignalees: r.readNullable<int>('signale'),
    operationPrecedente: _enFlux(r) ? r.readNullable<String>('prev_desc') : null,
    pretesPrecedente: _enFlux(r) ? r.read<int>('prev_fait') : null,
    controlePremiere: r.read<bool>('op_premiere'),
    operationId: r.read<String>('operation_id'),
    clientId: r.read<String>('client_id'),
    societe: r.readNullable<String>('societe') ?? '—',
    reference: r.readNullable<String>('p_reference'),
  );

  static bool _enFlux(QueryRow r) {
    final s = r.readNullable<String>('prev_statut');
    return s != null && s != 'terminee';
  }

  Set<ResultSetImplementation<dynamic, dynamic>> get _tables => {
    db.affectations,
    db.operations,
    db.pieces,
    db.commandes,
    db.machines,
    db.utilisateurs,
    db.pointages,
    db.transfertsOperation,
    db.sousTraitances,
  };

  // ---------------------------------------------------------------- À affecter
  /// Quantité FAITE d'une opération (hors retouche) : affectations terminées → quantité
  /// de leur FIN ; en cours → dernier « X prêtes » signalé par l'ouvrier (travail en flux).
  static String sqlFaitOperation(String op) =>
      '''
(SELECT IFNULL(SUM(CASE WHEN af.statut = 'terminee'
    THEN IFNULL((SELECT SUM(pt.quantite_faite) FROM pointage pt WHERE pt.affectation_id = af.id AND pt.type = 'fin' AND pt.supprime = 0), 0)
    ELSE IFNULL((SELECT t.quantite FROM transfert_operation t WHERE t.affectation_id = af.id AND t.supprime = 0 ORDER BY t.date DESC, t.created_at DESC LIMIT 1), 0) END), 0)
  FROM affectation af WHERE af.operation_id = $op AND af.supprime = 0 AND af.retouche = 0 AND af.statut <> 'retiree')
 + (SELECT IFNULL(SUM(st.quantite_recue), 0) FROM sous_traitance st WHERE st.operation_id = $op AND st.supprime = 0 AND st.statut = 'recu')''';

  /// Opération précédente de `o` dans la gamme (même pièce), ou NULL.
  static String _sqlPrecedente(String colonne) =>
      '(SELECT o2.$colonne FROM operation o2 WHERE o2.piece_id = o.piece_id AND o2.supprime = 0 AND o2.ordre < o.ordre ORDER BY o2.ordre DESC LIMIT 1)';

  /// Une ligne par (pièce en Fabrication, opération pas terminée) — ou une ligne sans
  /// opération si la gamme est vide — avec la quantité qui n'a encore AUCUNE machine :
  ///
  /// - partage (500 = 250 Tour 1 + 250 Tour 2, en même temps) ;
  /// - flux (Op.20 sur la machine B pendant que la machine A fait encore Op.10) :
  ///   l'opération suivante devient affectable dès que la précédente a toute sa quantité
  ///   sur des machines ; « prêtes » = ce que A a déjà fait.
  ///
  /// - quantité engagée (normal)   = Σ quantités en file / en cours (hors retouche)
  ///                                 + Σ quantités FAITES des affectations terminées
  /// - quantité engagée (retouche) = Σ quantités des affectations de retouche créées
  ///                                 depuis le dernier contrôle
  ///
  /// Une seule requête sert à la liste et aux contrôles d'[affecter] / [fin].
  static String _sqlAAffecter(String filtre) =>
      '''
SELECT x.*,
  (SELECT IFNULL(SUM(a.quantite), 0) FROM affectation a
     WHERE a.operation_id = x.op_id AND a.supprime = 0 AND a.retouche = 0 AND a.statut IN ('en_file','en_cours'))
  + (SELECT IFNULL(SUM(pt.quantite_faite), 0) FROM pointage pt JOIN affectation a ON a.id = pt.affectation_id
     WHERE a.operation_id = x.op_id AND a.supprime = 0 AND a.retouche = 0 AND a.statut = 'terminee'
       AND pt.type = 'fin' AND pt.supprime = 0)
  + (SELECT IFNULL(SUM(st.quantite - st.quantite_rejetee), 0) FROM sous_traitance st
     WHERE st.operation_id = x.op_id AND st.supprime = 0 AND st.statut <> 'annule') AS engage_normal,
  (SELECT IFNULL(SUM(a.quantite), 0) FROM affectation a
     WHERE a.operation_id = x.op_id AND a.supprime = 0 AND a.retouche = 1 AND a.statut IN ('en_file','en_cours','terminee')
       AND (x.ctl_date IS NULL OR julianday(a.created_at) >= julianday(x.ctl_date))) AS engage_retouche,
  (SELECT COUNT(*) FROM affectation a
     WHERE a.operation_id = x.op_id AND a.supprime = 0 AND a.statut IN ('en_file','en_cours')) AS nb_actives,
  ${sqlFaitOperation('x.prev_id')} AS prev_fait
FROM (
SELECT p.*, cl.societe AS societe, c.client_id AS client_id, IFNULL(p.delai, c.delai) AS delai_eff,
  (SELECT ct.resultat FROM controle ct WHERE ct.piece_id = p.id AND ct.supprime = 0 AND ct.type = 'final' ORDER BY ct.date DESC LIMIT 1) AS dernier_controle,
  (SELECT ct.date FROM controle ct WHERE ct.piece_id = p.id AND ct.supprime = 0 AND ct.type = 'final' ORDER BY ct.date DESC LIMIT 1) AS ctl_date,
  (SELECT ct.quantite_rejetee FROM controle ct WHERE ct.piece_id = p.id AND ct.supprime = 0 AND ct.type = 'final' ORDER BY ct.date DESC LIMIT 1) AS rejet_qte,
  (SELECT ct.motif_texte FROM controle ct WHERE ct.piece_id = p.id AND ct.supprime = 0 AND ct.type = 'final' ORDER BY ct.date DESC LIMIT 1) AS rejet_texte,
  (SELECT m.libelle FROM controle ct JOIN motif m ON m.id = ct.motif_id WHERE ct.piece_id = p.id AND ct.supprime = 0 AND ct.type = 'final' ORDER BY ct.date DESC LIMIT 1) AS rejet_motif_lib,
  (SELECT m.code FROM controle ct JOIN motif m ON m.id = ct.motif_id WHERE ct.piece_id = p.id AND ct.supprime = 0 AND ct.type = 'final' ORDER BY ct.date DESC LIMIT 1) AS rejet_motif_code,
  o.id AS op_id, o.description AS op, o.type_machine AS op_type, IFNULL(o.ordre, 0) AS op_ordre,
  IFNULL(o.externe, 0) AS op_externe, o.fournisseur AS op_fournisseur, IFNULL(o.nature, 'usinage') AS op_nature,
  (SELECT COUNT(*) FROM operation o2 WHERE o2.piece_id = p.id AND o2.supprime = 0 AND o2.ordre <= o.ordre) AS op_rang,
  ${_sqlPrecedente('id')} AS prev_id,
  ${_sqlPrecedente('statut')} AS prev_statut,
  ${_sqlPrecedente('description')} AS prev_desc,
  $_sqlBloqueControle AS bloque,
  (SELECT COUNT(*) FROM operation o2 WHERE o2.piece_id = p.id AND o2.supprime = 0) AS nb_ops,
  (SELECT COUNT(*) FROM operation o2 WHERE o2.piece_id = p.id AND o2.supprime = 0 AND o2.statut = 'terminee') AS ops_faites
FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
LEFT JOIN operation o ON o.piece_id = p.id AND o.supprime = 0 AND o.statut <> 'terminee'
WHERE p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'fabrication' $filtre
  AND (o.id IS NOT NULL OR NOT EXISTS (SELECT 1 FROM operation ox WHERE ox.piece_id = p.id AND ox.supprime = 0))
) x
ORDER BY CASE x.priorite WHEN 'urgente' THEN 0 WHEN 'normale' THEN 1 ELSE 2 END, x.delai_eff, x.id, x.op_ordre''';

  /// 1 si l'opération précédente de `o` demande un contrôle après elle et que ce
  /// contrôle (conforme, après sa dernière FIN) n'est pas fait.
  static const _sqlBloqueControle = '''
(SELECT CASE WHEN o2.controle_apres = 1 AND NOT (o2.statut = 'terminee' AND EXISTS (
    SELECT 1 FROM controle c2 WHERE c2.operation_id = o2.id AND c2.type = 'intermediaire' AND c2.supprime = 0
      AND c2.resultat IN ('conforme', 'derogation')
      AND julianday(c2.date) >= IFNULL((SELECT MAX(julianday(pt.horodatage)) FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id
          WHERE af.operation_id = o2.id AND pt.type = 'fin' AND pt.supprime = 0), 0)))
  THEN 1 ELSE 0 END
 FROM operation o2 WHERE o2.piece_id = o.piece_id AND o2.supprime = 0 AND o2.ordre < o.ordre ORDER BY o2.ordre DESC LIMIT 1)''';

  Set<ResultSetImplementation<dynamic, dynamic>> get _tablesAAffecter => {
    db.pieces,
    db.commandes,
    db.clients,
    db.operations,
    db.affectations,
    db.controles,
    db.motifs,
    db.pointages,
    db.transfertsOperation,
    db.sousTraitances,
  };

  PieceAAffecter _pieceAAffecter(QueryRow r) {
    final piece = db.pieces.map(r.data);
    final rejetee = r.readNullable<String>('dernier_controle') == 'non_conforme';
    final prevId = r.readNullable<String>('prev_id');
    final enFlux = prevId != null && r.readNullable<String>('prev_statut') != 'terminee';
    return PieceAAffecter(
      piece: piece,
      societe: r.read<String>('societe'),
      clientId: r.read<String>('client_id'),
      delai: DateTime.parse(r.read<String>('delai_eff')),
      rejetee: rejetee,
      operationId: r.readNullable<String>('op_id'),
      operation: r.readNullable<String>('op') ?? '',
      typeMachine: r.readNullable<String>('op_type'),
      nbOperations: r.read<int>('nb_ops'),
      operationsFaites: r.read<int>('ops_faites'),
      rang: r.read<int>('op_rang'),
      rejetQuantite: r.readNullable<int>('rejet_qte') ?? 0,
      rejetMotifLibelle: r.readNullable<String>('rejet_motif_lib'),
      rejetMotifCode: r.readNullable<String>('rejet_motif_code'),
      rejetTexte: r.readNullable<String>('rejet_texte'),
      reste: calculerReste(
        quantitePiece: rejetee ? piece.quantite : PieceAAffecter.quantiteLancee(piece),
        quantiteAcceptee: piece.quantiteAcceptee,
        retouche: rejetee,
        engageNormal: r.read<int>('engage_normal'),
        engageRetouche: r.read<int>('engage_retouche'),
      ),
      affectationsActives: r.read<int>('nb_actives'),
      operationPrecedente: enFlux ? r.readNullable<String>('prev_desc') : null,
      pretesPrecedente: enFlux ? r.read<int>('prev_fait') : null,
      bloqueControle: (r.readNullable<int>('bloque') ?? 0) == 1,
      externe: r.read<int>('op_externe') == 1,
      fournisseurPrevu: r.readNullable<String>('op_fournisseur'),
      nature: r.read<String>('op_nature'),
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

  /// Opérations AFFECTABLES (calcul pur, testé) : pour chaque pièce, la première
  /// opération pas terminée, puis chaque suivante dès que la précédente a toute sa
  /// quantité sur des machines (travail en flux). [lignes] : dans l'ordre pièce puis gamme.
  static List<PieceAAffecter> affectables(List<PieceAAffecter> lignes) => [
    for (final l in ouvertes(lignes))
      if (!l.externe || l.rejetee) l,
  ];

  /// Opérations sous-traitées qu'on peut envoyer maintenant (même règle d'ouverture).
  static List<PieceAAffecter> aEnvoyer(List<PieceAAffecter> lignes) => [
    for (final l in ouvertes(lignes))
      if (l.externe && !l.rejetee && l.envoyables > 0) l,
  ];

  /// Opérations OUVERTES (atelier et sous-traitance) : la première pas terminée de
  /// chaque pièce, puis chaque suivante dès que la précédente est toute engagée, ou a déjà
  /// des pièces finies : 1 pièce ratée à refaire ne retient plus les 9 bonnes.
  static List<PieceAAffecter> ouvertes(List<PieceAAffecter> lignes) {
    final res = <PieceAAffecter>[];
    String? piece;
    var ouverte = false, attendMachine = false;
    for (final l in lignes) {
      if (l.piece.id != piece) {
        piece = l.piece.id;
        attendMachine = false;
        ouverte = !l.bloqueControle;
        if (ouverte) res.add(l.copieAvec(premiere: true));
      } else if (ouverte && l.bloqueControle) {
        // Contrôle après l'opération précédente pas encore fait : on attend.
        ouverte = false;
      } else if (ouverte && attendMachine && (l.rejetee || (l.pretesPrecedente ?? 0) == 0)) {
        ouverte = false;
      } else if (ouverte) {
        res.add(l.copieAvec(premiere: false));
      }
      // La suivante ne s'ouvre que si celle-ci n'attend plus de machine, ou a déjà des pièces faites.
      attendMachine = l.reste > 0;
    }
    return res;
  }

  /// Nombre de lignes de « À envoyer » (compteur du menu et de « À faire ») : opérations
  /// externes dont des pièces déjà finies par la précédente ne sont pas encore parties.
  static final String sqlNombreAEnvoyer =
      '''
(SELECT COUNT(*) FROM operation o JOIN piece p ON p.id = o.piece_id
   WHERE o.supprime = 0 AND o.externe = 1 AND o.statut <> 'terminee'
     AND p.supprime = 0 AND p.statut = 'active' AND p.etape_actuelle = 'fabrication'
     AND IFNULL($_sqlBloqueControle, 0) = 0
     AND (SELECT IFNULL(SUM(st.quantite - st.quantite_rejetee), 0) FROM sous_traitance st
          WHERE st.operation_id = o.id AND st.supprime = 0 AND st.statut <> 'annule')
       < CASE WHEN IFNULL(${_sqlPrecedente('statut')}, 'terminee') = 'terminee' THEN IFNULL(p.quantite_lancee, p.quantite) + p.quantite_a_refaire
              ELSE MIN(IFNULL(p.quantite_lancee, p.quantite) + p.quantite_a_refaire, ${sqlFaitOperation(_sqlPrecedente('id'))}) END)''';

  /// Pièces (et opérations) dont une partie au moins attend encore une machine.
  Stream<List<PieceAAffecter>> surveillerAAffecter() => db
      .customSelect(_sqlAAffecter(''), readsFrom: _tablesAAffecter)
      .watch()
      .map((rows) => affectables([for (final r in rows) _pieceAAffecter(r)]).where((p) => p.reste > 0).toList());

  /// Situation « à affecter » d'une pièce pour [operationId] (sinon sa première opération
  /// affectable). null si la pièce n'est pas en Fabrication ou l'opération pas affectable.
  Future<PieceAAffecter?> aAffecter(String pieceId, {String? operationId}) async {
    final rows = await db
        .customSelect(_sqlAAffecter('AND p.id = ?1'), variables: [Variable.withString(pieceId)], readsFrom: _tablesAAffecter)
        .get();
    final toutes = [for (final r in rows) _pieceAAffecter(r)];
    final ouvertes = affectables(toutes);
    if (operationId == null) return ouvertes.firstOrNull;
    final ligne = ouvertes.where((x) => x.operationId == operationId).firstOrNull;
    if (toutes.any((x) => x.operationId == operationId && x.externe && !x.rejetee)) {
      throw const FluxException(ErreurFlux.operationExterne);
    }
    if (ligne == null && toutes.any((x) => x.operationId == operationId)) {
      throw const FluxException(ErreurFlux.operationPrecedenteNonAffectee);
    }
    return ligne;
  }

  /// Machine dont la file contient la pièce (le travail en cours d'abord), null si aucune.
  Future<String?> machineDeLaPiece(String pieceId) async =>
      (await db
              .customSelect(
                '''
SELECT a.machine_id AS m FROM affectation a JOIN operation o ON o.id = a.operation_id JOIN machine m ON m.id = a.machine_id
WHERE o.piece_id = ?1 AND a.supprime = 0 AND a.statut IN ('en_file','en_cours') AND m.supprime = 0 AND m.actif = 1
ORDER BY CASE a.statut WHEN 'en_cours' THEN 0 ELSE 1 END, o.ordre, a.rang_file LIMIT 1''',
                variables: [Variable.withString(pieceId)],
              )
              .getSingleOrNull())
          ?.read<String>('m');

  /// Vrai si la première opération pas terminée se fait chez un sous-traitant.
  Future<bool> estChezSousTraitant(String pieceId) async =>
      (await db
              .customSelect(
                "SELECT externe FROM operation WHERE piece_id = ?1 AND supprime = 0 AND statut <> 'terminee' ORDER BY ordre LIMIT 1",
                variables: [Variable.withString(pieceId)],
              )
              .getSingleOrNull())
          ?.read<int>('externe') ==
      1;

  Stream<List<FileMachine>> surveillerFiles() {
    final machines =
        (db.select(db.machines)
              ..where((m) => m.supprime.equals(false) & m.actif.equals(true))
              ..orderBy([(m) => OrderingTerm.asc(m.nom)]))
            .watch();
    final travaux = db.customSelect('$_selectTravail ORDER BY a.rang_file', readsFrom: _tables).watch();
    // Les deux listes sont suivies ensemble : une machine ajoutée, archivée ou supprimée
    // apparaît / disparaît tout de suite (avant : asyncExpand attendait la fin du flux des
    // travaux, qui ne finit jamais, et gardait la liste des machines du démarrage).
    return combinerDerniers(machines, travaux, (ms, rows) {
      final liste = [for (final r in rows) _travail(r)];
      return [
        for (final m in ms)
          FileMachine(m, [
            for (final t in liste)
              if (t.affectation.machineId == m.id) t,
          ]),
      ];
    });
  }

  /// Émet [combiner] des dernières valeurs de [a] et [b] dès que les deux en ont une,
  /// puis à chaque nouvelle valeur de l'un ou de l'autre.
  static Stream<R> combinerDerniers<A, B, R>(Stream<A> a, Stream<B> b, R Function(A, B) combiner) {
    late StreamController<R> c;
    StreamSubscription<A>? sa;
    StreamSubscription<B>? sb;
    A? va;
    B? vb;
    var aRecu = false, bRecu = false, finis = 0;
    void emettre() {
      if (aRecu && bRecu) c.add(combiner(va as A, vb as B));
    }

    void fin() {
      if (++finis == 2) c.close();
    }

    c = StreamController<R>(
      onListen: () {
        sa = a.listen(
          (v) {
            va = v;
            aRecu = true;
            emettre();
          },
          onError: c.addError,
          onDone: fin,
        );
        sb = b.listen(
          (v) {
            vb = v;
            bRecu = true;
            emettre();
          },
          onError: c.addError,
          onDone: fin,
        );
      },
      onPause: () {
        sa?.pause();
        sb?.pause();
      },
      onResume: () {
        sa?.resume();
        sb?.resume();
      },
      // Sans attendre : la fermeture de l'écran ne doit pas dépendre de celle des requêtes.
      onCancel: () {
        unawaited(sa?.cancel());
        unawaited(sb?.cancel());
      },
    );
    return c.stream;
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

  /// Dernier travail terminé par [ouvrierId] depuis moins de 4 h (bouton « FIN par erreur ? Reprendre »).
  Stream<TravailEnFile?> surveillerDernierTermine(String ouvrierId) {
    final depuis = horloge.maintenant().toUtc().subtract(const Duration(hours: 4)).toIso8601String();
    return db
        .customSelect(
          "${_selectTravail.replaceFirst("a.statut IN ('en_file', 'en_cours')", "a.statut = 'terminee'")} "
          'AND a.ouvrier_id = ?1 AND julianday(a.updated_at) >= julianday(?2) '
          "AND p.etape_actuelle IN ('fabrication', 'controle') ORDER BY a.updated_at DESC LIMIT 1",
          variables: [Variable.withString(ouvrierId), Variable.withString(depuis)],
          readsFrom: _tables,
        )
        .watch()
        .map((rows) => rows.isEmpty ? null : _travail(rows.first));
  }

  // ---------------------------------------------------------------- Affecter
  /// Met la pièce dans la file d'une machine, pour un ouvrier habilité.
  Future<String> affecter({
    required String pieceId,
    required String machineId,
    required String ouvrierId,
    int? quantite,
    bool enPremier = false,
    String? operationId,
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
    // Travail en flux : [operationId] peut être l'opération SUIVANTE (Op.20 sur la machine B
    // pendant que A fait Op.10), si la précédente a déjà toute sa quantité sur des machines.
    final ops = await flux.operations(pieceId);
    if (operationId != null) {
      final o = ops.where((o) => o.id == operationId).firstOrNull;
      if (o == null || o.statut == 'terminee') throw const FluxException(ErreurFlux.affectationTerminee);
    }
    final situation = await aAffecter(pieceId, operationId: operationId);
    final reste = situation?.reste ?? (operationId == null ? p.quantite : 0);
    if (reste <= 0) throw const FluxException(ErreurFlux.dejaAffectee);
    if (quantite != null && quantite > reste) throw const FluxException(ErreurFlux.depasseReste);

    // Opération visée ; sinon la prochaine ; gamme vide → une opération « Usinage » est créée.
    var op = operationId != null
        ? ops.firstWhere((o) => o.id == operationId)
        : (situation?.operationId == null ? null : ops.where((o) => o.id == situation!.operationId).firstOrNull) ??
              ops.where((o) => o.statut != 'terminee').firstOrNull;
    if (op == null && ops.isEmpty) {
      final id =
          (await db
                  .into(db.operations)
                  .insertReturning(
                    OperationsCompanion.insert(
                      pieceId: pieceId,
                      ordre: 10,
                      description: operationParDefaut,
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
          "SELECT resultat FROM controle WHERE piece_id = ?1 AND supprime = 0 AND type = 'final' ORDER BY date DESC LIMIT 1",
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
    String? operationId,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (lignes.isEmpty || lignes.any((x) => x.quantite <= 0)) throw const FluxException(ErreurFlux.quantiteInvalide);
    final machines = {for (final x in lignes) x.machineId};
    if (machines.length != lignes.length) throw const FluxException(ErreurFlux.machineEnDouble);
    final reste =
        (await aAffecter(pieceId, operationId: operationId))?.reste ?? (operationId == null ? (await flux.piece(pieceId)).quantite : 0);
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
          operationId: operationId,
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
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    await historique.journaliser(acteur: acteur, entite: 'affectation', entiteId: affectationId, pieceId: op.pieceId, action: 'retrait');
    // F4 — le reste était déjà fait ailleurs : l'opération se termine, la pièce avance.
    final p = await flux.piece(op.pieceId);
    if (p.etapeActuelle == EtapeCode.fabrication.name && !a.retouche) await _terminerEtAvancer(p, acteur);
  });

  /// G1 — le reste d'un travail interrompu / transféré ne repart en file que si la
  /// pièce est encore en Fabrication (sinon : travail fantôme sur une pièce livrée).
  Future<bool> _enFabrication(Affectation a) async {
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    return (await flux.piece(op.pieceId)).etapeActuelle == EtapeCode.fabrication.name;
  }

  Future<void> _terminerEtAvancer(Piece p, Acteur acteur) async {
    await _terminerOperationsFinies(p, acteur);
    final ops = await flux.operations(p.id);
    if (ops.isNotEmpty && ops.every((o) => o.statut == 'terminee')) {
      await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
        PiecesCompanion(
          quantiteFaite: Value(await faitePieceBornee(p.id, ops.last.id, acteur)),
          updatedAt: Value(horloge.maintenant()),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      await flux.avancer(p.id, acteur: acteur);
    }
  }

  // ---------------------------------------------------------------- Pointage
  late final notifications = NotificationsRepository(db, historique, horloge: horloge);

  /// Horaires de travail (Paramètres) : repèrent les pointages oubliés.
  Future<HorairesTravail> horaires() async =>
      HorairesTravail.depuisJson(await ParametresRepository(db, horloge: horloge).lire<Object?>(HorairesTravail.cle));

  Future<void> _pointer(
    Affectation a,
    String type,
    Acteur acteur, {
    String? motifPauseId,
    int? quantite,
    DateTime? horodatage,
    bool saisie = false,
    bool aVerifier = false,
    String? note,
    int? quantiteRebut,
    String? motifRebut,
    String? source,
    int? ecartFlux,
  }) async {
    final now = horloge.maintenant();
    var h = horodatage ?? now;
    var verifier = aVerifier;
    if (horodatage == null) {
      // Heure de l'appareil changée entre-temps : un pointage ne passe jamais avant le
      // précédent (une FIN rangée avant son DÉBUT laisserait le travail « en cours »).
      final r = await db
          .customSelect(
            'SELECT horodatage FROM pointage WHERE affectation_id = ?1 AND supprime = 0 ORDER BY horodatage DESC LIMIT 1',
            variables: [Variable.withString(a.id)],
          )
          .getSingleOrNull();
      final precedent = r == null ? null : DateTime.parse(r.read<String>('horodatage'));
      if (precedent != null && !h.isAfter(precedent)) {
        if (precedent.difference(h) > const Duration(minutes: 1)) verifier = true;
        h = precedent.add(const Duration(milliseconds: 1));
      }
    }
    // Fermeture d'un temps (PAUSE / FIN) : hors des horaires → « à vérifier » (oubli probable).
    // Heure choisie par le bureau : elle est déjà vérifiée.
    if (!verifier && source != PointageBureau.sourcePc && (type == 'pause' || type == 'fin')) {
      final ouvert = await db
          .customSelect(
            "SELECT horodatage FROM pointage WHERE affectation_id = ?1 AND supprime = 0 AND type IN ('reglage','debut','reprise') "
            'ORDER BY horodatage DESC LIMIT 1',
            variables: [Variable.withString(a.id)],
          )
          .getSingleOrNull();
      if (ouvert != null) {
        final debut = DateTime.parse(ouvert.read<String>('horodatage')).toLocal();
        verifier = (await horaires()).aVerifier(debut, h.toLocal());
      }
    }
    await db
        .into(db.pointages)
        .insert(
          PointagesCompanion.insert(
            affectationId: a.id,
            // Saisie d'une fiche papier : le temps appartient à l'ouvrier, pas à celui qui tape.
            ouvrierId: saisie ? (a.ouvrierId ?? acteur.utilisateurId ?? '') : (acteur.utilisateurId ?? a.ouvrierId ?? ''),
            type: type,
            motifPauseId: Value(motifPauseId),
            horodatage: h,
            quantiteFaite: Value(quantite),
            quantiteRebut: Value(quantiteRebut == null || quantiteRebut <= 0 ? null : quantiteRebut),
            motifRebut: Value(motifRebut == null || motifRebut.trim().isEmpty ? null : motifRebut.trim()),
            note: Value(note),
            aVerifier: Value(verifier || (ecartFlux ?? 0) > 0),
            ecartFlux: Value(ecartFlux != null && ecartFlux > 0 ? ecartFlux : null),
            source: source == null ? const Value.absent() : Value(source),
            saisiParId: Value(saisie ? acteur.utilisateurId : null),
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

  Future<void> _marquerEnCours(Affectation a, Acteur acteur, {bool saisie = false}) async {
    final now = horloge.maintenant();
    // Premier pointage sans « Début de journée » : la journée s'ouvre toute seule.
    if (!saisie && acteur.utilisateurId != null) {
      await JourneeRepository(db, historique, horloge: horloge).commencerSiBesoin(acteur.utilisateurId!, acteur: acteur);
    }
    await (db.update(db.affectations)..where((x) => x.id.equals(a.id))).write(
      AffectationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await (db.update(db.operations)..where((o) => o.id.equals(a.operationId) & o.statut.equals('a_faire'))).write(
      OperationsCompanion(statut: const Value('en_cours'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
  }

  /// RÉGLAGE : mise en route de la machine (montage, outils, programme) avant la
  /// série. Son temps est compté à part (une fois par série, pas par pièce).
  Future<void> reglage(String affectationId, {required Acteur acteur}) => db.transaction(() async {
    final a = await _affectation(affectationId);
    if (a.statut == 'terminee' || a.statut == 'retiree') throw const FluxException(ErreurFlux.affectationTerminee);
    final d = await _dernier(affectationId);
    if (d != null) throw const FluxException(ErreurFlux.dejaEnCours);
    await _pointer(a, 'reglage', acteur);
    await _marquerEnCours(a, acteur);
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    await historique.journaliser(acteur: acteur, entite: 'affectation', entiteId: a.id, pieceId: op.pieceId, action: 'reglage');
  });

  /// DÉBUT : l'ouvrier commence la série (la pièce passe « en cours » sur sa machine).
  /// Après une PAUSE : REPRISE. [declare] : l'ouvrier a oublié DÉBUT et donne l'heure
  /// où il a vraiment commencé (« J'ai commencé à … ») → « à vérifier ».
  Future<void> debut(
    String affectationId, {
    required Acteur acteur,
    DateTime? horodatage,
    bool saisie = false,
    bool declare = false,
    String? source,
  }) => db.transaction(() async {
    final a = await _affectation(affectationId);
    if (a.statut == 'terminee' || a.statut == 'retiree') throw const FluxException(ErreurFlux.affectationTerminee);
    final d = await _dernier(affectationId);
    if (d == 'debut' || d == 'reprise') throw const FluxException(ErreurFlux.dejaEnCours);
    // 1ère pièce envoyée au contrôle : on attend la réponse avant de continuer.
    if (a.premiereStatut == 'attente') throw const FluxException(ErreurFlux.premiereEnAttente);
    final now = horloge.maintenant();
    if (declare) {
      // Heure déclarée : pas dans le futur, pas avant le dernier pointage, au plus 16 h avant.
      final dernierH = await db
          .customSelect(
            'SELECT MAX(horodatage) AS h FROM pointage WHERE affectation_id = ?1 AND supprime = 0',
            variables: [Variable.withString(affectationId)],
          )
          .getSingle();
      final apres = switch (dernierH.readNullable<String>('h')) {
        null => null,
        final x => DateTime.parse(x),
      };
      if (horodatage == null ||
          horodatage.isAfter(now) ||
          now.difference(horodatage) > const Duration(hours: 16) ||
          (apres != null && horodatage.isBefore(apres))) {
        throw const FluxException(ErreurFlux.horodatageInvalide);
      }
    }
    await _pointer(
      a,
      d == 'pause' ? 'reprise' : 'debut',
      acteur,
      horodatage: horodatage,
      saisie: saisie,
      aVerifier: declare,
      note: declare ? 'heure_declaree' : null,
      source: source,
    );
    await _marquerEnCours(a, acteur, saisie: saisie);
  });

  /// PAUSE avec motif (panne, manque matière, réglage…) : sert plus tard au TRS.
  Future<void> pause(
    String affectationId, {
    required String motifId,
    required Acteur acteur,
    DateTime? horodatage,
    bool saisie = false,
    String? source,
  }) => db.transaction(() async {
    final a = await _affectation(affectationId);
    final d = await _dernier(affectationId);
    if (d != 'debut' && d != 'reprise' && d != 'reglage') throw const FluxException(ErreurFlux.pasEnCours);
    await _pointer(a, 'pause', acteur, motifPauseId: motifId, horodatage: horodatage, saisie: saisie, source: source);
  });

  /// FIN avec la quantité BONNE faite ([quantite]) et, en plus, les pièces ratées sur
  /// la machine ([rebut], avec un motif) : la quantité qui manque revient dans
  /// « À affecter ». Quand toutes les opérations sont terminées, la pièce passe au Contrôle.
  Future<void> fin(
    String affectationId, {
    required int quantite,
    required Acteur acteur,
    DateTime? horodatage,
    bool saisie = false,
    int rebut = 0,
    String? motifRebut,
    String? note,
    bool aVerifier = false,
    String? source,

    /// J6 — déclarer quand même plus que ce que l'opération précédente a donné : le
    /// pointage est alors « à vérifier » et le bureau est prévenu.
    bool forcer = false,
  }) => db.transaction(() async {
    if (quantite < 0 || rebut < 0) throw const FluxException(ErreurFlux.quantiteInvalide);
    final a = await _affectation(affectationId);
    // Jamais plus que la quantité affectée (faute de frappe : 22423 au lieu de 2).
    if (quantite > a.quantite) throw const FluxException(ErreurFlux.quantiteInvalide);
    final d = await _dernier(affectationId);
    if (d == null || d == 'fin') throw const FluxException(ErreurFlux.pasEnCours);
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    // Contrôle de la 1ère pièce demandé : pas de série terminée sans validation.
    if (op.controlePremiere && !a.retouche && a.quantite > 1 && quantite > 1 && a.premiereStatut != 'validee') {
      throw const FluxException(ErreurFlux.premiereNonValidee);
    }
    final now = horloge.maintenant();
    // J6 — Op.N ne peut pas déclarer plus que ce que Op.N-1 a donné.
    final ecart = a.retouche ? 0 : await ecartFlux(op, quantite);
    if (ecart > 0 && !forcer) throw const FluxException(ErreurFlux.depassePrecedente);
    await _pointer(
      a,
      'fin',
      acteur,
      quantite: quantite,
      horodatage: horodatage,
      saisie: saisie,
      quantiteRebut: rebut,
      motifRebut: motifRebut,
      note: note,
      aVerifier: aVerifier,
      source: source,
      ecartFlux: ecart,
    );
    if (ecart > 0) await _signalerEcartFlux(op, ecart, acteur);
    await _solderFiches(a.id, saisie ? 'saisie' : 'remplacee_par_telephone', acteur);
    await (db.update(db.affectations)..where((x) => x.id.equals(a.id))).write(
      AffectationsCompanion(statut: const Value('terminee'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    // J6 — Op.N-1 qui finit (rebuts compris) : l'opération suivante a-t-elle déclaré trop ?
    if (!a.retouche) await verifierSuivante(op, acteur);
    final restantes = await db
        .customSelect(
          "SELECT COUNT(*) AS n FROM affectation WHERE operation_id = ?1 AND supprime = 0 AND statut IN ('en_file','en_cours')",
          variables: [Variable.withString(op.id)],
        )
        .getSingle();
    final p = await flux.piece(op.pieceId);
    final ops = await flux.operations(op.pieceId);
    final estDerniere = ops.isNotEmpty && ops.last.id == op.id;
    // Quantité faite sur cette opération (hors retouches).
    // Opération finie quand plus aucune machine n'y travaille ET que tout est fait
    // (partage : la dernière machine qui finit la termine). Retouche : quand toute
    // la quantité à retoucher a eu sa machine.
    if (a.retouche && op.controleApres && !estDerniere) {
      // Retouche après un contrôle intermédiaire : finie quand plus personne n'y travaille.
      if (restantes.read<int>('n') == 0) {
        await (db.update(db.operations)..where((o) => o.id.equals(op.id))).write(
          OperationsCompanion(statut: const Value('terminee'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
    } else if (a.retouche) {
      final resteRetouche = (await aAffecter(p.id))?.reste ?? 0;
      if (restantes.read<int>('n') == 0 && resteRetouche <= 0) {
        await (db.update(db.operations)..where((o) => o.id.equals(op.id))).write(
          OperationsCompanion(statut: const Value('terminee'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
    } else {
      await _terminerOperationsFinies(p, acteur);
    }
    if (estDerniere && !a.retouche) {
      await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
        PiecesCompanion(
          quantiteFaite: Value(await faitePieceBornee(p.id, op.id, acteur)),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
    }
    await historique.journaliser(
      acteur: acteur,
      entite: 'affectation',
      entiteId: a.id,
      pieceId: p.id,
      action: 'fin',
      details: {
        'quantite': quantite,
        'operation': op.description,
        if (rebut > 0) 'rebut': rebut,
        if (rebut > 0 && motifRebut != null) 'motif_rebut': motifRebut,
      },
    );
    if (rebut > 0) {
      // Le bureau prévoit la matière des pièces ratées (elles reviennent dans « À affecter »).
      await notifications.envoyer(
        type: TypeNotification.rebutMachine,
        pieceId: p.id,
        affectationId: a.id,
        texte: '$rebut${motifRebut == null || motifRebut.trim().isEmpty ? '' : ' · ${motifRebut.trim()}'}',
        acteur: acteur,
      );
    }
    final toutesFinies = (await flux.operations(op.pieceId)).every((o) => o.statut == 'terminee');
    if (toutesFinies && p.etapeActuelle == EtapeCode.fabrication.name) {
      await flux.avancer(p.id, acteur: acteur);
    }
  });

  /// Quantité BONNE faite sur une opération (FIN des affectations normales).
  Future<int> _faiteOperation(String operationId) async =>
      (await db
              .customSelect(
                "SELECT IFNULL(SUM(pt.quantite_faite), 0) "
                "+ (SELECT IFNULL(SUM(st.quantite_recue), 0) FROM sous_traitance st WHERE st.operation_id = ?1 AND st.supprime = 0 AND st.statut = 'recu') AS q "
                "FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id "
                "WHERE af.operation_id = ?1 AND af.retouche = 0 AND pt.type = 'fin' AND pt.supprime = 0",
                variables: [Variable.withString(operationId)],
              )
              .getSingle())
          .read<int>('q');

  // ------------------------------------------------------------ J6 — flux entre opérations
  Future<Operation?> _precedente(Operation op) async => (await flux.operations(op.pieceId)).where((o) => o.ordre < op.ordre).lastOrNull;

  Future<Operation?> _suivante(Operation op) async => (await flux.operations(op.pieceId)).where((o) => o.ordre > op.ordre).firstOrNull;

  /// Pièces données par [operationId] : FIN des affectations terminées, « prêtes » signalées
  /// des affectations en cours, sous-traitance reçue.
  Future<int> pretesOperation(String operationId) async =>
      (await db.customSelect('SELECT ${sqlFaitOperation('?1')} AS q', variables: [Variable.withString(operationId)]).getSingle()).read<int>(
        'q',
      );

  /// Excédent déjà signalé et pas encore vérifié par le bureau, sur une opération.
  Future<int> ecartEnAttente(String operationId) async =>
      (await db
              .customSelect(
                'SELECT IFNULL(SUM(pt.ecart_flux), 0) AS e FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id '
                "WHERE af.operation_id = ?1 AND pt.type = 'fin' AND pt.supprime = 0 AND pt.a_verifier = 1",
                variables: [Variable.withString(operationId)],
              )
              .getSingle())
          .read<int>('e');

  /// Excédent (> 0) si [op] déclarait [quantite] de plus : total déclaré − pièces données par
  /// l'opération précédente − excédents déjà signalés. 0 = rien à signaler.
  ///
  /// Tant que l'opération précédente a encore une machine au travail, rien n'est signalé :
  /// l'ouvrier de Op.N-1 n'a peut-être pas encore pointé (B finit avant que A pointe sa
  /// FIN : normal en flux). Le contrôle se fait quand Op.N-1 n'a plus personne au travail
  /// — ses quantités sont alors définitives (rebuts compris).
  Future<int> ecartFlux(Operation op, int quantite) async {
    final prec = await _precedente(op);
    if (prec == null || prec.externe) return 0;
    final actives = await db
        .customSelect(
          "SELECT COUNT(*) AS n FROM affectation WHERE operation_id = ?1 AND supprime = 0 AND statut IN ('en_file','en_cours')",
          variables: [Variable.withString(prec.id)],
        )
        .getSingle();
    if (actives.read<int>('n') > 0) return 0;
    final deja = await _faiteOperation(op.id);
    final signale = await db
        .customSelect(
          'SELECT IFNULL(SUM(pt.ecart_flux), 0) AS e FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id '
          "WHERE af.operation_id = ?1 AND pt.type = 'fin' AND pt.supprime = 0",
          variables: [Variable.withString(op.id)],
        )
        .getSingle();
    final e = deja + quantite - await pretesOperation(prec.id) - signale.read<int>('e');
    return e > 0 ? e : 0;
  }

  /// Après une FIN (ou un envoi de téléphone) sur [op] : si l'opération suivante a déjà
  /// déclaré plus que ce que [op] a finalement donné (rebuts), son dernier FIN passe
  /// « à vérifier » avec l'excédent, et le bureau est prévenu.
  Future<void> verifierSuivante(Operation op, Acteur acteur) async {
    final suiv = await _suivante(op);
    if (suiv == null || suiv.statut == 'terminee') return;
    final e = await ecartFlux(suiv, 0);
    if (e <= 0) return;
    final dernier = await db
        .customSelect(
          'SELECT pt.id, IFNULL(pt.ecart_flux, 0) AS e FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id '
          "WHERE af.operation_id = ?1 AND af.retouche = 0 AND pt.type = 'fin' AND pt.supprime = 0 ORDER BY pt.horodatage DESC LIMIT 1",
          variables: [Variable.withString(suiv.id)],
        )
        .getSingleOrNull();
    if (dernier == null) return;
    await (db.update(db.pointages)..where((x) => x.id.equals(dernier.read<String>('id')))).write(
      PointagesCompanion(
        ecartFlux: Value(dernier.read<int>('e') + e),
        aVerifier: const Value(true),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await _signalerEcartFlux(suiv, e, acteur);
  }

  /// Serveur, après l'envoi d'un téléphone (qui ne voyait que sa copie) : recalcule les
  /// excédents de chaque opération ; une opération avec un excédent à vérifier n'est pas
  /// « terminée » (même si le téléphone l'a crue finie).
  Future<void> reconcilierFlux(String pieceId, {required Acteur acteur}) async {
    for (final op in await flux.operations(pieceId)) {
      final e = await ecartFlux(op, 0);
      if (e > 0) {
        final dernier = await db
            .customSelect(
              'SELECT pt.id, IFNULL(pt.ecart_flux, 0) AS e FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id '
              "WHERE af.operation_id = ?1 AND af.retouche = 0 AND pt.type = 'fin' AND pt.supprime = 0 ORDER BY pt.horodatage DESC LIMIT 1",
              variables: [Variable.withString(op.id)],
            )
            .getSingleOrNull();
        if (dernier != null) {
          await (db.update(db.pointages)..where((x) => x.id.equals(dernier.read<String>('id')))).write(
            PointagesCompanion(
              ecartFlux: Value(dernier.read<int>('e') + e),
              aVerifier: const Value(true),
              updatedAt: Value(horloge.maintenant()),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
          await _signalerEcartFlux(op, e, acteur);
        }
      }
      if (op.statut == 'terminee' && await ecartEnAttente(op.id) > 0) {
        await (db.update(db.operations)..where((x) => x.id.equals(op.id))).write(
          OperationsCompanion(
            statut: const Value('en_cours'),
            updatedAt: Value(horloge.maintenant()),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
      }
    }
  }

  Future<void> _signalerEcartFlux(Operation op, int ecart, Acteur acteur) async {
    final prec = await _precedente(op);
    await notifications.envoyer(
      type: TypeNotification.conflitSynchro,
      pieceId: op.pieceId,
      texte: 'depasse_precedente:${op.description}|${prec?.description ?? ''}|$ecart',
      acteur: acteur,
    );
  }

  /// F2 — quantité faite de la pièce (dernière opération), bornée à quantité + à refaire.
  /// Plus déclaré (téléphone hors ligne qui a travaillé sur un travail retiré ou annulé
  /// pendant que le bureau réaffectait) : la dernière FIN passe « à vérifier » et le
  /// bureau est prévenu ; rien n'est compté deux fois.
  Future<int> faitePieceBornee(String pieceId, String operationId, Acteur acteur) async {
    final q = await _faiteOperation(operationId);
    final p = await flux.piece(pieceId);
    final cible = p.quantite + p.quantiteARefaire;
    if (q <= cible) return q;
    final surplus = q - cible;
    final texte = 'surplus:${p.designation}|$surplus|$cible';
    final deja = await db
        .customSelect(
          'SELECT 1 FROM notification WHERE piece_id = ?1 AND texte = ?2 LIMIT 1',
          variables: [Variable.withString(pieceId), Variable.withString(texte)],
        )
        .getSingleOrNull();
    // Signalé une seule fois : sinon la FIN redevient « à vérifier » dès que le bureau la
    // valide, et la pièce ne quitte jamais la Fabrication.
    if (deja != null) return cible;
    final derniere = await db
        .customSelect(
          "SELECT pt.id FROM pointage pt JOIN affectation a ON a.id = pt.affectation_id WHERE a.operation_id = ?1 AND a.supprime = 0 "
          "AND a.retouche = 0 AND a.statut = 'terminee' AND pt.type = 'fin' AND pt.supprime = 0 ORDER BY pt.horodatage DESC LIMIT 1",
          variables: [Variable.withString(operationId)],
        )
        .getSingleOrNull();
    if (derniere != null) {
      await (db.update(db.pointages)..where((x) => x.id.equals(derniere.read<String>('id')) & x.aVerifier.equals(false))).write(
        PointagesCompanion(aVerifier: const Value(true), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)),
      );
    }
    await notifications.envoyer(type: TypeNotification.conflitSynchro, pieceId: pieceId, texte: texte, acteur: acteur);
    return cible;
  }

  /// Le bureau corrige la quantité d'une FIN (Op.20 a déclaré 10, il n'y en avait que 8) :
  /// une nouvelle ligne remplace l'ancienne (gardée, marquée supprimée). Puis la pièce
  /// avance si tout est fait.
  Future<void> corrigerQuantiteFin(String pointageId, {required int quantite, required Acteur acteur}) => db.transaction(() async {
    final pt = await (db.select(db.pointages)..where((x) => x.id.equals(pointageId))).getSingle();
    if (pt.type != 'fin' || quantite < 0 || quantite > (pt.quantiteFaite ?? 0)) throw const FluxException(ErreurFlux.quantiteInvalide);
    final now = horloge.maintenant();
    await (db.update(db.pointages)..where((x) => x.id.equals(pt.id))).write(
      PointagesCompanion(
        supprime: const Value(true),
        aVerifier: const Value(false),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await db
        .into(db.pointages)
        .insert(
          pt
              .toCompanion(false)
              .copyWith(
                id: Value(nouvelId()),
                quantiteFaite: Value(quantite),
                ecartFlux: const Value(null),
                aVerifier: const Value(false),
                corrigeLigneId: Value(pt.id),
                corrigeParId: Value(acteur.utilisateurId),
                rev: const Value(0),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ),
        );
    final a = await _affectation(pt.affectationId);
    await historique.journaliser(
      acteur: acteur,
      entite: 'pointage',
      entiteId: pt.id,
      action: 'quantite_corrigee',
      details: {'avant': pt.quantiteFaite, 'apres': quantite},
    );
    await _apresVerification(a, acteur);
  });

  /// Après validation / correction : l'opération peut se terminer, la pièce avancer, et
  /// ce qui manque revient dans « À affecter ».
  Future<void> _apresVerification(Affectation a, Acteur acteur) async {
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    final ops = await flux.operations(op.pieceId);
    if (ops.isNotEmpty && ops.last.id == op.id) {
      await (db.update(db.pieces)..where((x) => x.id.equals(op.pieceId))).write(
        PiecesCompanion(
          quantiteFaite: Value(await faitePieceBornee(op.pieceId, op.id, acteur)),
          updatedAt: Value(horloge.maintenant()),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
    }
    await recalculerFabrication(op.pieceId, acteur: acteur);
  }

  /// Termine, dans l'ordre de la gamme, chaque opération qui n'a plus de machine au
  /// travail et dont toute la quantité (+ à refaire) est faite. En flux, Op.20 peut avoir
  /// fini ses pièces avant que Op.10 soit terminée : elle se termine avec (ou après) Op.10.
  Future<void> _terminerOperationsFinies(Piece p, Acteur acteur) async {
    final now = horloge.maintenant();
    final cible = p.quantite + p.quantiteARefaire;
    // Revenue du contrôle : une opération est finie quand toute la quantité à retoucher a eu
    // sa machine (comme [fin]), même si une ancienne FIN a été annulée ou baissée depuis.
    // Sinon « À affecter » n'a plus rien à proposer et la pièce reste bloquée.
    final retouches = {
      for (final x in (await db.customSelect(_sqlAAffecter('AND p.id = ?1'), variables: [Variable.withString(p.id)]).get()).map(
        _pieceAAffecter,
      ))
        if (x.rejetee) x.operationId: x.reste == 0,
    };
    final ops = await flux.operations(p.id);
    for (final o in ops) {
      if (o.statut == 'terminee') continue;
      final retouchee = retouches[o.id];
      final r = await db
          .customSelect(
            "SELECT (SELECT COUNT(*) FROM affectation WHERE operation_id = ?1 AND supprime = 0 AND statut IN ('en_file','en_cours')) AS n",
            variables: [Variable.withString(o.id)],
          )
          .getSingle();
      final faite = (retouchee ?? false) || ((retouchee == null || o.id != ops.last.id) && await _faiteOperation(o.id) >= cible);
      if (r.read<int>('n') > 0 || !faite || await ecartEnAttente(o.id) > 0) return;
      await (db.update(db.operations)..where((x) => x.id.equals(o.id))).write(
        OperationsCompanion(statut: const Value('terminee'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
    }
  }

  /// Travail en flux : « [quantite] pièces faites jusqu'ici, prêtes pour l'opération
  /// suivante » (total, pas un ajout : 4 puis 7 = 7 prêtes), signalé PENDANT le travail
  /// (téléphone ou PC). La machine de l'opération suivante voit ces pièces arriver.
  Future<void> signalerPretes(String affectationId, {required int quantite, required Acteur acteur}) => db.transaction(() async {
    final a = await _affectation(affectationId);
    if (a.statut != 'en_cours') throw const FluxException(ErreurFlux.pasEnCours);
    if (quantite < 0 || quantite > a.quantite) throw const FluxException(ErreurFlux.quantiteInvalide);
    final now = horloge.maintenant();
    await db
        .into(db.transfertsOperation)
        .insert(
          TransfertsOperationCompanion.insert(
            affectationId: a.id,
            ouvrierId: Value(acteur.utilisateurId ?? a.ouvrierId),
            quantite: quantite,
            date: now,
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    await historique.journaliser(
      acteur: acteur,
      entite: 'affectation',
      entiteId: a.id,
      pieceId: op.pieceId,
      action: 'pretes_suivante',
      details: {'quantite': quantite, 'operation': op.description},
    );
  });

  /// Saisie d'une fiche suiveuse papier (PC) : Début et Fin écrits par l'ouvrier.
  /// [fichePerdue] : la fiche est perdue / illisible, les heures sont données de
  /// mémoire → « à vérifier ».
  Future<void> saisirFiche(
    String affectationId, {
    required DateTime debut,
    required DateTime fin,
    required int quantite,
    int rebut = 0,
    String? motifRebut,
    bool fichePerdue = false,
    bool forcer = false,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (!fin.isAfter(debut)) throw const FluxException(ErreurFlux.heuresInvalides);
    if (fin.isAfter(horloge.maintenant())) throw const FluxException(ErreurFlux.horodatageInvalide);
    final a = await _affectation(affectationId);
    if (await _dernier(affectationId) != null) throw const FluxException(ErreurFlux.dejaEnCours);
    await _pointer(
      a,
      'debut',
      acteur,
      horodatage: debut,
      saisie: true,
      source: 'fiche_suiveuse',
      aVerifier: fichePerdue,
      note: fichePerdue ? 'fiche_perdue' : null,
    );
    await _marquerEnCours(a, acteur, saisie: true);
    await this.fin(
      affectationId,
      quantite: quantite,
      acteur: acteur,
      horodatage: fin,
      saisie: true,
      rebut: rebut,
      motifRebut: motifRebut,
      aVerifier: fichePerdue,
      note: fichePerdue ? 'fiche_perdue' : null,
      source: 'fiche_suiveuse',
      forcer: forcer,
    );
  });
}
