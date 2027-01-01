import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/device/config_appareil.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, lancer, stabiliser;

/// Atelier avec beaucoup de pièces : 40 pièces à affecter, puis d'autres amenées où il faut.
class _Atelier {
  late final Contexte c;
  late final flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
  late final atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
  late final cmds = CommandesRepository(c.db, c.historique, horloge: c.horloge);
  late final livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
  late Acteur resp;
  late String karim, tour, atlas, eniem;
  late List<String> pieces;

  Future<void> preparer({int n = 40}) async {
    c = await Contexte.creer();
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc-1');
    karim = await c.creerOuvrier('Hamza B.', pin: '2468');
    final clients = ClientsRepository(c.db, c.historique, horloge: c.horloge);
    atlas = await clients.creer(const SaisieClient(societe: 'SARL Atlas'), acteur: resp);
    eniem = await clients.creer(const SaisieClient(societe: 'ENIEM'), acteur: resp);
    tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieMachine(nom: 'Centre 1', type: 'Fraiseuse', ouvrierIds: {karim}),
      acteur: resp,
    );
    pieces = [];
    for (var i = 0; i < n; i++) {
      final id = await cmds.creer(
        SaisieCommande(
          clientId: i.isEven ? atlas : eniem,
          delai: DateTime.utc(2027, 1, 20),
          matiereClient: true,
          lignes: [SaisieLigne(designation: 'Piece numero ${i + 1}', quantite: 5)],
        ),
        acteur: resp,
        surServeur: true,
      );
      final p = (await cmds.pieces(id)).single.id;
      pieces.add(p);
      while ((await flux.piece(p)).etapeActuelle != 'fabrication') {
        await flux.avancer(p, acteur: resp);
      }
    }
  }

  Future<void> aLivrer(String p, {int acceptee = 5}) => (c.db.update(c.db.pieces)..where((x) => x.id.equals(p))).write(
    PiecesCompanion(
      etapeActuelle: const Value('livraison'),
      quantiteFaite: const Value(5),
      quantiteAcceptee: Value(acceptee),
      prixFinal: const Value(1000),
    ),
  );

  Future<String> numero(String p) async => (await flux.piece(p)).numero!;
  Future<String> etape(String p) async => (await flux.piece(p)).etapeActuelle;
}

Future<_Atelier> _ouvrir(WidgetTester tester, {int n = 40, Future<void> Function(_Atelier a)? avant}) async {
  final a = _Atelier();
  await tester.runAsync(() async {
    await a.preparer(n: n);
    await avant?.call(a);
  });
  await lancer(
    tester,
    a.c.db,
    config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
    adminExiste: true,
  );
  await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
  await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
  await tester.tap(find.byKey(const Key('login-valider')));
  await stabiliser(tester);
  return a;
}

Future<void> _aller(WidgetTester tester, String chemin) async {
  await tester.tap(find.byKey(Key('nav-$chemin')));
  await stabiliser(tester);
}

