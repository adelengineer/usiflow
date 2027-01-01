import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import 'historique_repository.dart';

enum ErreurJournee {
  /// « Fin de journée » refusée : un travail est encore en cours (le mettre en pause ou FIN d'abord).
  travailEnCours,

  /// « Début de journée » alors qu'une journée est déjà ouverte.
  dejaCommencee,

  /// « Fin de journée » sans journée ouverte.
  pasCommencee,
}

class JourneeException implements Exception {
  const JourneeException(this.erreur);
  final ErreurJournee erreur;
  @override
  String toString() => 'JourneeException($erreur)';
}

/// Présence d'un ouvrier pour la journée affichée.
class PresenceJour {
  const PresenceJour({required this.ouvrierId, required this.nom, required this.debut, this.fin, required this.duree});
  final String ouvrierId;
  final String nom;

  /// Première arrivée du jour (UTC).
  final DateTime debut;

  /// Dernier départ du jour, null = encore présent.
  final DateTime? fin;

  /// Somme des périodes de présence du jour.
  final Duration duree;
  bool get present => fin == null;
}

/// Un arrêt (PAUSE → REPRISE/FIN suivante) pendant la journée.
class ArretJour {
  const ArretJour({
    required this.ouvrierId,
    required this.ouvrierNom,
    required this.machineId,
    required this.machineNom,
    required this.pieceId,
    required this.pieceNumero,
    required this.designation,
    required this.motif,
    required this.debut,
    required this.fin,
    required this.enCours,
  });
  final String ouvrierId;
  final String? pieceId;
  final String ouvrierNom;
  final String machineId;
  final String machineNom;
  final String pieceNumero;
  final String designation;

  /// Motif de la pause (null = motif supprimé ou inconnu).
  final Motif? motif;
  final DateTime debut;

  /// Reprise / FIN suivante, ou « maintenant » si l'arrêt dure encore.
  final DateTime fin;
  final bool enCours;
  Duration get duree => fin.difference(debut);
}

/// Total des arrêts d'un motif (ou d'un ouvrier / d'une machine).
class TotalArret {
  const TotalArret({required this.cle, required this.libelleBrut, this.motif, required this.duree, required this.nombre});

  /// Identifiant du motif, de l'ouvrier ou de la machine.
  final String cle;

  /// Nom de l'ouvrier ou de la machine (null pour un motif : traduit à l'affichage).
  final String? libelleBrut;
  final Motif? motif;
  final Duration duree;
  final int nombre;
}

class ArretsDuJour {
  const ArretsDuJour({required this.arrets, required this.parMotif, required this.parOuvrier, required this.parMachine});
  final List<ArretJour> arrets;
  final List<TotalArret> parMotif;
  final List<TotalArret> parOuvrier;
  final List<TotalArret> parMachine;
  Duration get total => arrets.fold(Duration.zero, (s, a) => s + a.duree);
}

/// « Début de journée » / « Fin de journée » de l'ouvrier et rapport des arrêts du jour.
class JourneeRepository {
  JourneeRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  /// Bornes UTC du jour local qui contient [jour].
  static (DateTime, DateTime) bornesJour(DateTime jour) {
    final l = jour.toLocal();
    final debut = DateTime(l.year, l.month, l.day);
    final fin = DateTime(l.year, l.month, l.day + 1);
    return (debut.toUtc(), fin.toUtc());
  }

  Future<Presence?> journeeOuverte(String ouvrierId) =>
      (db.select(db.presences)
            ..where((p) => p.ouvrierId.equals(ouvrierId) & p.fin.isNull() & p.supprime.equals(false))
            ..orderBy([(p) => OrderingTerm.desc(p.debut)])
            ..limit(1))
          .getSingleOrNull();

  Stream<Presence?> surveillerJourneeOuverte(String ouvrierId) =>
      (db.select(db.presences)
            ..where((p) => p.ouvrierId.equals(ouvrierId) & p.fin.isNull() & p.supprime.equals(false))
            ..orderBy([(p) => OrderingTerm.desc(p.debut)])
            ..limit(1))
          .watchSingleOrNull();

  Future<String> commencerJournee(String ouvrierId, {required Acteur acteur, String source = 'application'}) => db.transaction(() async {
    if (await journeeOuverte(ouvrierId) != null) throw const JourneeException(ErreurJournee.dejaCommencee);
    return _ouvrir(ouvrierId, acteur, source);
  });

