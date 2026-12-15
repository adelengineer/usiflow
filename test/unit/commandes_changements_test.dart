import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/changements_commande_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/devis_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';

import '../helpers.dart';

/// Commandes qui changent (C1–C4, C8) et devis réels (D1–D5, R3).
void main() {
  late Contexte c;
  late FluxRepository flux;
  late CommandesRepository commandes;
  late AtelierRepository atelier;
  late ChangementsCommandeRepository changements;
  late DevisRepository devis;
  late String clientId;
  late String karim;
  late String tour;
  late Acteur resp;
  late Acteur ouvrier;

  setUp(() async {
    c = Contexte(await baseDeTest(), maintenant: DateTime(2026, 12, 14, 9).toUtc());
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
    changements = ChangementsCommandeRepository(c.db, c.historique, flux, atelier, horloge: c.horloge);
    devis = DevisRepository(c.db, c.historique, horloge: c.horloge);
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    karim = await c.creerOuvrier('Karim');
    ouvrier = Acteur(utilisateurId: karim, appareilId: 'tel');
    clientId = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'ENIEM'), acteur: resp);
    tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
      acteur: resp,
    );
  });
  tearDown(() => c.db.close());

  /// Commande (matière client) avec une ligne, en Fabrication.
  Future<(String, String)> enFabrication({int quantite = 50}) async {
    final id = await commandes.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        matiereClient: true,
        lignes: [SaisieLigne(designation: 'Bague', quantite: quantite)],
      ),
      acteur: resp,
      surServeur: true,
    );
    final p = (await commandes.pieces(id)).single.id;
    await flux.definirPreparation(p, operations: [(description: 'Tournage', typeMachine: 'Tour CN')], acteur: resp);
    while ((await flux.piece(p)).etapeActuelle != 'fabrication') {
      await flux.avancer(p, acteur: resp);
    }
    return (id, p);
  }

  test('C1 : 50 → 80 en cours de fabrication, les 30 en plus arrivent dans À affecter ; puis 80 → 40', () async {
    final (_, p) = await enFabrication();
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, quantite: 50, acteur: resp);
    await expectLater(changements.modifierPiece(p, quantite: 80, motif: ' ', acteur: resp), throwsA(isA<FluxException>()));
    await changements.modifierPiece(p, quantite: 80, motif: 'Le client veut 80', acteur: resp);
    expect((await flux.piece(p)).quantite, 80);
    expect((await atelier.surveillerAAffecter().first).single.reste, 30);
    // Karim est prévenu.
    final notif = await (c.db.select(c.db.notificationsAtelier)..where((n) => n.destinataireId.equals(karim))).get();
    expect(notif.single.texte, contains('50 → 80'));

    // Réduire : la file est réduite, jamais sous ce qui est en cours.
    await changements.modifierPiece(p, quantite: 40, motif: 'Finalement 40', acteur: resp);
    final aff = await (c.db.select(c.db.affectations)..where((x) => x.id.equals(a))).getSingle();
    expect(aff.quantite, 40);
    await atelier.debut(a, acteur: ouvrier);
    await expectLater(changements.modifierPiece(p, quantite: 10, motif: 'x', acteur: resp), throwsA(isA<FluxException>()));
    await atelier.fin(a, quantite: 40, acteur: ouvrier);
    expect((await flux.piece(p)).etapeActuelle, 'controle');
  });

  test('C4 : délai propre à une ligne, utilisé partout à la place de celui de la commande', () async {
    final (_, p) = await enFabrication();
    await changements.modifierPiece(p, delai: DateTime.utc(2026, 12, 10), changerDelai: true, motif: 'Urgent client', acteur: resp);
    final s = SuiviRepository(c.db, horloge: c.horloge);
    final liste = await s.surveiller(etape: 'fabrication').first;
    expect(liste.single.delai, DateTime.utc(2026, 12, 10));
    final alertes = await s.surveillerAlertesDelai(joursAvant: 2).first;
    expect(alertes.single.piece.id, p);
  });

  test('C2 : annuler après 20 pièces faites — le client prend les 20, le reste est annulé', () async {
    final (cmd, p) = await enFabrication();
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, quantite: 20, acteur: resp);
    await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, quantite: 30, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    await expectLater(
      changements.annulerCommande(cmd, motif: 'Projet arrêté', acteur: resp),
      throwsA(isA<FluxException>()),
      reason: 'une machine travaille',
    );
    await atelier.fin(a, quantite: 20, acteur: ouvrier);
    await changements.annulerCommande(cmd, motif: 'Projet arrêté', sorts: {p: SortAnnulation.livrer}, acteur: resp);
    final piece = await flux.piece(p);
    expect(piece.quantite, 20);
    expect(piece.etapeActuelle, 'controle');
    final commande = await (c.db.select(c.db.commandes)..where((x) => x.id.equals(cmd))).getSingle();
    expect(commande.statut, 'annulee');
  });

  test('C2 : pièces finies au magasin', () async {
    final (cmd, p) = await enFabrication(quantite: 10);
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, quantite: 4, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    await atelier.fin(a, quantite: 4, acteur: ouvrier);
    await changements.annulerCommande(cmd, motif: 'Client en faillite', sorts: {p: SortAnnulation.stock}, acteur: resp);
    expect((await flux.piece(p)).statut, 'annulee');
    final article = await (c.db.select(c.db.articlesStock)..where((x) => x.unite.equals('piece'))).getSingle();
    expect(article.dimension, 'Bague');
    final mvt = await (c.db.select(c.db.mouvementsStock)..where((m) => m.articleId.equals(article.id))).getSingle();
    expect(mvt.quantite, 4);
  });

  test('C3 + C8 : BC client plus tard, tranche ajoutée avec son délai', () async {
    final (cmd, p) = await enFabrication(quantite: 100);
    await changements.definirBcClient(cmd, numero: 'BC 2026/117', acteur: resp);
    expect((await (c.db.select(c.db.commandes)..where((x) => x.id.equals(cmd))).getSingle()).bcClient, 'BC 2026/117');
    final t2 = await changements.ajouterLigne(
      cmd,
      designation: 'Bague',
      quantite: 100,
      delai: DateTime.utc(2027, 1, 20),
      modelePieceId: p,
      acteur: resp,
    );
    final piece2 = await flux.piece(t2);
    expect(piece2.ligne, 2);
    expect(piece2.numero, endsWith('-02'));
    expect(piece2.delai, DateTime.utc(2027, 1, 20));
    expect(piece2.etapeActuelle, 'commande');
  });

  test('D1–D5 + R3 : nouvelle version, relance, refus motivé, conversion partielle avec prix convenu', () async {
    final d1 = await devis.creer(
      clientId: clientId,
      lignes: const [
        SaisieLigneDevis(designation: 'Axe Ø40', quantite: 20, prixUnitaire: 1200),
        SaisieLigneDevis(designation: 'Bride', quantite: 5, prixUnitaire: 3000),
      ],
      validiteJours: 15,
      surServeur: true,
      acteur: resp,
    );
    await devis.changerStatut(d1, 'envoye', acteur: resp);
    var d = await devis.detail(d1);
    expect(d.aRelancer(c.horloge.maintenant(), 7), isFalse);
    expect(d.aRelancer(c.horloge.maintenant().add(const Duration(days: 8)), 7), isTrue);
    expect(d.expire(c.horloge.maintenant().add(const Duration(days: 17))), isTrue);

    // D1 : le client veut 30 axes à 1100.
    final d2 = await devis.nouvelleVersion(d1, acteur: resp);
    expect((await devis.detail(d1)).devis.statut, 'remplace');
    d = await devis.detail(d2);
    expect(d.devis.numero, '${(await devis.detail(d1)).devis.numero}-v2');
    await devis.modifierLigne(d.lignes.first.id, quantite: 30, prixUnitaire: 1100, acteur: resp);

    // D5 : motif obligatoire.
    await expectLater(devis.refuser(d1, motif: 'autre', acteur: resp), throwsA(isA<DevisException>()));

    // D3 + D4 : le client ne prend que les axes, 25 seulement.
    d = await devis.detail(d2);
    final cmd = await devis.convertirEnCommande(
      d2,
      delai: DateTime.utc(2026, 12, 30),
      quantites: {d.lignes.first.id: 25},
      bcClient: 'BC-88',
      surServeur: true,
      acteur: resp,
    );
    final pieces = await commandes.pieces(cmd);
    expect(pieces.single.quantite, 25);
    expect(pieces.single.prixConvenu, 1100);
    expect((await (c.db.select(c.db.commandes)..where((x) => x.id.equals(cmd))).getSingle()).bcClient, 'BC-88');

    final d3 = await devis.creer(
      clientId: clientId,
      lignes: const [SaisieLigneDevis(designation: 'Pignon', quantite: 2, prixUnitaire: 5000)],
      surServeur: true,
      acteur: resp,
    );
    await devis.refuser(d3, motif: 'prix', texte: 'Concurrent à 4000', acteur: resp);
    expect(await devis.refusParMotif(), {'prix': 1});
  });
}
