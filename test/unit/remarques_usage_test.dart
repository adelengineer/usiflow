import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/changements_commande_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/recherche_repository.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';
import 'package:usiflow/features/commun/filtres.dart';

import '../helpers.dart';

/// Remarques d'usage de décembre 2026 : retrouver, dater, savoir si c'est payé.
void main() {
  late Contexte c;
  late FluxRepository flux;
  late CommandesRepository commandes;
  late AtelierRepository atelier;
  late ChangementsCommandeRepository changements;
  late LivraisonsRepository livraisons;
  late EncaissementsRepository enc;
  late SuiviRepository suivi;
  late Acteur resp;
  late String atlas, eniem, karim, tour;

  setUp(() async {
    c = Contexte(await baseDeTest(), maintenant: DateTime(2026, 12, 14, 9).toUtc());
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
    changements = ChangementsCommandeRepository(c.db, c.historique, flux, atelier, horloge: c.horloge);
    livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
    enc = EncaissementsRepository(c.db, c.historique, flux, horloge: c.horloge);
    suivi = SuiviRepository(c.db, horloge: c.horloge);
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    karim = await c.creerOuvrier('Karim');
    final clients = ClientsRepository(c.db, c.historique, horloge: c.horloge);
    atlas = await clients.creer(const SaisieClient(societe: 'SARL Atlas Industrie'), acteur: resp);
    eniem = await clients.creer(const SaisieClient(societe: 'ENIEM'), acteur: resp);
    tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
      acteur: resp,
    );
  });
  tearDown(() => c.db.close());

  Future<(String, List<Piece>)> commande(String client, List<String> pieces, {DateTime? delai}) async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: client,
        delai: delai ?? DateTime.utc(2026, 12, 20),
        matiereClient: true,
        lignes: [for (final d in pieces) SaisieLigne(designation: d, quantite: 10)],
      ),
      acteur: resp,
      surServeur: true,
    );
    return (id, await commandes.pieces(id));
  }

  Future<void> jusqua(String piece, String etape) async {
    while ((await flux.piece(piece)).etapeActuelle != etape) {
      await flux.avancer(piece, acteur: resp);
    }
  }

  test('recherche : chaque mot dans n’importe quel champ, client + en retard', () async {
    final (_, a) = await commande(atlas, ['Flasque Ø120', 'Bague']);
    await commande(eniem, ['Flasque carré'], delai: DateTime.utc(2026, 12, 15));
    c.horloge.avancer(const Duration(days: 3));
    expect([for (final p in await suivi.surveiller(filtre: 'flasque').first) p.societe], hasLength(2));
    expect([for (final p in await suivi.surveiller(filtre: 'atlas flasque').first) p.piece.id], [a.first.id]);
    expect([
      for (final p in await suivi.surveiller(clientId: atlas).first) p.piece.designation,
    ], unorderedEquals(['Flasque Ø120', 'Bague']));
    expect([for (final p in await suivi.surveiller(enRetard: true).first) p.piece.designation], ['Flasque carré']);
    // Caractères spéciaux de SQL cherchés tels quels.
    expect(await suivi.surveiller(filtre: '%').first, isEmpty);
    expect(await suivi.surveiller(filtre: "l'axe").first, isEmpty);
    final r = await RechercheRepository(c.db).rechercher('industrie bague');
    expect(r.single.numero, a.last.numero);
    // Commandes : trouvées par la désignation d'une pièce.
    expect((await commandes.surveiller(filtre: 'flasque atlas').first).single.societe, 'SARL Atlas Industrie');
  });

  test('filtres en mémoire : casse et accents ignorés', () {
    expect(correspond('PIECE recue', ['Pièce', 'Reçue le 3']), isTrue);
    expect(correspond('piece envoyee', ['Pièce', 'Reçue']), isFalse);
    expect(correspond('  ', [null]), isTrue);
    expect(correspond('حلقة', ['حلقة فولاذ']), isTrue);
  });

  test('délai changé en Fabrication : toute la commande, lignes avec leur propre délai au choix', () async {
    final (cmd, ps) = await commande(atlas, ['Axe', 'Bague', 'Vis']);
    final [axe, bague, vis] = [for (final p in ps) p.id];
    for (final p in [axe, bague, vis]) {
      await jusqua(p, 'fabrication');
    }
    await changements.modifierPiece(bague, delai: DateTime.utc(2027, 1, 5), changerDelai: true, motif: 'Tranche 2', acteur: resp);
    await changements.modifierPiece(vis, delai: DateTime.utc(2027, 1, 6), changerDelai: true, motif: 'Tranche 3', acteur: resp);
    await atelier.affecter(pieceId: axe, machineId: tour, ouvrierId: karim, acteur: resp);

    final nouveau = DateTime.utc(2027, 2, 1);
    await changements.modifierDelaiCommande(cmd, nouveau, motif: 'Le client a changé d’avis', aussi: {vis}, acteur: resp);
    Future<DateTime> delai(String id) async => (await suivi.piece(id))!.delai;
    expect((await delai(axe)).isAtSameMomentAs(nouveau), isTrue);
    expect((await delai(vis)).isAtSameMomentAs(nouveau), isTrue);
    expect((await delai(bague)).isAtSameMomentAs(DateTime.utc(2027, 1, 5)), isTrue, reason: 'garde son propre délai');

    // Trace dans la fiche de la pièce : ancien → nouveau, et l'ouvrier est prévenu.
    final h = (await suivi.surveillerHistorique(axe).first).firstWhere((e) => e.historique.action == 'commande_modifiee');
    expect(h.historique.details, allOf(contains('2026-12-20'), contains('2027-02-01')));
    expect(h.historique.motif, 'Le client a changé d’avis');
    final notes = await (c.db.select(c.db.notificationsAtelier)..where((n) => n.destinataireId.equals(karim))).get();
    expect(notes.single.texte, allOf(contains('20/12/2026'), contains('01/02/2027')));
  });

  test('paiement à côté du BL : non payé, partiel, chèque en attente, payé, en perte', () async {
    final (_, ps) = await commande(atlas, ['Axe', 'Bague']);
    for (final p in ps) {
      await (c.db.update(c.db.pieces)..where((x) => x.id.equals(p.id))).write(
        const PiecesCompanion(
          etapeActuelle: Value('livraison'),
          quantiteAcceptee: Value(10),
          quantiteFaite: Value(10),
          prixFinal: Value(100),
        ),
      );
    }
    await livraisons.creerBl(clientId: atlas, quantites: {ps[0].id: 10}, surServeur: true, acteur: resp);
    c.horloge.avancer(const Duration(hours: 1));
    await livraisons.creerBl(clientId: atlas, quantites: {ps[1].id: 10}, surServeur: true, acteur: resp);
    Future<BonLivraison> bon(int i) async => (await livraisons.surveillerBons().first).reversed.elementAt(i);
    expect((await bon(0)).etatPaiement, EtatPaiementBl.nonPaye);
    final id = (await bon(0)).livraison.id;
    await enc.enregistrer(livraisonId: id, montant: 400, mode: 'especes', acteur: resp);
    expect((await bon(0)).etatPaiement, EtatPaiementBl.partiel);
    expect((await bon(0)).reste, 600);
    await enc.enregistrer(livraisonId: id, montant: 600, mode: 'cheque', acteur: resp);
    expect((await bon(0)).etatPaiement, EtatPaiementBl.paye);
    expect((await bon(0)).chequeEnAttente, isTrue);
    await enc.passerEnPerte((await bon(1)).livraison.id, motif: 'Client introuvable', acteur: resp);
    expect((await bon(1)).etatPaiement, EtatPaiementBl.perte);

    // Recherche dans tous les BL : pièce livrée, client, numéro ; À encaisser suit la même.
    expect(await livraisons.surveillerBons(filtre: 'bague atlas').first, hasLength(1));
    expect(await livraisons.surveillerBons(filtre: 'eniem').first, isEmpty);
    expect(await livraisons.surveillerBons(clientId: eniem).first, isEmpty);
    expect(await enc.surveillerAEncaisser(filtre: 'axe').first, isEmpty, reason: 'soldé');
    // « Aller à la pièce » à l'étape Paiement / Archive : son BL.
    expect(await livraisons.dernierBonDeLaPiece(ps[0].id), id);
  });

  test('prix pour toute la quantité : 1 000 DA les 3 pièces font 1 000 DA sur le BL', () async {
    final (_, ps) = await commande(atlas, ['Axe']);
    final p = ps.single.id;
    await (c.db.update(c.db.pieces)..where((x) => x.id.equals(p))).write(
      const PiecesCompanion(etapeActuelle: Value('livraison'), quantite: Value(3), quantiteAcceptee: Value(3), prixFinal: Value(1000 / 3)),
    );
    await livraisons.creerBl(clientId: atlas, quantites: {p: 3}, surServeur: true, acteur: resp);
    expect((await livraisons.surveillerBons().first).single.montant, 1000);
    expect((await enc.surveillerAEncaisser().first).single.montant, 1000);
  });
}
