import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/features/production/commun_production.dart' show MachineEtOuvriers;
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/device/config_appareil.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, lancer, stabiliser;

/// Atelier prêt : responsable, ouvrier Karim habilité sur « Tour CN 1 », client, une commande de 5 pièces.
class _Atelier {
  _Atelier(this.c);
  final Contexte c;
  late final flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
  late final atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
  late final encaissements = EncaissementsRepository(c.db, c.historique, flux, horloge: c.horloge);
  late String admin;
  late String karim;
  late String tour;
  late String piece;
  late String commande;

  Future<void> preparer() async {
    admin = await c.creerAdmin();
    karim = await c.creerOuvrier('Karim B.', pin: '2468');
    final resp = Acteur(utilisateurId: admin, appareilId: 'pc-1');
    final client = await ClientsRepository(
      c.db,
      c.historique,
      horloge: c.horloge,
    ).creer(const SaisieClient(societe: 'Sonelgaz'), acteur: resp);
    tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
      acteur: resp,
    );
    final cmds = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    commande = await cmds.creer(
      SaisieCommande(
        clientId: client,
        delai: DateTime.utc(2027, 1, 20),
        lignes: const [SaisieLigne(designation: 'Axe Ø40', quantite: 5)],
      ),
      acteur: resp,
      surServeur: true,
    );
    piece = (await cmds.pieces(commande)).single.id;
  }

  Future<String> etape() async => (await flux.piece(piece)).etapeActuelle;
}

Future<void> _connecterAdmin(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
  await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
  await tester.tap(find.byKey(const Key('login-valider')));
  await stabiliser(tester);
}

Future<void> _aller(WidgetTester tester, String chemin) async {
  await tester.tap(find.byKey(Key('nav-$chemin')));
  await stabiliser(tester);
}

/// Action « d'un autre appareil » pendant que l'application tourne : exécutée dans la
/// même zone que l'app (la base en mémoire est partagée), en laissant passer les images.
Future<void> _dansLApp(WidgetTester tester, Future<void> Function() action) async {
  var fini = false;
  Object? erreur;
  action().then(
    (_) => fini = true,
    onError: (Object e) {
      erreur = e;
      fini = true;
    },
  );
  for (var i = 0; i < 100 && !fini; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  if (erreur != null) throw erreur!;
  expect(fini, isTrue, reason: 'action terminée');
  await stabiliser(tester);
}

Finder _cleCommencantPar(String debut) =>
    find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith(debut));

/// Gros bouton de l'ouvrier : le faire défiler à l'écran puis appuyer.
Future<void> appuyer(WidgetTester tester, String cle) async {
  await tester.ensureVisible(find.byKey(Key(cle)));
  await tester.pump();
  await tester.tap(find.byKey(Key(cle)));
}

