import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/periode.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/devis_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';

import '../helpers.dart';

/// Remarques d'Adel du 30/12 : chercher par mois, année ou dates ; commandes en cours / terminées.
void main() {
  test('Periode : bornes comprises, décembre → janvier', () {
    final dec = Periode.mois(2025, 12);
    expect(dec.contient(DateTime(2025, 12)), isTrue);
    expect(dec.contient(DateTime(2025, 12, 31, 23, 59)), isTrue);
    expect(dec.contient(DateTime(2026)), isFalse);
    expect(dec.dernierJour, DateTime(2025, 12, 31));
    final jours = Periode.jours(DateTime(2026, 1, 5, 15), DateTime(2026, 1, 5, 9));
    expect(jours.contient(DateTime(2026, 1, 5, 23)), isTrue, reason: 'un seul jour, entier');
    expect(jours.contient(DateTime(2026, 1, 6)), isFalse);
    expect(Periode.annee(2026).contient(DateTime(2026, 12, 31, 20)), isTrue);
  });

  test('Archive, commandes, BL, à encaisser : la période filtre dans la base', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    final db = c.db;
    await db.into(db.clients).insert(ClientsCompanion.insert(id: const Value('cl'), societe: 'Atlas', societeNormalisee: 'atlas'));
    // 3 commandes : A livrée en janvier 2026 (archivée en mars), B livrée en février, C en cours, D annulée.
    Future<void> commande(String id, DateTime date, {String statut = 'active', String etape = 'archive', String cmd = 'en_cours'}) async {
      await db
          .into(db.commandes)
          .insert(
            CommandesCompanion.insert(
              id: Value('c$id'),
              numero: Value('CMD-$id'),
              clientId: 'cl',
              dateCommande: date,
              delai: date,
              statut: Value(cmd),
            ),
          );
      await db
          .into(db.pieces)
          .insert(
            PiecesCompanion.insert(
              id: Value('p$id'),
              numero: Value('CMD-$id-01'),
              commandeId: 'c$id',
              ligne: 1,
              designation: 'Axe',
              quantite: 1,
              etapeActuelle: Value(etape),
              statut: Value(statut),
              updatedAt: Value(DateTime.utc(2026, 3, 10)),
            ),
          );
    }

    Future<void> bl(String id, DateTime date, {String statut = 'valide'}) async {
      final l = 'l$id${date.month}';
      await db
          .into(db.livraisons)
          .insert(LivraisonsCompanion.insert(id: Value(l), numeroBl: 'BL-$l', clientId: 'cl', date: date, statut: Value(statut)));
      await db
          .into(db.livraisonLignes)
          .insert(LivraisonLignesCompanion.insert(livraisonId: l, pieceId: 'p$id', quantite: 1, prixUnitaire: const Value(100)));
    }

    await commande('A', DateTime.utc(2025, 12, 20), statut: 'archivee');
    await commande('B', DateTime.utc(2026, 1, 20), statut: 'archivee');
    await commande('C', DateTime.utc(2026, 1, 25), etape: 'fabrication');
    await commande('D', DateTime.utc(2026, 1, 26), statut: 'annulee', etape: 'commande', cmd: 'annulee');
    await bl('A', DateTime.utc(2026, 1, 15, 10));
    await bl('A', DateTime.utc(2026, 2, 20), statut: 'annule'); // BL annulé : ne compte pas
    await bl('B', DateTime.utc(2026, 2, 3, 10));

    final suivi = SuiviRepository(db);
    Future<List<PieceSuivi>> archive(Periode? p) =>
        suivi.surveiller(etape: 'archive', inclureArchives: true, recentesDAbord: true, periode: p).first;
    final janvier = await archive(Periode.mois(2026, 1));
    expect(janvier.map((p) => p.piece.id), ['pA'], reason: 'date de livraison, pas de commande ni d’archivage');
    expect(janvier.single.livreeLe, DateTime.utc(2026, 1, 15, 10));
    expect((await archive(Periode.annee(2026))).map((p) => p.piece.id).toSet(), {'pA', 'pB'});
    expect(await archive(Periode.mois(2026, 3)), isEmpty);
    expect(await archive(null), hasLength(2));

    final cmds = CommandesRepository(db, c.historique, horloge: c.horloge);
    Future<Set<String>> liste(StatutCommandes s, [Periode? p]) async =>
        (await cmds.surveiller(statut: s, periode: p).first).map((x) => x.commande.id).toSet();
    expect(await liste(StatutCommandes.enCours), {'cC'});
    expect(await liste(StatutCommandes.terminees), {'cA', 'cB', 'cD'});
    expect(await liste(StatutCommandes.toutes), {'cA', 'cB', 'cC', 'cD'});
    expect(await liste(StatutCommandes.toutes, Periode.mois(2025, 12)), {'cA'});
    expect(await liste(StatutCommandes.terminees, Periode.mois(2026, 1)), {'cB', 'cD'});

    final flux = FluxRepository(db, c.historique, horloge: c.horloge);
    final livraisons = LivraisonsRepository(db, c.historique, flux, horloge: c.horloge);
    final encaissements = EncaissementsRepository(db, c.historique, flux, horloge: c.horloge);
    final fevrier = Periode.mois(2026, 2);
    expect((await livraisons.surveillerBons(periode: fevrier).first).map((b) => b.livraison.id), containsAll(['lB2']));
    expect((await livraisons.surveillerBons(periode: fevrier).first).map((b) => b.livraison.id), isNot(contains('lA1')));
    expect((await encaissements.surveillerAEncaisser(periode: fevrier).first).map((b) => b.livraison.id), ['lB2']);

    final devis = DevisRepository(db, c.historique, horloge: c.horloge);
    expect(await devis.surveiller(periode: fevrier).first, isEmpty);
  });
}
