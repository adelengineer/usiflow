import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';

/// Période de marche ou d'arrêt d'une affectation, tirée des pointages.
class Segment {
  const Segment({required this.enMarche, required this.debut, required this.fin, this.motifId});
  final bool enMarche;
  final DateTime debut;
  final DateTime fin;
  final String? motifId;

  /// Durée à l'intérieur de [d, f).
  Duration dans(DateTime d, DateTime f) {
    final a = debut.isBefore(d) ? d : debut;
    final b = fin.isAfter(f) ? f : fin;
    return b.isAfter(a) ? b.difference(a) : Duration.zero;
  }
}

/// Indicateurs d'une machine sur une période.
///
/// Formules (affichées à l'écran) :
/// - Disponibilité D = temps en marche / (temps en marche + temps d'arrêt pointés)
/// - Performance P = Σ (quantité faite × minutes estimées par pièce) / temps en marche
///   des travaux qui ont une estimation
/// - Qualité Q = (quantité contrôlée − rejetée) / quantité contrôlée
/// - TRS = D × P × Q
/// Une valeur est null quand la donnée manque (pas d'estimation, pas de contrôle…).
class TrsMachine {
  const TrsMachine({
    required this.machine,
    required this.marche,
    required this.arret,
    required this.marcheEstimable,
    required this.minutesEstimeesProduites,
    required this.quantiteFaite,
    required this.quantiteControlee,
    required this.quantiteRejetee,
  });
  final Machine machine;
  final Duration marche;
  final Duration arret;

  /// Temps en marche des travaux dont l'opération a un temps estimé.
  final Duration marcheEstimable;
  final double minutesEstimeesProduites;
  final int quantiteFaite;
  final int quantiteControlee;
  final int quantiteRejetee;

  double? get disponibilite {
    final t = marche + arret;
    return t.inSeconds == 0 ? null : marche.inSeconds / t.inSeconds;
  }

  /// Moins d'une minute de marche (Début et FIN pointés d'un coup) : pas de mesure, sinon « 120000 % ».
  double? get performance => marcheEstimable.inSeconds < 60 ? null : minutesEstimeesProduites * 60 / marcheEstimable.inSeconds;

  double? get qualite => quantiteControlee == 0 ? null : (quantiteControlee - quantiteRejetee) / quantiteControlee;

  double? get trs {
    final d = disponibilite, p = performance, q = qualite;
    if (d == null || p == null) return null;
    return d * p * (q ?? 1);
  }
}

/// Temps estimé et temps réel d'une pièce.
class EstimeReel {
  const EstimeReel({required this.minutesEstimees, required this.minutesReelles, required this.quantite});

  /// Σ minutes estimées par pièce des opérations × quantité commandée (null si aucune estimation).
  final double? minutesEstimees;
  final double minutesReelles;
  final int quantite;

  /// Écart en % du réel par rapport à l'estimé (+ = plus long que prévu).
  double? get ecartPct =>
      minutesEstimees == null || minutesEstimees == 0 ? null : (minutesReelles - minutesEstimees!) / minutesEstimees! * 100;
}