void main() {
  testWidgets('PC : tout le flux d’une pièce, de la commande à l’archive', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    await tester.runAsync(a.preparer);
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);

    // Commandes : la commande numérotée par le Serveur, validée.
    await _aller(tester, 'commandes');
    expect(find.text('CMD-2026-00001'), findsOneWidget);
    await tester.tap(find.byKey(Key('valider-commande-${a.commande}')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'ingenieur');

    // Préparation : gamme puis étape suivante.
    await _aller(tester, 'preparation');
    await tester.tap(find.byKey(Key('preparer-${a.piece}')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('gamme-brut')), 'Rond Ø45 × 130');
    await tester.enterText(find.byKey(const Key('gamme-op-0')), 'Tournage');
    await tester.tap(find.byKey(const Key('gamme-enregistrer')));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('avancer-${a.piece}')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'achats');

    // Achats : la quantité achetée est obligatoire.
    await _aller(tester, 'achats');
    expect(find.textContaining('Rond Ø45 × 130'), findsOneWidget);
    await tester.tap(find.byKey(Key('acheter-${a.piece}')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('achat-valider')));
    await stabiliser(tester);
    expect(find.text('Quantité invalide'), findsOneWidget, reason: 'quantité vide refusée');
    await tester.enterText(find.byKey(const Key('achat-quantite')), '8,5');
    await tester.tap(find.byKey(const Key('achat-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'fabrication');

    // Affectation : machine → l'ouvrier habilité unique est choisi automatiquement.
    await _aller(tester, 'affectation');
    expect(find.text('À affecter (1)'), findsOneWidget);
    await tester.tap(find.byKey(Key('affecter-${a.piece}')));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('choix-machine-${a.tour}')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('affecter-valider')));
    await stabiliser(tester);
    expect(find.text('À affecter (0)'), findsOneWidget);
    // Dans la file de Tour CN 1 : Karim à côté de la machine, et sur son travail.
    expect(find.descendant(of: find.byKey(Key('ouvriers-${a.tour}')), matching: find.text('Karim B.', findRichText: true)), findsOneWidget);
    expect(find.descendant(of: find.byKey(Key('file-${a.tour}')), matching: find.text('Karim B.', findRichText: true)), findsNWidgets(2));

    // L'ouvrier pointe (téléphone, testé à part) : Début puis Fin avec 5 pièces.
    await _dansLApp(tester, () async {
      final aff = (await c.db.select(c.db.affectations).get()).single.id;
      final k = Acteur(utilisateurId: a.karim, appareilId: 'tel');
      await a.atelier.debut(aff, acteur: k);
      c.horloge.avancer(const Duration(minutes: 42));
      await a.atelier.fin(aff, quantite: 5, acteur: k);
    });
    expect(await tester.runAsync(a.etape), 'controle');

    // Contrôle : 5 contrôlées, 0 rejet → Tarification.
    await _aller(tester, 'controle');
    await tester.tap(find.byKey(Key('controler-${a.piece}')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('controle-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'tarification');

    // Tarification : le temps réel pointé est affiché, le prix est saisi.
    await _aller(tester, 'tarification');
    expect(find.textContaining(RegExp(r'Temps réel : .*42 min')), findsOneWidget);
    await tester.tap(find.byKey(Key('prix-${a.piece}')));
    await stabiliser(tester);
    expect(find.text('Aucune méthode de calcul : le prix est saisi à la main (Paramètres → Tarification).'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('prix-saisie')), '1200');
    await tester.tap(find.byKey(const Key('prix-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'livraison');

    // Livraison : BL numéroté par le Serveur, puis paiement → archive.
    await _aller(tester, 'livraison');
    await tester.tap(_cleCommencantPar('creer-bl-'));
    await stabiliser(tester);
    expect(find.text('Bon de livraison BL-${DateTime.now().year}-00001 créé'), findsOneWidget);
    expect(await tester.runAsync(a.etape), 'paiement');
    await tester.tap(find.text('À encaisser'));
    await stabiliser(tester);
    final bl = (await tester.runAsync(() => c.db.select(c.db.livraisons).getSingle()))!.id;
    expect(find.textContaining('Reste : 6'), findsOneWidget); // 5 × 1 200 DA

    // Acompte de 2 000 DA par chèque : la pièce reste à encaisser.
    await tester.tap(find.byKey(Key('encaisser-$bl')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('encaisser-montant')), '2000');
    await tester.tap(find.byKey(const Key('mode-cheque')));
    await tester.tap(find.byKey(const Key('encaisser-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'paiement');
    expect(find.textContaining('Chèque'), findsWidgets);
    expect(find.byKey(const Key('panneau-cheques')), findsOneWidget, reason: 'Y4 : chèque à passer à la banque');

    // Facture FAC-2026-00001 (numérotée par le Serveur).
    await _dansLApp(
      tester,
      () => a.encaissements.facturer(
        bl,
        surServeur: true,
        acteur: Acteur(utilisateurId: a.admin, appareilId: 'pc-1'),
      ),
    );
    await stabiliser(tester);
    expect(find.textContaining('FAC-2026-00001'), findsOneWidget);

    // Le reste (4 000 DA proposés par défaut) : soldé → archive.
    await tester.tap(find.byKey(Key('encaisser-$bl')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('encaisser-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'archive');
    expect(find.text('Rien à encaisser.'), findsOneWidget);

    await _aller(tester, 'archive');
    expect(find.text('CMD-2026-00001-01'), findsOneWidget);
    await fermer(tester, c.db);
  });

  testWidgets('PC : rejet au contrôle → Notifications → réaffectation', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    await tester.runAsync(() async {
      await a.preparer();
      final resp = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      await a.flux.avancer(a.piece, acteur: resp); // → ingénieur
      await a.flux.avancer(a.piece, acteur: resp); // → achats
      await a.flux.confirmerAchat(a.piece, quantite: 3, acteur: resp); // → fabrication
      final aff = await a.atelier.affecter(pieceId: a.piece, machineId: a.tour, ouvrierId: a.karim, acteur: resp);
      await a.atelier.debut(aff, acteur: resp);
      await a.atelier.fin(aff, quantite: 5, acteur: resp);
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);

    await _aller(tester, 'controle');
    await tester.tap(find.byKey(Key('controler-${a.piece}')));
    await stabiliser(tester);
    // Plus que ce qui existe : dit sous le champ, rien à valider.
    await tester.enterText(find.byKey(const Key('controle-quantite')), '500');
    await stabiliser(tester);
    expect(find.textContaining('au maximum'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const Key('controle-valider'))).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('controle-quantite')), '5');
    await tester.enterText(find.byKey(const Key('controle-rejet')), '2');
    await stabiliser(tester);
    expect(find.text('Motif du rejet'), findsOneWidget);
    await tester.tap(find.byKey(const Key('controle-valider')));
    await stabiliser(tester);
    expect(find.text('Le motif est obligatoire'), findsOneWidget);
    await tester.tap(_cleCommencantPar('rejet-').first);
    await tester.pump();
    await tester.tap(find.byKey(const Key('controle-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'fabrication');

    await _aller(tester, 'notifications');
    expect(find.text('Rejetée'), findsOneWidget);
    expect(find.text('Pièces rejetées à réaffecter (1)'), findsOneWidget);
    await fermer(tester, c.db);
  });

  testWidgets('PC : 1ère pièce validée, problème de l’atelier répondu, contrôle final sous dérogation', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    late String aff;
    await tester.runAsync(() async {
      await a.preparer();
      final resp = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      final ouvrier = Acteur(utilisateurId: a.karim, appareilId: 'tel-1');
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.definirPreparation(
        a.piece,
        operations: const [(description: 'Tournage', typeMachine: 'Tour CN')],
        options: const [OptionsOperation(controlePremiere: true)],
        acteur: resp,
      );
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.confirmerAchat(a.piece, quantite: 3, acteur: resp);
      aff = await a.atelier.affecter(pieceId: a.piece, machineId: a.tour, ouvrierId: a.karim, acteur: resp);
      await a.atelier.debut(aff, acteur: ouvrier);
      await a.atelier.premierePrete(aff, acteur: ouvrier);
      await a.atelier.signalerProbleme(aff, texte: 'Cote 12 illisible', acteur: ouvrier);
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);

    await _aller(tester, 'controle');
    expect(find.byKey(const Key('controles-atelier')), findsOneWidget);
    await tester.tap(find.byKey(Key('premiere-valider-$aff')));
    await stabiliser(tester);
    expect(find.byKey(const Key('controles-atelier')), findsNothing);
    final statut = await tester.runAsync(() async => (await c.db.select(c.db.affectations).get()).single.premiereStatut);
    expect(statut, 'validee');

    await _aller(tester, 'notifications');
    expect(find.text('Cote 12 illisible'), findsOneWidget);
    await tester.tap(_cleCommencantPar('repondre-'));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('texte-saisie')), 'Voir indice B');
    await tester.tap(find.byKey(const Key('texte-valider')));
    await stabiliser(tester);
    expect(find.text('Cote 12 illisible'), findsNothing);
    final reponses = await tester.runAsync(
      () async => [
        for (final n in await c.db.select(c.db.notificationsAtelier).get())
          if (n.type == 'reponse') '${n.destinataireId} ${n.texte}',
      ],
    );
    expect(reponses, ['${a.karim} Voir indice B']);

    // L'ouvrier finit (autre appareil), puis contrôle final : 1 hors tolérance acceptée par le client.
    await _dansLApp(tester, () async {
      final ouvrier = Acteur(utilisateurId: a.karim, appareilId: 'tel-1');
      await a.atelier.debut(aff, acteur: ouvrier);
      await a.atelier.fin(aff, quantite: 5, acteur: ouvrier);
    });
    await _aller(tester, 'controle');
    await tester.tap(find.byKey(Key('controler-${a.piece}')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('controle-rejet')), '1');
    await stabiliser(tester);
    await tester.tap(_cleCommencantPar('rejet-').first);
    await tester.tap(find.byKey(const Key('decision-derogation')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('derogation-accord')), 'M. Haddad');
    await tester.tap(find.byKey(const Key('controle-valider')));
    await stabiliser(tester);
    final p = await tester.runAsync(() => a.flux.piece(a.piece));
    expect(p!.quantiteAcceptee, 5);
    await fermer(tester, c.db);
  });

  testWidgets('PC : zingage chez un sous-traitant — envoi puis réception, la pièce part au Contrôle', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    await tester.runAsync(() async {
      await a.preparer();
      final resp = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.definirPreparation(
        a.piece,
        operations: const [(description: 'Tournage', typeMachine: 'Tour CN'), (description: 'Zingage', typeMachine: null)],
        options: const [
          OptionsOperation(),
          OptionsOperation(nature: 'traitement_surface', externe: true, fournisseur: 'Galva Blida'),
        ],
        acteur: resp,
      );
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.confirmerAchat(a.piece, quantite: 3, acteur: resp);
      final aff = await a.atelier.affecter(pieceId: a.piece, machineId: a.tour, ouvrierId: a.karim, acteur: resp);
      await a.atelier.debut(aff, acteur: resp);
      await a.atelier.fin(aff, quantite: 5, acteur: resp);
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);

    await _aller(tester, 'sous-traitance');
    expect(find.text('À envoyer (1)'), findsOneWidget);
    await tester.tap(_cleCommencantPar('envoyer-'));
    await stabiliser(tester);
    expect(find.text('Galva Blida'), findsWidgets);
    await tester.tap(find.byKey(const Key('envoi-valider')));
    await stabiliser(tester);
    expect(find.text('Chez les sous-traitants (1)'), findsOneWidget);

    await tester.tap(_cleCommencantPar('recevoir-'));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('reception-valider')));
    await stabiliser(tester);
    expect(find.text('Chez les sous-traitants (0)'), findsOneWidget);
    expect(await tester.runAsync(a.etape), 'controle');
    await fermer(tester, c.db);
  });

  testWidgets('PC : 2e envoi dehors — le sous-traitant du 1er est repris ET visible', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    await tester.runAsync(() async {
      await a.preparer();
      final resp = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.definirPreparation(
        a.piece,
        operations: const [(description: 'Tournage', typeMachine: 'Tour CN'), (description: 'Zingage', typeMachine: null)],
        options: const [OptionsOperation(), OptionsOperation(nature: 'traitement_surface', externe: true)],
        acteur: resp,
      );
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.confirmerAchat(a.piece, quantite: 3, acteur: resp);
      final aff = await a.atelier.affecter(pieceId: a.piece, machineId: a.tour, ouvrierId: a.karim, acteur: resp);
      await a.atelier.debut(aff, acteur: resp);
      await a.atelier.fin(aff, quantite: 5, acteur: resp);
      final op = (await a.flux.operations(a.piece))[1].id;
      await a.atelier.envoyerSousTraitance(pieceId: a.piece, operationId: op, fournisseur: 'Galva Blida', quantite: 2, acteur: resp);
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);
    await _aller(tester, 'sous-traitance');
    await tester.tap(_cleCommencantPar('envoyer-'));
    await stabiliser(tester);
    expect(tester.widget<TextField>(find.byKey(const Key('envoi-fournisseur'))).controller!.text, 'Galva Blida');
    await tester.tap(find.byKey(const Key('envoi-valider')));
    await stabiliser(tester);
    expect(find.text('Chez les sous-traitants (2)'), findsOneWidget);
    await fermer(tester, c.db);
  });

  testWidgets('PC Achats : commander au fournisseur, puis réception avec N° de coulée → Fabrication', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    await tester.runAsync(() async {
      await a.preparer();
      final resp = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.avancer(a.piece, acteur: resp);
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);

    await _aller(tester, 'achats');
    expect(find.text('Commandes fournisseur en cours (0)'), findsOneWidget);
    await tester.tap(_cleCommencantPar('menu-achat-'));
    await stabiliser(tester);
    await tester.tap(_cleCommencantPar('commander-'));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('commande-quantite')), '12,5');
    await tester.enterText(find.byKey(const Key('commande-fournisseur')), 'Métal Blida');
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('commande-valider')));
    await stabiliser(tester);
    expect(find.text('Commandes fournisseur en cours (1)'), findsOneWidget);
    expect(find.textContaining('Métal Blida'), findsWidgets);

    await tester.tap(_cleCommencantPar('recevoir-achat-'));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('recu-coulee')), 'C-4471');
    await tester.tap(find.byKey(const Key('recu-valider')));
    await stabiliser(tester);
    expect(find.text('Commandes fournisseur en cours (0)'), findsOneWidget);
    expect(await tester.runAsync(a.etape), 'fabrication');
    await fermer(tester, c.db);
  });

  testWidgets('PC Commandes : BC client, modifier la quantité (5 → 8) avec motif, puis annuler la commande', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    await tester.runAsync(a.preparer);
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);

    await _aller(tester, 'commandes');
    expect(find.text('BC client manquant'), findsOneWidget);
    await tester.tap(find.byKey(Key('menu-commande-${a.commande}')));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('bc-client-${a.commande}')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('bc-numero')), 'BC 117');
    await tester.tap(find.byKey(const Key('bc-valider')));
    await stabiliser(tester);
    expect(find.text('BC 117'), findsOneWidget);

    await tester.tap(find.byKey(Key('menu-commande-${a.commande}')));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('modifier-commande-${a.commande}')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(Key('modif-quantite-${a.piece}')), '8');
    await tester.enterText(find.byKey(const Key('modif-motif')), 'Appel du client');
    await stabiliser(tester);
    // X3 — pendant ce temps, Karim écrit un commentaire sur la pièce depuis un autre poste.
    a.c.horloge.valeur = DateTime.now().toUtc().add(const Duration(minutes: 1));
    await _dansLApp(
      tester,
      () => a.c.historique.journaliser(
        acteur: Acteur(utilisateurId: a.karim, appareilId: 'pc-2'),
        entite: 'piece',
        entiteId: a.piece,
        pieceId: a.piece,
        action: 'commentaire',
      ),
    );
    await tester.tap(find.byKey(const Key('modif-valider')));
    await stabiliser(tester);
    expect(find.byKey(const Key('modif-concurrente')), findsOneWidget);
    expect(find.textContaining('Karim B. a modifié cette pièce'), findsOneWidget);
    await tester.tap(find.byKey(const Key('modif-concurrente-ok')));
    await stabiliser(tester);
    expect((await tester.runAsync(() => a.flux.piece(a.piece)))!.quantite, 8);

    await tester.tap(find.byKey(Key('menu-commande-${a.commande}')));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('annuler-commande-${a.commande}')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('annulation-motif')), 'Projet arrêté');
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('annulation-valider')));
    await stabiliser(tester);
    // Annulée : elle quitte « En cours » et se retrouve dans « Terminées ».
    expect(find.byKey(Key('menu-commande-${a.commande}')), findsNothing);
    await tester.tap(find.text('Terminées'));
    await stabiliser(tester);
    expect(find.textContaining('Annulée'), findsOneWidget);
    expect((await tester.runAsync(() => a.flux.piece(a.piece)))!.statut, 'annulee');
    await fermer(tester, c.db);
  });

  testWidgets('PC Commandes : une commande terminée ne se modifie plus et ne s’annule plus', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    await tester.runAsync(a.preparer);
    await tester.runAsync(() => c.db.customStatement("UPDATE piece SET statut = 'archivee' WHERE id = ?", [a.piece]));
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);
    await _aller(tester, 'commandes');
    await tester.tap(find.text('Terminées'));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('menu-commande-${a.commande}')));
    await stabiliser(tester);
    MenuItemButton item(String cle) => tester.widget(find.byKey(Key('$cle-${a.commande}')));
    expect(item('annuler-commande').onPressed, isNull);
    expect(item('modifier-commande').onPressed, isNull);
    expect(item('ajouter-tranche').onPressed, isNotNull);
    await fermer(tester, c.db);
  });

  testWidgets('PC Livraison : remise 10 %, encaissement global par chèque rejeté, clients à relancer, retour client', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    await tester.runAsync(() async {
      await a.preparer();
      await (c.db.update(c.db.pieces)..where((x) => x.id.equals(a.piece))).write(
        const PiecesCompanion(
          etapeActuelle: Value('livraison'),
          quantiteAcceptee: Value(5),
          quantiteFaite: Value(5),
          prixFinal: Value(1000),
        ),
      );
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);

    await _aller(tester, 'livraison');
    await tester.tap(_cleCommencantPar('creer-bl-'));
    await stabiliser(tester);
    final bl = (await tester.runAsync(() => c.db.select(c.db.livraisons).getSingle()))!.id;

    // R1 — remise de 10 % sur le BL.
    await tester.tap(find.text('Bons de livraison'));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('menu-bl-$bl')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('bl-remise')));
    await stabiliser(tester);
    await tester.tap(find.text('%'));
    await tester.enterText(find.byKey(const Key('remise-valeur')), '200');
    await stabiliser(tester);
    expect(find.text('La remise dépasse le total du BL'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('remise-valeur')), '10');
    await tester.enterText(find.byKey(const Key('remise-motif')), 'Client fidèle');
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('remise-valider')));
    await stabiliser(tester);
    expect((await tester.runAsync(() => a.encaissements.montantBl(bl)))!, 4500);

    // L'avoir proposé tient compte de la remise, et suit la quantité.
    await tester.tap(find.byKey(Key('menu-bl-$bl')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('bl-retour')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('retour-avoir')).first);
    await stabiliser(tester);
    String avoir() => tester.widget<TextField>(find.byKey(const Key('retour-avoir')).last).controller!.text;
    expect(avoir(), '900');
    await tester.enterText(find.byKey(const Key('retour-qte')), '2');
    await stabiliser(tester);
    expect(avoir(), '1800');
    await tester.tap(find.text('Annuler').last);
    await stabiliser(tester);

    // Y3 + Y4 — un chèque de 6 000 DA : 4 500 sur le BL, 1 500 en crédit ; puis rejeté.
    await tester.tap(find.text('À encaisser'));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('encaissement-global')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('versement-client')));
    await stabiliser(tester);
    await tester.tap(find.text('Sonelgaz').last);
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('encaisser-montant')), '6000');
    await tester.tap(find.byKey(const Key('mode-cheque')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('versement-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'archive');
    expect(find.textContaining('Réparti sur 1 BL'), findsOneWidget);
    expect(find.byKey(const Key('panneau-cheques')), findsOneWidget);
    expect(find.textContaining(RegExp(r'6\s000,00 DA')), findsWidgets);
    await tester.tap(_cleCommencantPar('cheque-rejete-'));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('texte-saisie')), 'Sans provision');
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('texte-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'paiement');
    expect((await tester.runAsync(() => a.encaissements.detail(bl)))!.reste, 4500);
    expect((await tester.runAsync(() async => a.encaissements.creditClient((await c.db.select(c.db.clients).getSingle()).id)))!, 0);

    // Y6 — clients à relancer.
    await tester.tap(find.text('Clients à relancer'));
    await stabiliser(tester);
    expect(find.byKey(const Key('table-relances')), findsOneWidget);
    expect(find.text('Sonelgaz · 1 BL'), findsOneWidget);

    // L2 — retour client : 1 pièce à retoucher.
    await tester.tap(find.text('Bons de livraison'));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('menu-bl-$bl')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('bl-retour')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('retour-motif')), 'Rayure');
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('retour-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'fabrication');
    expect((await tester.runAsync(() => a.flux.piece(a.piece)))!.quantiteSansFacture, 1);
    await fermer(tester, c.db);
  });

  testWidgets('téléphone : DÉBUT → PAUSE (motif) → REPRISE → FIN → la pièce part au Contrôle', (tester) async {
    final c = await tester.runAsync(() => Contexte.creer());
    final a = _Atelier(c!);
    await tester.runAsync(() async {
      await a.preparer();
      final resp = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.confirmerAchat(a.piece, quantite: 3, acteur: resp);
      await a.atelier.affecter(pieceId: a.piece, machineId: a.tour, ouvrierId: a.karim, acteur: resp);
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'tel-1', mode: ModeAppareil.telephone, hoteServeur: '127.0.0.1', portServeur: 1, jeton: 'j'),
      taille: const Size(390, 844),
    );
    await tester.tap(find.byKey(Key('carte-${a.karim}')));
    await stabiliser(tester);
    for (final ch in '2468'.split('')) {
      await tester.tap(find.byKey(Key('pin-$ch')));
      await tester.pump();
    }
    await stabiliser(tester);
    expect(find.text('Axe Ø40'), findsOneWidget);
    expect(find.text('Pas commencé'), findsOneWidget);

    await appuyer(tester, 'bouton-debut');
    await stabiliser(tester);
    expect(find.text('En cours'), findsOneWidget);

    await appuyer(tester, 'bouton-pause');
    await stabiliser(tester);
    await tester.tap(find.text('Panne'));
    await stabiliser(tester);
    expect(find.text('En pause'), findsOneWidget);

    await appuyer(tester, 'bouton-reprise');
    await stabiliser(tester);
    await appuyer(tester, 'bouton-fin');
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('fin-quantite')), '5');
    await tester.tap(find.byKey(const Key('fin-valider')));
    await stabiliser(tester);

    expect(find.text('Aucune pièce dans votre file pour le moment.'), findsOneWidget);
    expect(await tester.runAsync(a.etape), 'controle');
    final types = await tester.runAsync(() async => [for (final p in await c.db.select(c.db.pointages).get()) p.type]);
    expect(types, unorderedEquals(['debut', 'pause', 'reprise', 'fin']));
    await fermer(tester, c.db);
  });

  testWidgets('téléphone : RÉGLAGE → DÉBUT SÉRIE → 1ère pièce validée → FIN avec rebut → FIN par erreur', (tester) async {
    final c = await tester.runAsync(() => Contexte.creer());
    final a = _Atelier(c!);
    late Acteur r;
    await tester.runAsync(() async {
      await a.preparer();
      r = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      await a.flux.avancer(a.piece, acteur: r);
      await a.flux.definirPreparation(
        a.piece,
        operations: const [(description: 'Tournage', typeMachine: 'Tour CN')],
        options: const [OptionsOperation(controlePremiere: true)],
        acteur: r,
      );
      await a.flux.avancer(a.piece, acteur: r);
      await a.flux.confirmerAchat(a.piece, quantite: 3, acteur: r);
      await a.atelier.affecter(pieceId: a.piece, machineId: a.tour, ouvrierId: a.karim, acteur: r);
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'tel-1', mode: ModeAppareil.telephone, hoteServeur: '127.0.0.1', portServeur: 1, jeton: 'j'),
      taille: const Size(390, 844),
    );
    await tester.tap(find.byKey(Key('carte-${a.karim}')));
    await stabiliser(tester);
    for (final ch in '2468'.split('')) {
      await tester.tap(find.byKey(Key('pin-$ch')));
      await tester.pump();
    }
    await stabiliser(tester);

    await appuyer(tester, 'bouton-reglage');
    await stabiliser(tester);
    expect(find.text('Réglage en cours'), findsOneWidget);
    await appuyer(tester, 'bouton-debut-serie');
    await stabiliser(tester);
    expect(find.byKey(const Key('bandeau-premiere')), findsOneWidget);

    // FIN refusée tant que la 1ère pièce n'est pas validée.
    await tester.ensureVisible(find.byKey(const Key('bouton-fin')));
    await stabiliser(tester);
    await appuyer(tester, 'bouton-fin');
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('fin-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'fabrication');

    await tester.ensureVisible(find.byKey(const Key('bouton-premiere')));
    await stabiliser(tester);
    await appuyer(tester, 'bouton-premiere');
    await stabiliser(tester);
    expect(find.text('1ère pièce au contrôle : attendez la réponse.'), findsWidgets);
    expect(find.byKey(const Key('bouton-reprise')), findsNothing);

    // Le contrôleur valide depuis le PC : l'ouvrier reçoit le message.
    final aff = await tester.runAsync(() async => (await c.db.select(c.db.affectations).get()).single.id);
    await _dansLApp(tester, () => a.atelier.validerPremiere(aff!, conforme: true, acteur: r));
    expect(find.text('1ère pièce validée : continuez la série'), findsOneWidget);
    await tester.ensureVisible(_cleCommencantPar('jai-vu-'));
    await stabiliser(tester);
    await tester.tap(_cleCommencantPar('jai-vu-'));
    await stabiliser(tester);
    expect(find.text('1ère pièce validée : continuez la série'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('bouton-reprise')));
    await stabiliser(tester);
    await appuyer(tester, 'bouton-reprise');
    await stabiliser(tester);
    await tester.ensureVisible(find.byKey(const Key('bouton-fin')));
    await stabiliser(tester);
    await appuyer(tester, 'bouton-fin');
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('fin-quantite')), '4');
    await tester.enterText(find.byKey(const Key('fin-rebut')), '1');
    await tester.pump();
    await tester.enterText(find.byKey(const Key('fin-motif-rebut')), 'outil cassé');
    await tester.tap(find.byKey(const Key('fin-valider')));
    await stabiliser(tester);
    final fin = await tester.runAsync(() async => (await c.db.select(c.db.pointages).get()).where((p) => p.type == 'fin').single);
    expect(fin!.quantiteFaite, 4);
    expect(fin.quantiteRebut, 1);
    expect(fin.motifRebut, 'outil cassé');

    // FIN appuyé par erreur : le travail revient.
    await tester.ensureVisible(find.byKey(const Key('fin-par-erreur')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('fin-par-erreur')));
    await stabiliser(tester);
    expect(find.byKey(const Key('bouton-fin')), findsOneWidget);
    await fermer(tester, c.db);
  });

  testWidgets('PC : matière du stock, puis 3 + 2 partagées sur deux tours', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    late String tour2;
    await tester.runAsync(() async {
      await a.preparer();
      final resp = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      final yacine = await c.creerOuvrier('Yacine M.', pin: '1357');
      tour2 = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
        SaisieMachine(nom: 'Tour CN 2', type: 'Tour CN', ouvrierIds: {yacine}),
        acteur: resp,
      );
      await a.flux.avancer(a.piece, acteur: resp); // → ingénieur
      await a.flux.avancer(a.piece, acteur: resp); // → achats
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);

    // Achats : « Du stock » → seule la quantité prise du stock est demandée.
    await _aller(tester, 'achats');
    await tester.tap(find.byKey(Key('acheter-${a.piece}')));
    await stabiliser(tester);
    await tester.tap(find.text('Du stock'));
    await stabiliser(tester);
    expect(find.byKey(const Key('achat-quantite')), findsNothing);
    await tester.enterText(find.byKey(const Key('achat-quantite-stock')), '0,7');
    await tester.tap(find.byKey(const Key('achat-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'fabrication');
    final achat = (await tester.runAsync(() => c.db.select(c.db.achats).get()))!.single;
    expect((achat.origine, achat.quantite), ('stock', 0.7));

    // Affectation : 3 sur Tour CN 1, « + une autre machine », le reste (2) sur Tour CN 2.
    await _aller(tester, 'affectation');
    await tester.tap(find.byKey(Key('affecter-${a.piece}')));
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('choix-machine-${a.tour}')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('affecter-quantite')), '3');
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('affecter-ajouter-machine')));
    await stabiliser(tester);
    expect(find.text('× 3'), findsOneWidget);
    await tester.tap(find.byKey(Key('choix-machine-$tour2')));
    await stabiliser(tester);
    expect(find.text('Total : 5 / 5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('affecter-valider')));
    await stabiliser(tester);
    expect(find.text('À affecter (0)'), findsOneWidget);
    final affs = (await tester.runAsync(() => c.db.select(c.db.affectations).get()))!;
    expect({for (final x in affs) x.machineId: x.quantite}, {a.tour: 3, tour2: 2});
    expect(find.textContaining('× 3 / 5'), findsOneWidget, reason: 'file de Tour CN 1');
    // « Déplacer la file » et « Transférer » : chaque machine proposée montre ses ouvriers.
    await tester.tap(find.byKey(Key('deplacer-file-${a.tour}')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('deplacer-machine')));
    await stabiliser(tester);
    expect(find.byType(MachineEtOuvriers), findsWidgets);
    await tester.tap(find.byType(MachineEtOuvriers).last);
    await stabiliser(tester);
    await tester.tap(find.text('Annuler').last);
    await stabiliser(tester);
    await tester.tap(find.byKey(Key('menu-travail-${affs.firstWhere((x) => x.machineId == a.tour).id}')));
    await stabiliser(tester);
    await tester.tap(find.textContaining('Transférer').last);
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('transfert-machine')));
    await stabiliser(tester);
    expect(find.byType(MachineEtOuvriers), findsNWidgets(2));
    await tester.tap(find.byType(MachineEtOuvriers).last);
    await stabiliser(tester);
    await tester.tap(find.text('Annuler').last);
    await stabiliser(tester);
    await fermer(tester, c.db);
  });

  testWidgets('PC : écran Stock (reste d’une commande), puis Achats « Du stock » fait sortir la matière', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final a = _Atelier(c!);
    await tester.runAsync(() async {
      await a.preparer();
      final resp = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      await a.flux.avancer(a.piece, acteur: resp); // → ingénieur
      await a.flux.avancer(a.piece, acteur: resp); // → achats
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await _connecterAdmin(tester);

    await _aller(tester, 'stock');
    expect(find.textContaining('Aucun article en stock'), findsOneWidget);
    await tester.tap(find.byKey(const Key('stock-nouvel-article')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('article-cote-0')), '45');
    await tester.enterText(find.byKey(const Key('article-quantite')), '2,5');
    await tester.tap(find.byKey(const Key('article-enregistrer')));
    await stabiliser(tester);
    final article = (await tester.runAsync(() => c.db.select(c.db.articlesStock).get()))!.single;
    expect(find.byKey(Key('article-dispo-${article.id}')), findsOneWidget);
    expect(find.text('\u20662,5 m\u2069'), findsOneWidget);

    // Achats : « Du stock », l'article est proposé, 1 m sort du magasin.
    await _aller(tester, 'achats');
    await tester.tap(find.byKey(Key('acheter-${a.piece}')));
    await stabiliser(tester);
    await tester.tap(find.text('Du stock'));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('achat-quantite-stock')), '3');
    await tester.tap(find.byKey(const Key('achat-valider')));
    await stabiliser(tester);
    expect(find.text('Pas assez en stock pour cette quantité.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('achat-quantite-stock')), '1');
    await tester.tap(find.byKey(const Key('achat-valider')));
    await stabiliser(tester);
    expect(await tester.runAsync(a.etape), 'fabrication');
    expect(await tester.runAsync(() => a.flux.stock.disponible(article.id)), 1.5);
    await fermer(tester, c.db);
  });

  testWidgets('téléphone : « pièces prêtes pour l’op. suivante » pendant le travail', (tester) async {
    final c = await tester.runAsync(() => Contexte.creer());
    final a = _Atelier(c!);
    late String affectation;
    await tester.runAsync(() async {
      await a.preparer();
      final resp = Acteur(utilisateurId: a.admin, appareilId: 'pc-1');
      await a.flux.definirPreparation(
        a.piece,
        operations: const [(description: 'Tournage', typeMachine: 'Tour CN'), (description: 'Fraisage', typeMachine: null)],
        acteur: resp,
      );
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.avancer(a.piece, acteur: resp);
      await a.flux.confirmerAchat(a.piece, quantite: 3, acteur: resp);
      affectation = await a.atelier.affecter(pieceId: a.piece, machineId: a.tour, ouvrierId: a.karim, acteur: resp);
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'tel-1', mode: ModeAppareil.telephone, hoteServeur: '127.0.0.1', portServeur: 1, jeton: 'j'),
      taille: const Size(390, 844),
    );
    await tester.tap(find.byKey(Key('carte-${a.karim}')));
    await stabiliser(tester);
    for (final ch in '2468'.split('')) {
      await tester.tap(find.byKey(Key('pin-$ch')));
      await tester.pump();
    }
    await stabiliser(tester);
    expect(find.byKey(const Key('bouton-pretes')), findsNothing, reason: 'pas encore commencé');
    await appuyer(tester, 'bouton-debut');
    await stabiliser(tester);
    await tester.ensureVisible(find.byKey(const Key('bouton-pretes')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('bouton-pretes')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('fin-quantite')), '3');
    await tester.tap(find.byKey(const Key('fin-valider')));
    await stabiliser(tester);
    final t = (await tester.runAsync(() => c.db.select(c.db.transfertsOperation).get()))!.single;
    expect((t.affectationId, t.quantite), (affectation, 3));
    expect(find.textContaining('Pièces prêtes pour l’op. suivante · 3'), findsOneWidget);
    await fermer(tester, c.db);
  });
}
