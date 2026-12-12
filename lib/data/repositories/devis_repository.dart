import 'package:drift/drift.dart';

import '../../core/config/app_config.dart';
import '../../core/util/horloge.dart';
import '../../core/util/numerotation.dart';
import '../db/database.dart';
import 'clients_repository.dart';
import 'commandes_repository.dart';
import 'historique_repository.dart';
import 'sequences_repository.dart';
import 'tarification_repository.dart';

/// Une pièce déjà faite, servant de base au devis.
class ReferenceDevis {
  const ReferenceDevis({
    required this.pieceId,
    required this.numero,
    required this.designation,
    required this.societe,
    required this.date,
    required this.quantite,
    required this.minutes,
    required this.coutTemps,
    required this.matiere,
    required this.tauxManquant,
  });
  final String pieceId;
  final String numero;
  final String designation;
  final String societe;
  final DateTime date;

  /// Quantité FAITE (base du calcul par pièce).
  final int quantite;

  /// Temps réel pointé (min), coût du temps (DA, minutes / 60 × taux machine) et matière payée (DA).
  final double minutes;
  final double coutTemps;
  final double matiere;

  /// Une machine utilisée n'a pas de taux horaire : le coût du temps est incomplet.
  final bool tauxManquant;

  double get minutesParPiece => minutes / quantite;
  double get coutTempsParPiece => coutTemps / quantite;
  double get matiereParPiece => matiere / quantite;
}

/// Proposition pour une ligne de devis (moyenne des dernières pièces identiques).
///
///   minutes / pièce   = moyenne des (temps réel / quantité faite)
///   coût temps / pièce = moyenne des (Σ minutes / 60 × taux machine DA/h) / quantité faite
///   matière / pièce   = moyenne des (Σ prix des achats DA) / quantité faite
///   prix unitaire     = (coût temps + matière) / pièce × (1 + marge / 100)
/// La marge : celle du client, sinon celle de la méthode de tarification active, sinon 0.
class SuggestionDevis {
  const SuggestionDevis({
    required this.references,
    required this.minutesParPiece,
    required this.coutTempsParPiece,
    required this.matiereParPiece,
    required this.margePct,
  });
  final List<ReferenceDevis> references;
  final double? minutesParPiece;
  final double? coutTempsParPiece;
  final double? matiereParPiece;
  final double margePct;

  double? get prixUnitaire =>
      coutTempsParPiece == null ? null : (coutTempsParPiece! + (matiereParPiece ?? 0)) * (1 + margePct / 100);

  /// Calcul pur (testé) à partir des références.
  static SuggestionDevis depuis(List<ReferenceDevis> refs, {required double margePct}) {
    final utiles = refs.where((r) => r.quantite > 0 && r.minutes > 0).toList();
    double? moyenne(double Function(ReferenceDevis) f) =>
        utiles.isEmpty ? null : utiles.fold<double>(0, (t, r) => t + f(r)) / utiles.length;
    return SuggestionDevis(
      references: refs,
      minutesParPiece: moyenne((r) => r.minutesParPiece),
      coutTempsParPiece: moyenne((r) => r.coutTempsParPiece),
      matiereParPiece: moyenne((r) => r.matiereParPiece),
      margePct: margePct,
    );
  }
}

class SaisieLigneDevis {
  const SaisieLigneDevis({
    required this.designation,
    this.reference,
    required this.quantite,
    required this.prixUnitaire,
    this.minutesParPiece,
    this.coutTempsParPiece,
    this.matiereParPiece,
    this.margePct,
  });
  final String designation;
  final String? reference;
  final int quantite;
  final double prixUnitaire;
  final double? minutesParPiece;
  final double? coutTempsParPiece;
  final double? matiereParPiece;
  final double? margePct;
}

class DevisDetail {
  const DevisDetail({required this.devis, required this.societe, required this.lignes});
  final DevisEntete devis;
  final String societe;
  final List<DevisLigne> lignes;
  double get totalHt => lignes.fold(0, (t, l) => t + l.prixUnitaire * l.quantite);
  String get numeroAffiche => devis.numero ?? '—';
}

enum ErreurDevis { sansClient, sansLigne, ligneInvalide, dejaConverti }

class DevisException implements Exception {
  const DevisException(this.erreur);
  final ErreurDevis erreur;
  @override
  String toString() => 'DevisException($erreur)';
}

/// Devis à partir des temps réels (V4 du cahier des charges).
class DevisRepository {
  DevisRepository(this.db, this.historique, {Horloge? horloge})
      : horloge = horloge ?? const HorlogeSysteme(),
        sequences = SequencesRepository(db, horloge: horloge);
  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;
  final SequencesRepository sequences;