/// Estimé vs réel et TRS (OEE) par machine.
class PerformanceRepository {
  PerformanceRepository(this.db, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final Horloge horloge;

  /// Découpe la suite debut/pause/reprise/fin d'UNE affectation en segments
  /// (calcul pur, testé). Un segment encore ouvert va jusqu'à [maintenant].
  static List<Segment> segments(List<Pointage> pointages, DateTime maintenant) {
    final res = <Segment>[];
    Pointage? ouvert;
    for (final p in pointages) {
      if (ouvert != null && p.horodatage.isAfter(ouvert.horodatage)) {
        res.add(
          Segment(
            enMarche: ouvert.type != 'pause',
            debut: ouvert.horodatage,
            fin: p.horodatage,
            motifId: ouvert.type == 'pause' ? ouvert.motifPauseId : null,
          ),
        );
      }
      ouvert = p.type == 'fin' ? null : p;
    }
    if (ouvert != null && maintenant.isAfter(ouvert.horodatage)) {
      res.add(
        Segment(
          enMarche: ouvert.type != 'pause',
          debut: ouvert.horodatage,
          fin: maintenant,
          motifId: ouvert.type == 'pause' ? ouvert.motifPauseId : null,
        ),
      );
    }
    return res;
  }

  Future<EstimeReel> estimeReel(String pieceId) async {
    final piece = await (db.select(db.pieces)..where((p) => p.id.equals(pieceId))).getSingle();
    final ops = await (db.select(db.operations)..where((o) => o.pieceId.equals(pieceId) & o.supprime.equals(false))).get();
    final estimees = ops.where((o) => o.minutesEstimees != null).toList();
    final aff = await (db.select(
      db.affectations,
    )..where((a) => a.operationId.isIn(ops.map((o) => o.id).toList()) & a.supprime.equals(false))).get();
    final pts = aff.isEmpty
        ? <Pointage>[]
        : await (db.select(db.pointages)
                ..where((p) => p.affectationId.isIn(aff.map((a) => a.id).toList()) & p.supprime.equals(false))
                ..orderBy([(p) => OrderingTerm.asc(p.horodatage)]))
              .get();
    final maintenant = horloge.maintenant();
    var reel = Duration.zero;
    for (final a in aff) {
      for (final s in segments(pts.where((p) => p.affectationId == a.id).toList(), maintenant)) {
        if (s.enMarche) reel += s.fin.difference(s.debut);
      }
    }
    return EstimeReel(
      minutesEstimees: estimees.isEmpty ? null : estimees.fold<double>(0, (t, o) => t + o.minutesEstimees!) * piece.quantite,
      minutesReelles: reel.inSeconds / 60,
      quantite: piece.quantite,
    );
  }

  /// TRS de chaque machine active sur [debut, fin) (UTC).
  /// Les pointages commencés jusqu'à 2 jours avant la période sont pris en compte
  /// pour un travail commencé la veille.
  Future<List<TrsMachine>> trs(DateTime debut, DateTime fin) async {
    final maintenant = horloge.maintenant();
    final borne = maintenant.isBefore(fin) ? maintenant : fin;
    final machines =
        await (db.select(db.machines)
              ..where((m) => m.supprime.equals(false))
              ..orderBy([(m) => OrderingTerm.asc(m.nom)]))
            .get();
    final pts =
        await (db.select(db.pointages)
              ..where(
                (p) =>
                    p.supprime.equals(false) &
                    p.horodatage.isBiggerOrEqualValue(debut.subtract(const Duration(days: 2))) &
                    p.horodatage.isSmallerThanValue(fin),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.horodatage)]))
            .get();
    final affIds = pts.map((p) => p.affectationId).toSet().toList();
    final affs = affIds.isEmpty ? <Affectation>[] : await (db.select(db.affectations)..where((a) => a.id.isIn(affIds))).get();
    final ops = {
      for (final o
          in affs.isEmpty
              ? <Operation>[]
              : await (db.select(db.operations)..where((o) => o.id.isIn(affs.map((a) => a.operationId).toSet().toList()))).get())
        o.id: o,
    };
    final controles = await (db.select(
      db.controles,
    )..where((c) => c.supprime.equals(false) & c.date.isBiggerOrEqualValue(debut) & c.date.isSmallerThanValue(fin))).get();

    final res = <TrsMachine>[];
    for (final m in machines) {
      var marche = Duration.zero, arret = Duration.zero, marcheEstimable = Duration.zero;
      var estimeProduit = 0.0;
      var faite = 0;
      final piecesMachine = <String>{};
      for (final a in affs.where((a) => a.machineId == m.id)) {
        final op = ops[a.operationId];
        if (op != null) piecesMachine.add(op.pieceId);
        final suite = pts.where((p) => p.affectationId == a.id).toList();
        var marcheA = Duration.zero;
        for (final s in segments(suite, borne)) {
          final d = s.dans(debut, fin);
          if (s.enMarche) {
            marcheA += d;
          } else {
            arret += d;
          }
        }
        marche += marcheA;
        for (final p in suite.where((p) => p.type == 'fin' && !p.horodatage.isBefore(debut))) {
          final q = p.quantiteFaite ?? 0;
          faite += q;
          if (op?.minutesEstimees != null) estimeProduit += q * op!.minutesEstimees!;
        }
        if (op?.minutesEstimees != null) marcheEstimable += marcheA;
      }
      final ctl = controles.where((c) => piecesMachine.contains(c.pieceId));
      res.add(
        TrsMachine(
          machine: m,
          marche: marche,
          arret: arret,
          marcheEstimable: marcheEstimable,
          minutesEstimeesProduites: estimeProduit,
          quantiteFaite: faite,
          quantiteControlee: ctl.fold(0, (t, c) => t + c.quantiteControlee),
          quantiteRejetee: ctl.fold(0, (t, c) => t + c.quantiteRejetee),
        ),
      );
    }
    return res;
  }
}
