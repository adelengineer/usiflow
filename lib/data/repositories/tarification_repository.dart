import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import 'flux_repository.dart';
import 'historique_repository.dart';

/// Méthode de tarification choisie par l'atelier (cahier des charges § 3, Tarification).
/// Aucune valeur par défaut de taux ni de marge : tout vient des Paramètres.
class MethodeTarif {
  const MethodeTarif({this.temps = true, this.matiere = true, this.fraisExterieurs = true, this.margePct});
  final bool temps;
  final bool matiere;
  final bool fraisExterieurs;

  /// Marge en %, null = pas de marge (le prix proposé est le coût).
  final double? margePct;

  Map<String, Object?> toJson() => {'temps': temps, 'matiere': matiere, 'frais_exterieurs': fraisExterieurs, 'marge_pct': margePct};

  factory MethodeTarif.fromJson(Map<String, Object?> j) => MethodeTarif(
    temps: j['temps'] as bool? ?? true,
    matiere: j['matiere'] as bool? ?? true,
    fraisExterieurs: j['frais_exterieurs'] as bool? ?? true,
    margePct: (j['marge_pct'] as num?)?.toDouble(),
  );
}

/// Ce qui empêche de proposer un prix complet.
enum ManqueTarif { tauxMachine, tempsNonSaisi, prixMatiere }

/// Temps pointé sur une machine (minutes) et son taux horaire (DA/h, null = non saisi).
class TempsMachine {
  const TempsMachine(this.machine, this.minutes, this.tauxHoraire);
  final String machine;
  final double minutes;
  final double? tauxHoraire;
}

/// Prix proposé, détaillé, en DA.
///
///   coût temps      = Σ machines (minutes / 60 × taux horaire DA/h)
///   coût matière    = Σ prix payés des achats valides de la pièce (DA)
///   frais extérieurs= Σ coûts de sous-traitance de la pièce (DA)
///   total           = (coût temps + coût matière + frais extérieurs) × (1 + marge / 100)
///                     + frais divers (R4 : transport, emballage… sans marge)
///   prix unitaire   = total / quantité commandée
///
/// R2 : le temps des retouches (affectations de retouche) n'est PAS compté par défaut
/// (l'erreur vient de l'atelier) ; « Facturer la retouche » l'ajoute.
class PropositionPrix {
  const PropositionPrix({
    required this.coutTemps,
    required this.coutMatiere,
    required this.fraisExterieurs,
    required this.margePct,
    required this.quantite,
    required this.manques,
    required this.temps,
    this.fraisDivers = const [],
    this.minutesRetouche = 0,
    this.retoucheFacturee = false,
  });
  final double coutTemps;
  final double coutMatiere;
  final double fraisExterieurs;
  final double margePct;
  final int quantite;
  final Set<ManqueTarif> manques;
  final List<TempsMachine> temps;

  /// R4 — lignes libres (libellé, DA) ajoutées au total, sans marge.
  final List<({String libelle, double montant})> fraisDivers;

  /// R2 — minutes de retouche de la pièce et si elles sont comptées.
  final double minutesRetouche;
  final bool retoucheFacturee;

  double get totalFraisDivers => fraisDivers.fold(0, (s, f) => s + f.montant);
  double get cout => coutTemps + coutMatiere + fraisExterieurs;
  double get total => cout * (1 + margePct / 100) + totalFraisDivers;
  double get unitaire => quantite <= 0 ? 0 : total / quantite;

  Map<String, Object?> toJson() => {
    'unite': 'DA',
    'cout_temps': coutTemps,
    'cout_matiere': coutMatiere,
    'frais_exterieurs': fraisExterieurs,
    'marge_pct': margePct,
    'quantite': quantite,
    'total': total,
    'unitaire': unitaire,
    if (fraisDivers.isNotEmpty)
      'frais_divers': [
        for (final f in fraisDivers) {'libelle': f.libelle, 'montant': f.montant},
      ],
    if (minutesRetouche > 0) 'minutes_retouche': minutesRetouche,
    if (minutesRetouche > 0) 'retouche_facturee': retoucheFacturee,
    'temps': [
      for (final t in temps) {'machine': t.machine, 'minutes': t.minutes, 'taux_da_h': t.tauxHoraire},
    ],
    'manques': [for (final m in manques) m.name],
  };