void main() {
  testWidgets('Affectation : recherche et client, puis tout revoir', (tester) async {
    final a = await _ouvrir(tester);
    await _aller(tester, 'affectation');
    expect(find.textContaining('À affecter ('), findsOneWidget);
    await tester.enterText(find.byKey(const Key('affectation-recherche')), 'eniem numero 38');
    await stabiliser(tester);
    expect(find.byKey(Key('a-affecter-${a.pieces[37]}')), findsOneWidget);
    expect(find.byKey(Key('a-affecter-${a.pieces[0]}')), findsNothing);
    await tester.enterText(find.byKey(const Key('affectation-recherche')), 'introuvable');
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('aucun-resultat-effacer')));
    await stabiliser(tester);
    expect(find.byKey(Key('a-affecter-${a.pieces[0]}')), findsOneWidget);
    // Le champ est vidé aussi, et le filtre reste quand on change d'écran.
    await tester.tap(find.byKey(const Key('filtre-client')).first);
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('choix-${a.eniem}')));
    await stabiliser(tester);
    expect(find.byKey(Key('a-affecter-${a.pieces[0]}')), findsNothing);
    await _aller(tester, 'suivi');
    await _aller(tester, 'affectation');
    expect(find.byKey(Key('a-affecter-${a.pieces[0]}')), findsNothing);
    expect(find.byKey(Key('a-affecter-${a.pieces[1]}')), findsOneWidget);
    await fermer(tester, a.c.db);
  });

  testWidgets('Recherche globale : Entrée amène à la pièce dans À affecter, en surbrillance', (tester) async {
    final a = await _ouvrir(tester);
    final cible = a.pieces[34];
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.enterText(find.byKey(const Key('recherche')), 'numero 35');
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('resultat-$cible')));
    await stabiliser(tester);
    expect(find.byKey(Key('cible-$cible')), findsOneWidget, reason: 'entourée');
    final y = tester.getCenter(find.byKey(Key('a-affecter-$cible'))).dy;
    expect(y, inInclusiveRange(100, 950), reason: 'visible à l’écran');
    await tester.pump(const Duration(seconds: 6));
    await stabiliser(tester);
    expect(find.byKey(Key('cible-$cible')), findsNothing, reason: 'la surbrillance s’éteint');
    await fermer(tester, a.c.db);
  });

  testWidgets('PC : arrêter un travail en cours et le passer au Contrôle', (tester) async {
    late String aff;
    final a = await _ouvrir(
      tester,
      n: 2,
      avant: (a) async {
        aff = await a.atelier.affecter(pieceId: a.pieces[0], machineId: a.tour, ouvrierId: a.karim, acteur: a.resp);
        await a.atelier.debut(
          aff,
          acteur: Acteur(utilisateurId: a.karim, appareilId: 'tel'),
        );
        a.c.horloge.avancer(const Duration(hours: 1));
      },
    );
    await _aller(tester, 'affectation');
    await tester.tap(find.byKey(Key('pc-terminer-$aff')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('pc-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(() => a.etape(a.pieces[0])), 'controle');
    expect(find.byKey(Key('pc-terminer-$aff')), findsNothing);
    // Ouvrier sans téléphone : Démarrer depuis le PC.
    await tester.pump(const Duration(seconds: 6));
    await fermer(tester, a.c.db);
  });

  testWidgets('Recherche gardée en revenant sur l’écran, puis « Effacer les filtres » : le champ se vide aussi', (tester) async {
    final a = await _ouvrir(tester, n: 1, avant: (a) => a.aLivrer(a.pieces[0]));
    await _aller(tester, 'livraison');
    await tester.enterText(find.byKey(const Key('livraison-recherche')), 'introuvable');
    await stabiliser(tester);
    await _aller(tester, 'controle');
    await _aller(tester, 'livraison');
    String champ() => tester.widget<TextField>(find.byKey(const Key('livraison-recherche'))).controller!.text;
    expect(champ(), 'introuvable');
    await tester.tap(find.text('Effacer les filtres').last);
    await stabiliser(tester);
    expect(find.byKey(Key('bl-qte-${a.pieces[0]}')), findsOneWidget);
    expect(champ(), isEmpty, reason: 'la liste est entière : le champ ne doit plus montrer l’ancienne recherche');
    await tester.pump(const Duration(seconds: 6));
    await fermer(tester, a.c.db);
  });

  testWidgets('Livraison : toutes les pièces du client restent visibles, quantités à jour après un BL partiel, état de paiement', (
    tester,
  ) async {
    final a = await _ouvrir(
      tester,
      n: 4,
      avant: (a) async {
        await a.aLivrer(a.pieces[0]);
        await a.aLivrer(a.pieces[2]); // même client (Atlas)
        await a.aLivrer(a.pieces[1]); // ENIEM
      },
    );
    await _aller(tester, 'livraison');
    await tester.enterText(find.byKey(const Key('livraison-recherche')), 'numero 3');
    await stabiliser(tester);
    expect(find.byKey(Key('bl-qte-${a.pieces[2]}')), findsOneWidget);
    expect(find.byKey(Key('bl-qte-${a.pieces[0]}')), findsOneWidget, reason: 'même BL : jamais livrée sans être vue');
    expect(find.byKey(Key('bl-qte-${a.pieces[1]}')), findsNothing);
    await tester.tap(find.byKey(Key('bl-rien-${a.atlas}')));
    await tester.enterText(find.byKey(Key('bl-qte-${a.pieces[2]}')), '2');
    await tester.tap(find.byKey(Key('creer-bl-${a.atlas}')));
    await stabiliser(tester);
    String qte(int i) => tester.widget<TextField>(find.byKey(Key('bl-qte-${a.pieces[i]}'))).controller!.text;
    expect(qte(2), '3', reason: 'le reste, pas l’ancienne quantité');
    await tester.tap(find.text('Bons de livraison'));
    await stabiliser(tester);
    expect(find.text('Non payé'), findsOneWidget);
    await tester.tap(find.text('Non payé'));
    await stabiliser(tester);
    final bl = (await tester.runAsync(() => a.c.db.select(a.c.db.livraisons).getSingle()))!.id;
    expect(find.byKey(Key('encaisser-carte-$bl')), findsOneWidget, reason: 'un clic mène à l’encaissement');
    await tester.pump(const Duration(seconds: 6));
    await fermer(tester, a.c.db);
  });

  testWidgets('Double clic sur « Créer le BL » avec une quantité partielle : un seul BL ; un 2e BL voulu reste possible', (tester) async {
    final a = await _ouvrir(tester, n: 1, avant: (a) => a.aLivrer(a.pieces[0]));
    await _aller(tester, 'livraison');
    final bouton = find.byKey(Key('creer-bl-${a.atlas}'));
    Future<int> nbBl() async => (await tester.runAsync(() => a.c.db.select(a.c.db.livraisons).get()))!.length;
    Future<void> unePiece() => tester.enterText(find.byKey(Key('bl-qte-${a.pieces[0]}')), '1');
    await unePiece();
    final ou = tester.getCenter(bouton);
    await tester.tapAt(ou);
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tapAt(ou);
    await stabiliser(tester);
    expect(await nbBl(), 1);
    // Plus tard, un vrai deuxième clic fait bien un deuxième BL.
    await tester.pump(const Duration(seconds: 1));
    await unePiece();
    await tester.tap(bouton);
    await stabiliser(tester);
    expect(await nbBl(), 2);
    await tester.pump(const Duration(seconds: 6));
    await fermer(tester, a.c.db);
  });

  testWidgets('Recherche du haut sans résultat : le dit', (tester) async {
    final a = await _ouvrir(tester, n: 1, avant: (a) async {});
    final champ = find.byKey(const Key('recherche'));
    await tester.enterText(champ, 'zzzz');
    await stabiliser(tester);
    expect(find.text('Aucun résultat.'), findsOneWidget);
    await tester.enterText(champ, '');
    await stabiliser(tester);
    expect(find.text('Aucun résultat.'), findsNothing);
    await fermer(tester, a.c.db);
  });

  testWidgets('Prix : pour toute la quantité ou par pièce', (tester) async {
    final a = await _ouvrir(
      tester,
      n: 1,
      avant: (a) => (a.c.db.update(a.c.db.pieces)..where((x) => x.id.equals(a.pieces[0]))).write(
        const PiecesCompanion(etapeActuelle: Value('tarification'), quantiteFaite: Value(5), quantiteAcceptee: Value(5)),
      ),
    );
    await _aller(tester, 'tarification');
    await tester.tap(find.byKey(Key('prix-${a.pieces[0]}')));
    await stabiliser(tester);
    await tester.tap(find.text('Prix pour les 5 pièces'));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('prix-saisie')), '1234');
    await stabiliser(tester);
    expect(tester.widget<Text>(find.byKey(const Key('prix-equivalent'))).data, contains('246,80'));
    await tester.tap(find.text('Prix par pièce'));
    await stabiliser(tester);
    expect(tester.widget<TextField>(find.byKey(const Key('prix-saisie'))).controller!.text, '246.80');
    await tester.tap(find.byKey(const Key('prix-valider')));
    await stabiliser(tester);
    expect((await tester.runAsync(() => a.flux.piece(a.pieces[0])))!.prixFinal, closeTo(246.8, 0.001));
    await tester.pump(const Duration(seconds: 6));
    await fermer(tester, a.c.db);
  });

  testWidgets('Prix avec du rebut : pour les pièces livrables ; Entrée confirme ; la recherche se vide après', (tester) async {
    final a = await _ouvrir(
      tester,
      n: 2,
      avant: (a) async {
        for (final p in a.pieces) {
          await (a.c.db.update(
            a.c.db.pieces,
          )..where((x) => x.id.equals(p))).write(const PiecesCompanion(etapeActuelle: Value('tarification')));
        }
        await a.c.db
            .into(a.c.db.controles)
            .insert(
              ControlesCompanion.insert(
                pieceId: a.pieces[0],
                quantiteRejetee: const Value(2),
                resultat: 'rebut',
                controleurId: (await a.c.db.select(a.c.db.utilisateurs).get()).first.id,
                mode: 'total',
                quantiteControlee: 5,
                date: DateTime.utc(2026, 12, 11),
              ),
            );
      },
    );
    await _aller(tester, 'tarification');
    await tester.enterText(find.byKey(const Key('etape-recherche')), 'numero 1');
    await tester.pump(const Duration(milliseconds: 400));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('prix-${a.pieces[0]}')));
    await stabiliser(tester);
    expect(find.byKey(const Key('prix-rebut')), findsOneWidget);
    await tester.tap(find.text('Prix pour les 3 pièces'));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('prix-saisie')), '3000');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await stabiliser(tester);
    expect(find.byKey(const Key('prix-saisie')), findsNothing, reason: 'Entrée = Confirmer');
    expect((await tester.runAsync(() => a.flux.piece(a.pieces[0])))!.prixFinal, 1000, reason: '3 livrables sur 5');
    await stabiliser(tester);
    expect(find.byKey(Key('prix-${a.pieces[1]}')), findsOneWidget, reason: 'la liste entière revient');
    await tester.pump(const Duration(seconds: 6));
    await fermer(tester, a.c.db);
  });

  testWidgets('Délai : bouton dans la fiche, depuis le Suivi', (tester) async {
    final a = await _ouvrir(tester, n: 2);
    await _aller(tester, 'suivi');
    await tester.enterText(find.byKey(const Key('suivi-recherche')), 'numero 2');
    await tester.pump(const Duration(milliseconds: 400));
    await stabiliser(tester);
    final numero = await tester.runAsync(() => a.numero(a.pieces[1]));
    await tester.tap(find.text(numero!).first);
    await stabiliser(tester);
    await tester.tap(find.text('Changer le délai').first);
    await stabiliser(tester);
    expect(find.byKey(const Key('delai-valider')), findsOneWidget);
    await tester.tap(find.byKey(const Key('delai-date')));
    await stabiliser(tester);
    await tester.tap(find.text('28').first);
    await tester.tap(find.text('OK'));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('delai-raison-0')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('delai-valider')));
    await stabiliser(tester);
    final cmd = await tester.runAsync(() => a.c.db.select(a.c.db.commandes).get());
    expect([for (final x in cmd!) x.delai.toLocal().day], containsAll([20, 28]));
    await tester.pump(const Duration(seconds: 6));
    await fermer(tester, a.c.db);
  });

  testWidgets('Paramètres : recherche d’un utilisateur ou d’une machine', (tester) async {
    final a = await _ouvrir(tester, n: 1);
    await _aller(tester, 'parametres');
    expect(find.byKey(Key('utilisateur-${a.karim}')), findsOneWidget);
    // Retrouvé aussi par sa machine.
    await tester.enterText(find.byKey(const Key('recherche-utilisateur')), 'centre 1');
    await stabiliser(tester);
    expect(find.byKey(Key('utilisateur-${a.karim}')), findsOneWidget);
    expect(find.byKey(Key('utilisateur-${a.resp.utilisateurId}')), findsNothing);
    await tester.enterText(find.byKey(const Key('recherche-utilisateur')), 'introuvable');
    await stabiliser(tester);
    expect(find.byKey(const Key('aucun-resultat-effacer')), findsOneWidget);
    await fermer(tester, a.c.db);
  });
}