  /// Appelé au premier DÉBUT d'un travail : ouvre la journée si l'ouvrier a oublié.
  Future<void> commencerSiBesoin(String ouvrierId, {required Acteur acteur}) async {
    if (ouvrierId.isEmpty) return;
    if (await journeeOuverte(ouvrierId) != null) return;
    await _ouvrir(ouvrierId, acteur, 'automatique');
  }

  Future<String> _ouvrir(String ouvrierId, Acteur acteur, String source) async {
    final now = horloge.maintenant();
    final id =
        (await db
                .into(db.presences)
                .insertReturning(
                  PresencesCompanion.insert(
                    ouvrierId: ouvrierId,
                    debut: now,
                    source: Value(source),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    await historique.journaliser(
      acteur: acteur,
      entite: 'presence',
      entiteId: id,
      action: 'debut_journee',
      details: {'ouvrier': ouvrierId, 'source': source},
    );
    return id;
  }

  Future<void> terminerJournee(String ouvrierId, {required Acteur acteur}) => db.transaction(() async {
    final p = await journeeOuverte(ouvrierId);
    if (p == null) throw const JourneeException(ErreurJournee.pasCommencee);
    final enCours = await db
        .customSelect(
          '''
SELECT 1 FROM affectation a
WHERE a.ouvrier_id = ?1 AND a.supprime = 0 AND a.statut = 'en_cours'
  AND (SELECT type FROM pointage pt WHERE pt.affectation_id = a.id AND pt.supprime = 0
       ORDER BY pt.horodatage DESC LIMIT 1) IN ('reglage','debut','reprise')
LIMIT 1''',
          variables: [Variable.withString(ouvrierId)],
        )
        .getSingleOrNull();
    if (enCours != null) throw const JourneeException(ErreurJournee.travailEnCours);
    final now = horloge.maintenant();
    await (db.update(db.presences)..where((x) => x.id.equals(p.id))).write(
      PresencesCompanion(fin: Value(now), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'presence',
      entiteId: p.id,
      action: 'fin_journee',
      details: {'ouvrier': ouvrierId},
    );
  });

  /// Présences du jour local [jour], une ligne par ouvrier.
  Future<List<PresenceJour>> presencesDuJour(DateTime jour) async {
    final (d, f) = bornesJour(jour);
    final now = horloge.maintenant();
    final lignes =
        await (db.select(db.presences)
              ..where((p) => p.supprime.equals(false) & p.debut.isSmallerThanValue(f) & (p.fin.isNull() | p.fin.isBiggerOrEqualValue(d)))
              ..orderBy([(p) => OrderingTerm.asc(p.debut)]))
            .get();
    final noms = await _nomsUtilisateurs(lignes.map((p) => p.ouvrierId).toSet());
    final parOuvrier = <String, List<Presence>>{};
    for (final p in lignes) {
      parOuvrier.putIfAbsent(p.ouvrierId, () => []).add(p);
    }
    final res = <PresenceJour>[];
    for (final e in parOuvrier.entries) {
      var duree = Duration.zero;
      for (final p in e.value) {
        final a = p.debut.isBefore(d) ? d : p.debut;
        final finP = p.fin ?? (now.isBefore(f) ? now : f);
        final b = finP.isAfter(f) ? f : finP;
        if (b.isAfter(a)) duree += b.difference(a);
      }
      final ouverte = e.value.any((p) => p.fin == null);
      res.add(
        PresenceJour(
          ouvrierId: e.key,
          nom: noms[e.key] ?? '?',
          debut: e.value.first.debut,
          fin: ouverte ? null : e.value.map((p) => p.fin!).reduce((a, b) => a.isAfter(b) ? a : b),
          duree: duree,
        ),
      );
    }
    res.sort((a, b) => a.nom.toLowerCase().compareTo(b.nom.toLowerCase()));
    return res;
  }

  /// Arrêts du jour local [jour] : chaque PAUSE jusqu'à la REPRISE / FIN suivante
  /// sur la même affectation, ou « maintenant » si elle dure encore.
  /// Avec totaux par motif, par ouvrier et par machine (du plus long au plus court).
  Future<ArretsDuJour> arretsDuJour(DateTime jour) {
    final (d, f) = bornesJour(jour);
    return arretsEntre(d, f);
  }

  /// Arrêts commencés dans [d, f) (UTC), même calcul que [arretsDuJour].
  Future<ArretsDuJour> arretsEntre(DateTime d, DateTime f) async {
    final now = horloge.maintenant();
    final pauses =
        await (db.select(db.pointages)
              ..where(
                (p) =>
                    p.supprime.equals(false) &
                    p.type.equals('pause') &
                    p.horodatage.isBiggerOrEqualValue(d) &
                    p.horodatage.isSmallerThanValue(f),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.horodatage)]))
            .get();
    if (pauses.isEmpty) return const ArretsDuJour(arrets: [], parMotif: [], parOuvrier: [], parMachine: []);

    final affIds = pauses.map((p) => p.affectationId).toSet().toList();
    final suivants =
        await (db.select(db.pointages)
              ..where((p) => p.supprime.equals(false) & p.affectationId.isIn(affIds) & p.horodatage.isBiggerOrEqualValue(d))
              ..orderBy([(p) => OrderingTerm.asc(p.horodatage)]))
            .get();
    final parAff = <String, List<Pointage>>{};
    for (final p in suivants) {
      parAff.putIfAbsent(p.affectationId, () => []).add(p);
    }

    final affs = {for (final a in await (db.select(db.affectations)..where((a) => a.id.isIn(affIds))).get()) a.id: a};
    final ops = {
      for (final o in await (db.select(
        db.operations,
      )..where((o) => o.id.isIn(affs.values.map((a) => a.operationId).toSet().toList()))).get())
        o.id: o,
    };
    final pieces = {
      for (final p in await (db.select(db.pieces)..where((p) => p.id.isIn(ops.values.map((o) => o.pieceId).toSet().toList()))).get())
        p.id: p,
    };
    final machines = {
      for (final m in await (db.select(db.machines)..where((m) => m.id.isIn(affs.values.map((a) => a.machineId).toSet().toList()))).get())
        m.id: m,
    };
    final motifs = {for (final m in await db.select(db.motifs).get()) m.id: m};
    final noms = await _nomsUtilisateurs(pauses.map((p) => p.ouvrierId).toSet());

    final arrets = <ArretJour>[];
    for (final p in pauses) {
      final suite = parAff[p.affectationId] ?? const <Pointage>[];
      final apres = suite.where((s) => s.horodatage.isAfter(p.horodatage) && s.type != 'pause');
      final DateTime fin;
      final bool enCours;
      if (apres.isNotEmpty) {
        fin = apres.first.horodatage;
        enCours = false;
      } else {
        fin = now.isBefore(f) ? now : f;
        enCours = now.isBefore(f);
      }
      if (!fin.isAfter(p.horodatage)) continue;
      final a = affs[p.affectationId];
      final o = a == null ? null : ops[a.operationId];
      final pc = o == null ? null : pieces[o.pieceId];
      arrets.add(
        ArretJour(
          ouvrierId: p.ouvrierId,
          ouvrierNom: noms[p.ouvrierId] ?? '?',
          machineId: a?.machineId ?? '',
          machineNom: a == null ? '?' : (machines[a.machineId]?.nom ?? '?'),
          pieceId: pc?.id,
          pieceNumero: pc?.numero ?? '—',
          designation: pc?.designation ?? '',
          motif: p.motifPauseId == null ? null : motifs[p.motifPauseId],
          debut: p.horodatage,
          fin: fin,
          enCours: enCours,
        ),
      );
    }

    List<TotalArret> totaux(String Function(ArretJour) cle, String? Function(ArretJour) libelle, {bool motif = false}) {
      final m = <String, (Duration, int, ArretJour)>{};
      for (final a in arrets) {
        final k = cle(a);
        final v = m[k];
        m[k] = v == null ? (a.duree, 1, a) : (v.$1 + a.duree, v.$2 + 1, v.$3);
      }
      final l = [
        for (final e in m.entries)
          TotalArret(
            cle: e.key,
            libelleBrut: libelle(e.value.$3),
            motif: motif ? e.value.$3.motif : null,
            duree: e.value.$1,
            nombre: e.value.$2,
          ),
      ]..sort((a, b) => b.duree.compareTo(a.duree));
      return l;
    }

    return ArretsDuJour(
      arrets: arrets,
      parMotif: totaux((a) => a.motif?.id ?? '', (_) => null, motif: true),
      parOuvrier: totaux((a) => a.ouvrierId, (a) => a.ouvrierNom),
      parMachine: totaux((a) => a.machineId, (a) => a.machineNom),
    );
  }

  Future<Map<String, String>> _nomsUtilisateurs(Set<String> ids) async {
    if (ids.isEmpty) return const {};
    final us = await (db.select(db.utilisateurs)..where((u) => u.id.isIn(ids.toList()))).get();
    return {for (final u in us) u.id: u.nom};
  }
}