  /// Calcul pur (testé).
  static PropositionPrix calculer({
    required MethodeTarif methode,
    required List<TempsMachine> temps,
    required List<double?> prixAchats,
    required List<double?> coutsExterieurs,
    required int quantite,
    double? margeClientPct,
    bool tempsNonSaisi = false,
    List<({String libelle, double montant})> fraisDivers = const [],
    double minutesRetouche = 0,
    bool retoucheFacturee = false,
  }) {
    final manques = <ManqueTarif>{};
    var coutTemps = 0.0;
    if (methode.temps) {
      if (tempsNonSaisi) manques.add(ManqueTarif.tempsNonSaisi);
      for (final t in temps) {
        if (t.tauxHoraire == null) {
          if (t.minutes > 0) manques.add(ManqueTarif.tauxMachine);
          continue;
        }
        coutTemps += t.minutes / 60 * t.tauxHoraire!;
      }
    }
    var coutMatiere = 0.0;
    if (methode.matiere) {
      for (final p in prixAchats) {
        if (p == null) {
          manques.add(ManqueTarif.prixMatiere);
        } else {
          coutMatiere += p;
        }
      }
    }
    var frais = 0.0;
    if (methode.fraisExterieurs) {
      for (final c in coutsExterieurs) {
        frais += c ?? 0;
      }
    }
    return PropositionPrix(
      coutTemps: coutTemps,
      coutMatiere: coutMatiere,
      fraisExterieurs: frais,
      margePct: margeClientPct ?? methode.margePct ?? 0,
      quantite: quantite,
      manques: manques,
      temps: temps,
      fraisDivers: fraisDivers,
      minutesRetouche: minutesRetouche,
      retoucheFacturee: retoucheFacturee,
    );
  }
}

class TarificationRepository {
  TarificationRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  Future<MethodesTarificationData?> _active() =>
      (db.select(db.methodesTarification)
            ..where((m) => m.active.equals(true) & m.supprime.equals(false))
            ..orderBy([(m) => OrderingTerm.desc(m.version)])
            ..limit(1))
          .getSingleOrNull();

  /// Méthode active, ou null si l'atelier n'en a pas défini (prix 100 % manuel).
  Future<({String id, int version, MethodeTarif methode})?> methodeActive() async {
    final m = await _active();
    if (m == null) return null;
    return (id: m.id, version: m.version, methode: MethodeTarif.fromJson(jsonDecode(m.definition) as Map<String, Object?>));
  }

  Stream<MethodeTarif?> surveillerMethode() =>
      (db.select(db.methodesTarification)
            ..where((m) => m.active.equals(true) & m.supprime.equals(false))
            ..orderBy([(m) => OrderingTerm.desc(m.version)])
            ..limit(1))
          .watchSingleOrNull()
          .map((m) => m == null ? null : MethodeTarif.fromJson(jsonDecode(m.definition) as Map<String, Object?>));

