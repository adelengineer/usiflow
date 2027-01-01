import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';

import '../helpers.dart';

/// Trouvés par l'essai « tous les comptes en même temps » (v0.3.52) : deux personnes sur la
/// même pièce, ou une carte glissée dans le Suivi, ne font jamais sauter une étape ; et
/// aucune pièce finie ne reste bloquée.
void main() {
  late Contexte c;
  late FluxRepository flux;
  late AtelierRepository atelier;
  late LivraisonsRepository livraisons;
  late String p, client, karim, tour;
  late Acteur resp, ouvrier;

  setUp(() async {
    c = Contexte(await baseDeTest(), maintenant: DateTime(2026, 12, 14, 9).toUtc());
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
    livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    karim = await c.creerOuvrier('Karim');
    ouvrier = Acteur(utilisateurId: karim, appareilId: 'tel');
    client = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: resp);
    tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
      acteur: resp,
    );
    final cmds = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    final cmd = await cmds.creer(
      SaisieCommande(
        clientId: client,
        delai: DateTime.utc(2026, 12, 20),
        matiereClient: true,
        lignes: const [SaisieLigne(designation: 'Axe', quantite: 10)],
      ),
      acteur: resp,
      surServeur: true,
    );
    p = (await cmds.pieces(cmd)).single.id;
    await flux.definirPreparation(p, operations: const [(description: 'Tournage', typeMachine: 'Tour CN')], acteur: resp);
    await flux.avancer(p, acteur: resp);
    await flux.avancer(p, acteur: resp);
  });
  tearDown(() => c.db.close());

  Future<String> etape() async => (await flux.piece(p)).etapeActuelle;
  Matcher erreur(ErreurFlux e) => throwsA(isA<FluxException>().having((x) => x.erreur, 'erreur', e));
  Future<String> faire(int n) async {
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    c.horloge.avancer(const Duration(hours: 1));
    await atelier.fin(a, quantite: n, acteur: ouvrier);
    return a;
  }

  Future<void> faireRetouche(int n) async {
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, quantite: n, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    c.horloge.avancer(const Duration(hours: 1));
    await atelier.fin(a, quantite: n, acteur: ouvrier);
  }

  Future<void> controler(int n, {int rejet = 0, bool rebut = false}) => flux.enregistrerControle(
    p,
    quantiteControlee: n,
    quantiteRejetee: rejet,
    motifTexte: rejet > 0 ? 'cote' : null,
    rebut: rebut,
    acteur: resp,
  );

  test('carte glissée dans le Suivi : ni contrôle, ni BL, ni paiement sautés', () async {
    await faire(10);
    expect(await etape(), 'controle');
    await expectLater(flux.avancer(p, acteur: resp), erreur(ErreurFlux.controleNonTermine));
    await controler(10);
    await flux.fixerPrix(p, prixUnitaire: 1000, acteur: resp);
    expect(await etape(), 'livraison');
    // Le deuxième compte valide le même prix une seconde trop tard : refusé, la pièce ne bouge pas.
    await expectLater(flux.fixerPrix(p, prixUnitaire: 900, acteur: resp), erreur(ErreurFlux.dejaAvancee));
    expect((await flux.piece(p)).prixFinal, 1000);
    await expectLater(flux.avancer(p, acteur: resp), erreur(ErreurFlux.livraisonNonTerminee));
    await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: resp);
    expect(await etape(), 'paiement');
    await expectLater(flux.avancer(p, acteur: resp), erreur(ErreurFlux.paiementNonTermine));
  });

  test('retour au Contrôle : à refaire ; refusé si tout est déjà chez le client', () async {
    await faire(10);
    await controler(10);
    await flux.reculer(p, motifTexte: 'erreur', acteur: resp);
    expect((await etape(), (await flux.piece(p)).quantiteAcceptee), ('controle', 0));
    await controler(10);
    await flux.fixerPrix(p, prixUnitaire: 1000, acteur: resp);
    await livraisons.creerBl(clientId: client, quantites: {p: 10}, surServeur: true, acteur: resp);
    await flux.reculer(p, motifTexte: 'erreur', acteur: resp);
    await flux.reculer(p, motifTexte: 'erreur', acteur: resp);
    expect(await etape(), 'tarification');
    await expectLater(flux.reculer(p, motifTexte: 'erreur', acteur: resp), erreur(ErreurFlux.pieceTropAvancee));
  });

  test('tout au rebut au contrôle : archivée, sans prix ni BL à faire', () async {
    await faire(10);
    await controler(10, rejet: 10, rebut: true);
    expect(await etape(), 'archive');
  });

  test('fabrication déjà finie, pièce reculée puis renvoyée : elle repasse au Contrôle seule', () async {
    final a = await atelier.affecter(pieceId: p, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(a, acteur: ouvrier);
    c.horloge.avancer(const Duration(hours: 1));
    await flux.reculer(p, motifTexte: 'erreur', forcer: true, acteur: resp);
    // Le téléphone hors ligne avait fini : sa FIN arrive pendant que la pièce est ailleurs.
    await c.db
        .into(c.db.pointages)
        .insert(
          PointagesCompanion.insert(
            affectationId: a,
            ouvrierId: karim,
            type: 'fin',
            horodatage: c.horloge.maintenant(),
            quantiteFaite: const Value(10),
          ),
        );
    await (c.db.update(c.db.operations)..where((o) => o.pieceId.equals(p))).write(const OperationsCompanion(statut: Value('en_cours')));
    await flux.avancer(p, acteur: resp);
    expect(await etape(), 'controle');
  });

  test('plus de pièces déclarées que commandées : validé une fois par le bureau, jamais redemandé', () async {
    final a = await faire(10);
    await c.db
        .into(c.db.pointages)
        .insert(
          PointagesCompanion.insert(
            affectationId: a,
            ouvrierId: karim,
            type: 'fin',
            horodatage: c.horloge.maintenant(),
            quantiteFaite: const Value(2),
          ),
        );
    final op = (await flux.operations(p)).single.id;
    expect(await atelier.faitePieceBornee(p, op, resp), 10);
    final f = (await atelier.surveillerAVerifier().first).single;
    await atelier.validerPointage(f.pointage.id, acteur: resp);
    expect(await atelier.faitePieceBornee(p, op, resp), 10);
    expect(await atelier.surveillerAVerifier().first, isEmpty);
  });

  test('pièces en trop déclarées, rebut à refaire : les pièces en trop remplacent le rebut', () async {
    final a = await faire(10);
    await c.db
        .into(c.db.pointages)
        .insert(
          PointagesCompanion.insert(
            affectationId: a,
            ouvrierId: karim,
            type: 'fin',
            horodatage: c.horloge.maintenant(),
            quantiteFaite: const Value(4),
          ),
        );
    await flux.enregistrerControle(
      p,
      quantiteControlee: 1,
      quantiteRejetee: 1,
      motifTexte: 'cote',
      rebut: true,
      refaire: true,
      acteur: resp,
    );
    expect(await etape(), 'controle', reason: 'rien à affecter : sinon bloquée en Fabrication');
  });

  test('retouche faite puis ancienne FIN annulée et baissée : la pièce repasse au Contrôle', () async {
    final a = await faire(10);
    await controler(10, rejet: 2);
    expect(await etape(), 'fabrication');
    // Téléphone hors ligne : il ne sait pas que la pièce a été contrôlée, et annule sa FIN.
    await (c.db.update(c.db.pointages)..where((x) => x.type.equals('fin'))).write(const PointagesCompanion(supprime: Value(true)));
    await (c.db.update(c.db.affectations)..where((x) => x.id.equals(a))).write(const AffectationsCompanion(statut: Value('en_cours')));
    await faireRetouche(2);
    expect(await etape(), 'fabrication', reason: 'le travail rouvert n’est pas fini');
    await atelier.fin(a, quantite: 7, acteur: ouvrier);
    expect(await etape(), 'controle');
  });
}