  static const statuts = ['brouillon', 'envoye', 'accepte', 'refuse'];

  /// Dernières pièces terminées de même désignation (même client d'abord), avec leurs temps réels.
  Future<List<ReferenceDevis>> references(String designation, {String? clientId, int limite = 5}) async {
    final cle = ClientsRepository.normaliser(designation);
    if (cle.isEmpty) return const [];
    final rows = await db.customSelect(
      '''
SELECT p.id, IFNULL(p.numero, '—') AS numero, p.designation, p.quantite_faite AS qf, cl.societe, c.date_commande AS d, c.client_id AS cid
FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
WHERE p.supprime = 0 AND p.quantite_faite > 0
ORDER BY CASE WHEN c.client_id = ?1 THEN 0 ELSE 1 END, c.date_commande DESC
LIMIT 400''',
      variables: [Variable<String>(clientId)],
      readsFrom: {db.pieces, db.commandes, db.clients},
    ).get();
    final tarif = TarificationRepository(db, historique, horloge: horloge);
    final res = <ReferenceDevis>[];
    for (final r in rows) {
      if (ClientsRepository.normaliser(r.read<String>('designation')) != cle) continue;
      final id = r.read<String>('id');
      final temps = await tarif.tempsParMachine(id);
      final minutes = temps.fold<double>(0, (t, x) => t + x.minutes);
      if (minutes <= 0) continue;
      final achats = await (db.select(db.achats)..where((a) => a.pieceId.equals(id) & a.statut.equals('valide') & a.supprime.equals(false))).get();
      res.add(ReferenceDevis(
        pieceId: id,
        numero: r.read<String>('numero'),
        designation: r.read<String>('designation'),
        societe: r.read<String>('societe'),
        date: DateTime.parse(r.read<String>('d')),
        quantite: r.read<int>('qf'),
        minutes: minutes,
        coutTemps: temps.fold<double>(0, (t, x) => t + (x.tauxHoraire == null ? 0 : x.minutes / 60 * x.tauxHoraire!)),
        matiere: achats.fold<double>(0, (t, a) => t + (a.prix ?? 0)),
        tauxManquant: temps.any((x) => x.tauxHoraire == null && x.minutes > 0),
      ));
      if (res.length >= limite) break;
    }
    return res;
  }

  Future<SuggestionDevis> suggerer(String designation, {required String clientId}) async {
    final client = await (db.select(db.clients)..where((c) => c.id.equals(clientId))).getSingleOrNull();
    final methode = await TarificationRepository(db, historique, horloge: horloge).methodeActive();
    return SuggestionDevis.depuis(await references(designation, clientId: clientId),
        margePct: client?.margePct ?? methode?.methode.margePct ?? 0);
  }

  Future<String> _prefixe() async {
    final r = await (db.select(db.parametres)..where((p) => p.cle.equals('prefixe_devis'))).getSingleOrNull();
    final v = r?.valeur.replaceAll('"', '');
    return (v == null || v.isEmpty) ? AppConfig.prefixeDevis : v;
  }

  Future<String> _numero(DateTime date) async {
    final annee = date.year;
    return Numerotation.serie(await _prefixe(), annee, await sequences.prochain('DEV', annee: annee));
  }

  Future<String> creer({
    required String clientId,
    required List<SaisieLigneDevis> lignes,
    int validiteJours = 30,
    String? note,
    required bool surServeur,
    required Acteur acteur,
  }) =>
      db.transaction(() async {
        if (clientId.isEmpty) throw const DevisException(ErreurDevis.sansClient);
        if (lignes.isEmpty) throw const DevisException(ErreurDevis.sansLigne);
        for (final l in lignes) {
          if (l.designation.trim().isEmpty || l.quantite <= 0 || l.prixUnitaire < 0) throw const DevisException(ErreurDevis.ligneInvalide);
        }
        final now = horloge.maintenant();
        final id = (await db.into(db.devisEntetes).insertReturning(DevisEntetesCompanion.insert(
          numero: Value(surServeur ? await _numero(now) : null),
          clientId: clientId,
          date: now,
          validiteJours: Value(validiteJours),
          note: Value(note == null || note.trim().isEmpty ? null : note.trim()),
          createdAt: Value(now),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        )))
            .id;
        for (var i = 0; i < lignes.length; i++) {
          final l = lignes[i];
          await db.into(db.devisLignes).insert(DevisLignesCompanion.insert(
                devisId: id,
                ordre: i + 1,
                designation: l.designation.trim(),
                reference: Value(l.reference == null || l.reference!.trim().isEmpty ? null : l.reference!.trim()),
                quantite: l.quantite,
                minutesParPiece: Value(l.minutesParPiece),
                coutTempsParPiece: Value(l.coutTempsParPiece),
                matiereParPiece: Value(l.matiereParPiece),
                margePct: Value(l.margePct),
                prixUnitaire: l.prixUnitaire,
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ));
        }
        await historique.journaliser(acteur: acteur, entite: 'devis', entiteId: id, action: 'devis_cree', details: {'lignes': lignes.length});
        return id;
      });