  /// Chaque modification crée une NOUVELLE version : les prix déjà faits gardent la leur.
  Future<int> enregistrerMethode(MethodeTarif m, {required Acteur acteur}) => db.transaction(() async {
    final now = horloge.maintenant();
    final derniere = await db.customSelect('SELECT IFNULL(MAX(version), 0) AS v FROM methode_tarification').getSingle();
    final version = derniere.read<int>('v') + 1;
    await (db.update(db.methodesTarification)..where((x) => x.active.equals(true))).write(
      MethodesTarificationCompanion(active: const Value(false), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await db
        .into(db.methodesTarification)
        .insert(
          MethodesTarificationCompanion.insert(
            version: version,
            definition: jsonEncode(m.toJson()),
            active: const Value(true),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await historique.journaliser(acteur: acteur, entite: 'methode_tarification', action: 'nouvelle_version', details: {'version': version});
    return version;
  });

  /// Retour au prix 100 % manuel.
  Future<void> desactiver({required Acteur acteur}) async {
    await (db.update(db.methodesTarification)..where((x) => x.active.equals(true))).write(
      MethodesTarificationCompanion(
        active: const Value(false),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'methode_tarification', action: 'desactivation');
  }

  /// Temps réel par machine (minutes), à partir des pointages. [retouche] : null = tout,
  /// false = sans les retouches, true = les retouches seulement.
  Future<List<TempsMachine>> tempsParMachine(String pieceId, {bool? retouche}) async {
    final rows = await db
        .customSelect(
          '''
SELECT m.nom AS machine, m.taux_horaire AS taux, pt.affectation_id AS a, pt.type AS t, pt.horodatage AS h
FROM pointage pt JOIN affectation af ON af.id = pt.affectation_id JOIN operation o ON o.id = af.operation_id
JOIN machine m ON m.id = af.machine_id
WHERE o.piece_id = ?1 AND pt.supprime = 0 AND (?2 IS NULL OR af.retouche = ?2) ORDER BY m.nom, pt.affectation_id, pt.horodatage''',
          variables: [Variable.withString(pieceId), Variable<int>(retouche == null ? null : (retouche ? 1 : 0))],
        )
        .get();
    final parMachine = <String, (double?, List<(String, String, DateTime)>)>{};
    for (final r in rows) {
      final e = parMachine.putIfAbsent(r.read<String>('machine'), () => (r.readNullable<double>('taux'), []));
      e.$2.add((r.read<String>('a'), r.read<String>('t'), DateTime.parse(r.read<String>('h'))));
    }
    return [for (final e in parMachine.entries) TempsMachine(e.key, FluxRepository.calculerMinutes(e.value.$2), e.value.$1)];
  }

  /// Prix proposé selon la méthode active ; null si aucune méthode.
  /// Ce que la pièce a déjà coûté en matière et en sous-traitance, même sans méthode de calcul.
  Future<({double matiere, double exterieur})> coutsConnus(String pieceId) async {
    final r = await db
        .customSelect(
          "SELECT (SELECT IFNULL(SUM(prix), 0) FROM achat WHERE piece_id = ?1 AND statut = 'valide' AND supprime = 0) AS m, "
          "(SELECT IFNULL(SUM(cout), 0) FROM sous_traitance WHERE piece_id = ?1 AND statut <> 'annule' AND supprime = 0) AS e",
          variables: [Variable.withString(pieceId)],
        )
        .getSingle();
    return (matiere: r.read<double>('m'), exterieur: r.read<double>('e'));
  }

  Future<PropositionPrix?> proposer(
    String pieceId, {
    bool facturerRetouche = false,
    List<({String libelle, double montant})> fraisDivers = const [],
  }) async {
    final m = await methodeActive();
    if (m == null) return null;
    final p = await (db.select(db.pieces)..where((x) => x.id.equals(pieceId))).getSingle();
    final marge = await db
        .customSelect(
          'SELECT cl.marge_pct AS m FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id WHERE p.id = ?1',
          variables: [Variable.withString(pieceId)],
        )
        .getSingle();
    final achats = await (db.select(
      db.achats,
    )..where((a) => a.pieceId.equals(pieceId) & a.statut.equals('valide') & a.supprime.equals(false))).get();
    final ext = await (db.select(
      db.sousTraitances,
    )..where((s) => s.pieceId.equals(pieceId) & s.supprime.equals(false) & s.statut.equals('annule').not())).get();
    final retouches = await tempsParMachine(pieceId, retouche: true);
    return PropositionPrix.calculer(
      methode: m.methode,
      temps: await tempsParMachine(pieceId, retouche: facturerRetouche ? null : false),
      fraisDivers: fraisDivers,
      minutesRetouche: retouches.fold(0.0, (s, t) => s + t.minutes),
      retoucheFacturee: facturerRetouche,
      prixAchats: [for (final a in achats) a.prix],
      coutsExterieurs: [for (final s in ext) s.cout],
      quantite: p.quantite,
      margeClientPct: marge.readNullable<double>('m'),
      tempsNonSaisi: p.tempsNonSaisi,
    );
  }
}