  /// Numéros des devis faits hors ligne (appelé sur le Serveur comme pour les commandes).
  Future<void> completer() => db.transaction(() async {
        final sans = await (db.select(db.devisEntetes)
              ..where((d) => d.numero.isNull() & d.supprime.equals(false))
              ..orderBy([(d) => OrderingTerm.asc(d.createdAt)]))
            .get();
        for (final d in sans) {
          await (db.update(db.devisEntetes)..where((x) => x.id.equals(d.id)))
              .write(DevisEntetesCompanion(numero: Value(await _numero(d.date)), updatedAt: Value(horloge.maintenant())));
        }
      });

  Future<void> changerStatut(String devisId, String statut, {required Acteur acteur}) async {
    final now = horloge.maintenant();
    await (db.update(db.devisEntetes)..where((d) => d.id.equals(devisId)))
        .write(DevisEntetesCompanion(statut: Value(statut), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
    await historique.journaliser(acteur: acteur, entite: 'devis', entiteId: devisId, action: 'devis_$statut');
  }

  /// Devis accepté → commande (mêmes lignes), délai choisi.
  Future<String> convertirEnCommande(String devisId, {required DateTime delai, required bool surServeur, required Acteur acteur}) =>
      db.transaction(() async {
        final d = await detail(devisId);
        if (d.devis.commandeId != null) throw const DevisException(ErreurDevis.dejaConverti);
        final cmd = await CommandesRepository(db, historique, horloge: horloge).creer(
          SaisieCommande(
            clientId: d.devis.clientId,
            delai: delai,
            lignes: [for (final l in d.lignes) SaisieLigne(designation: l.designation, reference: l.reference, quantite: l.quantite)],
          ),
          acteur: acteur,
          surServeur: surServeur,
        );
        final now = horloge.maintenant();
        await (db.update(db.devisEntetes)..where((x) => x.id.equals(devisId))).write(DevisEntetesCompanion(
            statut: const Value('accepte'), commandeId: Value(cmd), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
        await historique.journaliser(acteur: acteur, entite: 'devis', entiteId: devisId, action: 'devis_converti', details: {'commande': cmd});
        return cmd;
      });

  Future<DevisDetail> detail(String devisId) async {
    final d = await (db.select(db.devisEntetes)..where((x) => x.id.equals(devisId))).getSingle();
    final c = await (db.select(db.clients)..where((x) => x.id.equals(d.clientId))).getSingle();
    final lignes = await (db.select(db.devisLignes)
          ..where((l) => l.devisId.equals(devisId) & l.supprime.equals(false))
          ..orderBy([(l) => OrderingTerm.asc(l.ordre)]))
        .get();
    return DevisDetail(devis: d, societe: c.societe, lignes: lignes);
  }

  Stream<List<DevisDetail>> surveiller({int limite = 300}) => (db.select(db.devisEntetes)
        ..where((d) => d.supprime.equals(false))
        ..orderBy([(d) => OrderingTerm.desc(d.date)])
        ..limit(limite))
      .watch()
      .asyncMap((ds) async {
        if (ds.isEmpty) return const <DevisDetail>[];
        final ids = ds.map((d) => d.id).toList();
        final lignes = await (db.select(db.devisLignes)
              ..where((l) => l.devisId.isIn(ids) & l.supprime.equals(false))
              ..orderBy([(l) => OrderingTerm.asc(l.ordre)]))
            .get();
        final clients = {
          for (final c in await (db.select(db.clients)..where((c) => c.id.isIn(ds.map((d) => d.clientId).toSet().toList()))).get()) c.id: c.societe,
        };
        return [
          for (final d in ds)
            DevisDetail(devis: d, societe: clients[d.clientId] ?? '?', lignes: [for (final l in lignes) if (l.devisId == d.id) l]),
        ];
      });
}
