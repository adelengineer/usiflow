import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/plans_repository.dart';
import 'package:usiflow/data/repositories/roles_repository.dart';
import 'package:usiflow/data/repositories/stock_repository.dart';
import 'package:usiflow/data/repositories/utilisateurs_repository.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/domain/acces.dart';
import 'package:usiflow/domain/services/demo_service.dart';
import 'package:usiflow/features/phone/accueil_telephone_page.dart';
import 'package:usiflow/features/phone/ecrans_bureau.dart';
import 'package:usiflow/l10n/l10n.dart';
import 'package:usiflow/network/bureau_telephone.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/providers.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, lancer, stabiliser;

/// Le Serveur sans le réseau : mêmes règles et mêmes réponses JSON, dans la même base.
class ServeurDirect implements AccesBureau {
  ServeurDirect(this.db, this.utilisateurId, this.dossier);
  final AppDatabase db;
  final String utilisateurId;
  final Directory? dossier;
  static bool coupe = false;
  late final _b = BureauTelephone(db, dossierPlans: dossier);

  Future<Map<String, dynamic>> _json(Future<Map<String, Object?>> Function() f) async {
    if (coupe) throw const ReseauException(ErreurReseau.injoignable);
    try {
      return jsonDecode(jsonEncode(await f())) as Map<String, dynamic>;
    } on BureauException catch (e) {
      throw ReseauException(ErreurReseau.reponseInvalide, e.code);
    }
  }

  @override
  Future<Map<String, dynamic>> vue(EcranTelephone e, {String recherche = ''}) =>
      _json(() => _b.vue(e, utilisateurId, recherche: recherche));
  @override
  Future<Map<String, dynamic>> accueil() => _json(() => _b.accueil(utilisateurId));
  @override
  Future<Map<String, dynamic>> agir(String action, Map<String, Object?> d) =>
      _json(() => _b.agir(action, jsonDecode(jsonEncode(d)) as Map<String, dynamic>, utilisateurId: utilisateurId, appareilId: 'tel'));
  @override
  Future<String> photo(EcranTelephone e, String pieceId, String nom, List<int> contenu, {bool plan = false}) async => 'photo-1';
}

/// Le PC 0.3.43 : refuse au responsable les écrans qu'il ne lui ouvre pas encore.
class AncienServeur extends ServeurDirect {
  AncienServeur(AppDatabase db) : super(db, '', null);
  @override
  Future<Map<String, dynamic>> vue(EcranTelephone e, {String recherche = ''}) async =>
      throw const ReseauException(ErreurReseau.reponseInvalide, 'droits_refuses');
  @override
  Future<Map<String, dynamic>> accueil() async => throw const ReseauException(ErreurReseau.reponseInvalide, 'requete_invalide');
}

List<Override> bureauDirect(AppDatabase db) => [
  accesBureauProvider.overrideWith((ref) {
    final id = ref.watch(sessionProvider.select((s) => s?.id));
    return id == null ? null : ServeurDirect(db, id, null);
  }),
  ouvrirBureauProvider.overrideWithValue(
    (id, pin) async => pin == '1111' ? {'etat': 'ok', 'jeton': 'x'} : {'etat': 'refuse', 'restants': 4},
  ),
  prendrePhotoProvider.overrideWithValue((camera) async => ('p.jpg', Uint8List.fromList([1, 2, 3]))),
];

const telephone = ConfigAppareil(appareilId: 'tel', mode: ModeAppareil.telephone, hoteServeur: '127.0.0.1', portServeur: 1, jeton: 'j');

Future<Contexte> demoSurTelephone(WidgetTester tester) async {
  final c = (await tester.runAsync(Contexte.creer))!;
  await tester.runAsync(() async {
    await c.creerAdmin();
    await DemoService(c.db, hachage: const Hachage.rapide()).charger();
    // Comme après une synchro : les PIN du bureau restent sur le Serveur.
    await c.db.customStatement('UPDATE utilisateur SET pin_hash = NULL WHERE identifiant IS NOT NULL');
  });
  return c;
}

Future<void> fermerDemo(WidgetTester tester, Contexte c) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(() => c.db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));
}

Future<Utilisateur> compte(WidgetTester tester, Contexte c, String identifiant) async =>
    (await tester.runAsync(() => (c.db.select(c.db.utilisateurs)..where((u) => u.identifiant.equals(identifiant))).getSingle()))!;

void main() {
  Future<void> toucher(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(f.first);
    await stabiliser(tester);
  }

  Finder cle(String debut) =>
      find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith(debut));

  Future<void> entrer(WidgetTester tester, Contexte c, String identifiant) async {
    final u = await compte(tester, c, identifiant);
    await tester.scrollUntilVisible(find.byKey(Key('carte-${u.id}')), 150, scrollable: find.byType(Scrollable).first);
    await toucher(tester, find.byKey(Key('carte-${u.id}')));
  }

  tearDown(() => ServeurDirect.coupe = false);

  // La démo a été chargée hors du temps simulé : laisser finir ses requêtes.
  Future<void> attendre(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 10 && f.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await stabiliser(tester);
    }
    expect(f, findsWidgets);
  }

  // Menu du bas, ou « Mes écrans ».
  Future<void> ecran(WidgetTester tester, EcranTelephone e) async {
    final f = find.byKey(Key('menu-tel-${e.name}'));
    if (f.evaluate().isEmpty) await toucher(tester, find.byKey(const Key('menu-tel-plus')));
    await toucher(tester, f);
  }

  // Petit écran, texte agrandi : tout doit tenir, dans les trois langues.
  for (final langue in ['fr', 'ar', 'en']) {
    testWidgets('chaque rôle ouvre son écran et sa fenêtre d’action ($langue, petit écran)', (tester) async {
      final c = await demoSurTelephone(tester);
      await tester.runAsync(() => c.db.customStatement("UPDATE utilisateur SET langue = '$langue'"));
      tester.platformDispatcher.textScaleFactorTestValue = 1.2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await lancer(tester, c.db, config: telephone, taille: const Size(360, 640), extra: bureauDirect(c.db));
      for (final (id, action) in [
        ('demo.chef', 'affecter-'),
        ('demo.methodes', 'preparer-'),
        ('demo.achats', 'acheter-'),
        ('demo.controle', 'controler-'),
        ('demo.livraison', 'livrer-'),
      ]) {
        await entrer(tester, c, id);
        expect(find.byKey(const Key('changer-utilisateur')), findsOneWidget, reason: '$id est entré');
        if (id == 'demo.chef') await ecran(tester, EcranTelephone.affectation);
        final bouton = cle(action);
        if (id == 'demo.methodes' && find.byKey(const Key('menu-tel-preparation')).evaluate().isNotEmpty) {
          await toucher(tester, find.byKey(const Key('menu-tel-preparation')));
        }
        for (var i = 0; i < 6 && bouton.evaluate().isEmpty; i++) {
          // La démo a été chargée hors du temps simulé : laisser finir ses requêtes.
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
          await stabiliser(tester);
          if (bouton.evaluate().isNotEmpty) break;
          await tester.drag(find.byType(ListView).last, const Offset(0, -250));
          await stabiliser(tester);
        }
        expect(bouton, findsWidgets, reason: '$id : bouton $action');
        await toucher(tester, bouton);
        expect(find.byKey(const Key('feuille-valider')), findsOneWidget, reason: '$id : fenêtre ouverte');
        expect(tester.takeException(), isNull, reason: id);
        await toucher(tester, find.byKey(const Key('tel-fermer')));
        expect(find.byKey(const Key('feuille-valider')), findsNothing);
        await toucher(tester, find.byKey(const Key('changer-utilisateur')));
      }
      expect(tester.takeException(), isNull);
      await fermerDemo(tester, c);
    });
  }

  for (final langue in ['fr', 'ar', 'en']) {
    testWidgets('responsable : tous les écrans du PC et leurs fenêtres ($langue, petit écran)', (tester) async {
      final c = await demoSurTelephone(tester);
      await tester.runAsync(() => c.db.customStatement("UPDATE utilisateur SET langue = '$langue'"));
      // Ce que la petite démo n'a pas : un article en stock, un BL pas encore payé.
      await tester.runAsync(() async {
        await StockRepository(c.db, c.historique).enregistrer(dimension: 'Ø50', acteur: Acteur.systeme);
        final livraisons = LivraisonsRepository(c.db, c.historique, FluxRepository(c.db, c.historique));
        final p = (await livraisons.surveillerALivrer().first).first;
        await c.db.customUpdate("UPDATE piece SET prix_final = 1500 WHERE id = '${p.piece.id}'", updates: {c.db.pieces});
        await livraisons.creerBl(
          clientId: p.clientId,
          quantites: {p.piece.id: p.piece.quantiteAcceptee - p.piece.quantiteLivree},
          surServeur: true,
          acteur: Acteur.systeme,
        );
        // Et deux opérations faites dehors : une à envoyer, une déjà partie.
        final atelier = AtelierRepository(c.db, c.historique, FluxRepository(c.db, c.historique));
        final ops = (await atelier.surveillerAAffecter().first).take(2).toList();
        for (final o in ops) {
          await c.db.customUpdate("UPDATE operation SET externe = 1 WHERE id = '${o.operationId}'", updates: {c.db.operations});
        }
        await atelier.envoyerSousTraitance(
          pieceId: ops.last.piece.id,
          operationId: ops.last.operationId!,
          fournisseur: 'Traitement Blida',
          quantite: 1,
          acteur: Acteur.systeme,
        );
      });
      tester.platformDispatcher.textScaleFactorTestValue = 1.2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await lancer(tester, c.db, config: telephone, taille: const Size(360, 640), extra: bureauDirect(c.db));
      await entrer(tester, c, 'demo.chef');
      for (final (e, fenetres) in <(EcranTelephone, List<String>)>[
        (EcranTelephone.commandes, ['tel-nouvelle-commande', 'delai-']),
        (EcranTelephone.clients, ['tel-nouveau-client', 'client-tel-']),
        (EcranTelephone.stock, ['tel-nouvel-article', 'article-tel-']),
        (EcranTelephone.sousTraitance, ['envoyer-st-', 'recevoir-']),
        (EcranTelephone.tarification, ['prix-']),
        (EcranTelephone.paiement, ['encaisser-']),
        (EcranTelephone.devis, ['tel-nouveau-devis']),
        (EcranTelephone.journee, []),
        (EcranTelephone.archive, []),
        (EcranTelephone.utilisateurs, ['personne-tel-']),
      ]) {
        await ecran(tester, e);
        await attendre(tester, find.byKey(const Key('recherche-tel')));
        expect(find.byKey(const Key('erreur-bureau')), findsNothing, reason: e.name);
        for (final f in fenetres) {
          for (var i = 0; i < 12 && cle(f).evaluate().isEmpty; i++) {
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
            await stabiliser(tester);
            if (cle(f).evaluate().isEmpty && i > 2) await tester.drag(find.byType(ListView).last, const Offset(0, -250));
          }
          expect(cle(f), findsWidgets, reason: '${e.name} $f');
          await toucher(tester, cle(f));
          await stabiliser(tester);
          final bouton = e == EcranTelephone.utilisateurs ? 'acces-enregistrer' : 'feuille-valider';
          expect(find.byKey(Key(bouton)), findsOneWidget, reason: '${e.name} $f');
          expect(tester.takeException(), isNull, reason: '${e.name} $f');
          if (e == EcranTelephone.utilisateurs) {
            expect(find.byKey(const Key('acces-tel-devis')), findsOneWidget);
            await toucher(tester, find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextButton)).last);
          } else {
            await toucher(tester, find.byKey(const Key('tel-fermer')));
          }
          expect(find.byKey(Key(bouton)), findsNothing, reason: '${e.name} $f fermée');
        }
      }
      await fermerDemo(tester, c);
    });
  }

  testWidgets('téléphone : nouvelle commande avec un nouveau client, puis ouvrir les prix à une personne', (tester) async {
    final c = await demoSurTelephone(tester);
    await lancer(tester, c.db, config: telephone, taille: const Size(360, 740), extra: bureauDirect(c.db));
    await entrer(tester, c, 'demo.chef');
    await ecran(tester, EcranTelephone.commandes);
    await attendre(tester, find.byKey(const Key('tel-nouvelle-commande')));
    await toucher(tester, find.byKey(const Key('tel-nouvelle-commande')));
    FilledButton valider() => tester.widget(find.byKey(const Key('feuille-valider')));
    expect(valider().onPressed, isNull);
    await toucher(tester, find.byKey(const Key('tel-choisir-client')));
    await toucher(tester, find.byKey(const Key('tel-client-nouveau')));
    await tester.enterText(find.byKey(const Key('tel-client-nom')), 'Meca Sud');
    await tester.pump();
    await toucher(tester, find.byKey(const Key('feuille-valider')).last);
    await attendre(tester, find.text('Meca Sud'));
    await toucher(tester, find.byKey(const Key('tel-cmd-delai')));
    await toucher(tester, find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
    await tester.enterText(find.byKey(const Key('tel-ligne-0')), 'Flasque');
    await tester.pump();
    await toucher(tester, find.byKey(const Key('feuille-valider')));
    await attendre(tester, find.textContaining('Flasque'));
    final p = (await tester.runAsync(() => (c.db.select(c.db.pieces)..where((x) => x.designation.equals('Flasque'))).getSingle()))!;
    expect(p.etapeActuelle, 'ingenieur');

    final u = await compte(tester, c, 'demo.methodes');
    await ecran(tester, EcranTelephone.utilisateurs);
    await attendre(tester, find.byKey(Key('personne-tel-${u.id}')));
    await toucher(tester, find.byKey(Key('personne-tel-${u.id}')));
    await toucher(tester, find.descendant(of: find.byKey(const Key('acces-tel-tarification')), matching: find.text('Modifier')));
    await toucher(tester, find.byKey(const Key('acces-enregistrer')));
    await attendre(tester, find.byKey(Key('personne-tel-${u.id}')));
    expect(find.byKey(const Key('acces-enregistrer')), findsNothing);
    expect(
      AccesPersonne.fromJson((await compte(tester, c, 'demo.methodes')).acces).telephone[EcranTelephone.tarification],
      Niveau.modifier,
    );
    expect(tester.takeException(), isNull);
    await fermerDemo(tester, c);
  });

  testWidgets('Achats : confirmer, la pièce quitte la liste ; PC coupé : liste gardée, message clair', (tester) async {
    final c = await demoSurTelephone(tester);
    await lancer(tester, c.db, config: telephone, taille: const Size(390, 844), extra: bureauDirect(c.db));
    await entrer(tester, c, 'demo.achats');
    await attendre(tester, cle('acheter-'));
    final avant = cle('piece-tel-').evaluate().length;
    expect(avant, greaterThan(0));
    await toucher(tester, cle('acheter-'));
    FilledButton valider() => tester.widget<FilledButton>(find.byKey(const Key('feuille-valider')));
    expect(valider().onPressed, isNull, reason: 'pas de quantité : bouton éteint');
    await tester.enterText(find.byKey(const Key('tel-quantite-achat')), '12,5');
    await tester.pump();
    ServeurDirect.coupe = true;
    await toucher(tester, find.byKey(const Key('feuille-valider')));
    expect(find.byKey(const Key('feuille-valider')), findsOneWidget, reason: 'pas de réponse : la saisie reste');
    expect(find.textContaining('ne sera pas faite deux fois'), findsOneWidget);
    ServeurDirect.coupe = false;
    await tester.pump(const Duration(seconds: 9));
    await toucher(tester, find.byKey(const Key('feuille-valider')));
    expect(find.byKey(const Key('feuille-valider')), findsNothing);
    expect(cle('piece-tel-').evaluate().length, lessThan(avant + 1));
    final l = await tester.runAsync(() => c.db.customSelect("SELECT quantite FROM achat WHERE appareil_origine = 'tel'").get());
    expect(l!.map((r) => r.read<double>('quantite')), [12.5]);
    ServeurDirect.coupe = true;
    await tester.pump(EcranBureau.intervalle);
    await stabiliser(tester);
    expect(find.textContaining('PC injoignable. Voici la liste de'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await fermerDemo(tester, c);
  });

  testWidgets('sans écran ni machine : message clair ; mauvais PIN refusé par le Serveur', (tester) async {
    final c = (await tester.runAsync(Contexte.creer))!;
    final (u, n) = (await tester.runAsync(() async {
      final u = await c.utilisateurs.creer(
        SaisieUtilisateur(nom: 'Omar', pin: '2468', roleIds: {await c.roleId('facturation')}),
        acteur: Acteur.systeme,
      );
      await c.utilisateurs.definirAcces(u, const AccesPersonne(telephone: {EcranTelephone.archive: Niveau.cache}), acteur: Acteur.systeme);
      final n = await c.creerAdmin();
      await c.db.customStatement("UPDATE utilisateur SET pin_hash = NULL WHERE id = '$n'");
      return (u, n);
    }))!;
    await lancer(tester, c.db, config: telephone, taille: const Size(360, 640), extra: bureauDirect(c.db));
    Future<void> pin(String p) async {
      for (final ch in p.split('')) {
        await tester.ensureVisible(find.byKey(Key('pin-$ch')));
        await tester.tap(find.byKey(Key('pin-$ch')));
        await tester.pump();
      }
      await stabiliser(tester);
    }

    await toucher(tester, find.byKey(Key('carte-$u')));
    await pin('2468');
    expect(find.byKey(const Key('sans-ecran')), findsOneWidget);
    await toucher(tester, find.byKey(const Key('changer-utilisateur')));
    await toucher(tester, find.byKey(Key('carte-$n')));
    await pin('9999');
    expect(find.textContaining('4'), findsWidgets);
    expect(find.byKey(const Key('changer-utilisateur')), findsNothing);
    await pin('1111');
    expect(find.byKey(const Key('menu-tel-suivi')), findsOneWidget);
    expect(find.byKey(const Key('menu-tel-plus')), findsOneWidget);
    await fermer(tester, c.db);
  });

  // Adel, 01/01/2027 : téléphone à jour, PC pas encore ; « Vous n'avez plus ce droit » trompait.
  testWidgets('PC resté sur l’ancienne version : le téléphone dit de mettre à jour le PC', (tester) async {
    final c = (await tester.runAsync(Contexte.creer))!;
    final n = (await tester.runAsync(() async {
      final n = await c.creerAdmin();
      await c.db.customStatement("UPDATE utilisateur SET pin_hash = NULL WHERE id = '$n'");
      return n;
    }))!;
    await lancer(
      tester,
      c.db,
      config: telephone,
      taille: const Size(360, 640),
      extra: [
        ...bureauDirect(c.db).skip(1),
        accesBureauProvider.overrideWith((ref) => ref.watch(sessionProvider) == null ? null : AncienServeur(c.db)),
        versionServeurProvider.overrideWith((ref) async => '0.3.9'),
      ],
    );
    await toucher(tester, find.byKey(Key('carte-$n')));
    for (var i = 0; i < 4; i++) {
      await tester.ensureVisible(find.byKey(const Key('pin-1')));
      await tester.tap(find.byKey(const Key('pin-1')));
      await tester.pump();
    }
    await stabiliser(tester);
    expect(find.byKey(const Key('bandeau-version')), findsOneWidget);
    expect(find.textContaining('0.3.9'), findsOneWidget);
    await toucher(tester, find.byKey(const Key('menu-tel-plus')));
    await toucher(tester, find.byKey(const Key('menu-tel-commandes')));
    final l = tester.element(find.byType(Scaffold).first).l10n;
    expect(find.text(l.navCommandes), findsWidgets);
    expect(find.text(l.telMiseAJourPc), findsOneWidget);
    expect(find.text(l.telDroitRefuse), findsNothing);
    await fermer(tester, c.db);
  });

  test('comparer les versions', () {
    expect(comparerVersions('0.3.9', '0.3.44'), isNegative);
    expect(comparerVersions('0.3.44', '0.3.44+47'), 0);
    expect(comparerVersions('0.4', '0.3.44'), isPositive);
  });

  testWidgets('PC : régler l’accès d’une personne, puis revenir au rôle', (tester) async {
    final c = (await tester.runAsync(Contexte.creer))!;
    final id = (await tester.runAsync(() async {
      await c.creerAdmin();
      final id = await c.creerOuvrier('Nadia');
      return id;
    }))!;
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc', mode: ModeAppareil.serveur),
      adminExiste: true,
      taille: const Size(1100, 700),
    );
    await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
    await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
    await toucher(tester, find.byKey(const Key('login-valider')));
    await toucher(tester, find.byKey(const Key('nav-parametres')));
    if (find.byKey(Key('acces-$id')).evaluate().isEmpty) await toucher(tester, find.text('Utilisateurs'));
    await toucher(tester, find.byKey(Key('acces-$id')));
    Future<void> niveau(String ligne, String texte) =>
        toucher(tester, find.descendant(of: find.byKey(Key('acces-$ligne')), matching: find.text(texte)));
    await niveau('tel-controle', 'Modifier');
    await niveau('pc-achats', 'Voir');
    await toucher(tester, find.byKey(const Key('acces-enregistrer')));
    Future<String?> lu() async => (await (c.db.select(c.db.utilisateurs)..where((u) => u.id.equals(id))).getSingle()).acces;
    String? acces;
    lu().then((v) => acces = v);
    await stabiliser(tester);
    expect(jsonDecode(acces!), {
      'pc': {'achats': 'voir'},
      'telephone': {'controle': 'modifier'},
    });
    await toucher(tester, find.byKey(Key('acces-$id')));
    await toucher(tester, find.byKey(const Key('acces-role')));
    await toucher(tester, find.byKey(const Key('acces-enregistrer')));
    acces = 'x';
    lu().then((v) => acces = v);
    await stabiliser(tester);
    expect(acces, isNull);
    expect(tester.takeException(), isNull);
    await fermer(tester, c.db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('Scanner la fiche d’un autre : qui voit le Suivi y retrouve la pièce ; les autres ont le message', (tester) async {
    final c = await demoSurTelephone(tester);
    final chef = await compte(tester, c, 'demo.chef');
    final (aff, numero) = (await tester.runAsync(() async {
      final r = await c.db
          .customSelect(
            "SELECT a.id, p.numero FROM affectation a JOIN operation o ON o.id = a.operation_id JOIN piece p ON p.id = o.piece_id "
            "WHERE a.supprime = 0 AND a.statut <> 'terminee' AND a.statut <> 'retiree' AND a.ouvrier_id IS NOT NULL AND a.ouvrier_id <> ?1 "
            'AND p.numero IS NOT NULL LIMIT 1',
            variables: [Variable.withString(chef.id)],
          )
          .getSingle();
      return (r.read<String>('id'), r.read<String>('numero'));
    }))!;
    await lancer(tester, c.db, config: telephone, taille: const Size(360, 740), extra: bureauDirect(c.db));
    await entrer(tester, c, 'demo.chef');
    await attendre(tester, find.byKey(const Key('scanner-fiche')));
    final page = tester.element(find.byType(AccueilTelephonePage));
    unawaited(ouvrirFicheScannee(page, page as WidgetRef, texteLu: 'USIFLOW:AFF:$aff'));
    await attendre(tester, find.byKey(const Key('recherche-tel')));
    expect(tester.widget<TextField>(find.byKey(const Key('recherche-tel'))).controller!.text, numero);
    await attendre(tester, find.textContaining(numero).hitTestable());
    expect(tester.takeException(), isNull);
    await fermerDemo(tester, c);
  });

  testWidgets('Accueil : seuls les écrans ouverts sont comptés', (tester) async {
    final c = await demoSurTelephone(tester);
    final achats = await compte(tester, c, 'demo.achats');
    final chef = await compte(tester, c, 'demo.chef');
    final d = (await tester.runAsync(() => ServeurDirect(c.db, achats.id, null).accueil()))!;
    final tout = (await tester.runAsync(() => ServeurDirect(c.db, chef.id, null).accueil()))!;
    final vus = (await tester.runAsync(() => RolesRepository(c.db, c.historique).ecransTelephoneDe(achats.id)))!;
    expect((d['comptes'] as Map).keys.toSet().difference({for (final e in vus.keys) e.name}), isEmpty);
    expect((tout['comptes'] as Map).length, greaterThan((d['comptes'] as Map).length));
    await fermerDemo(tester, c);
  });

  testWidgets('Livraison : le plus urgent en premier, bouton « Livrer » visible sans défiler', (tester) async {
    final c = await demoSurTelephone(tester);
    final u = await compte(tester, c, 'demo.livraison');
    final vue = (await tester.runAsync(() => ServeurDirect(c.db, u.id, null).vue(EcranTelephone.livraison)))!;
    final delais = [
      for (final x in vue['clients'] as List) [for (final p in (x as Map)['pieces'] as List) (p as Map)['delai'] as Comparable<Object?>],
    ];
    expect(delais, isNotEmpty);
    for (final d in [
      ...delais,
      [for (final d in delais) d.first],
    ]) {
      expect(d, [...d]..sort((a, b) => a.compareTo(b)));
    }
    await lancer(tester, c.db, config: telephone, taille: const Size(360, 640), extra: bureauDirect(c.db));
    await entrer(tester, c, 'demo.livraison');
    for (var i = 0; i < 6 && cle('livrer-').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(cle('livrer-').hitTestable(), findsWidgets);
    await fermerDemo(tester, c);
  });

  testWidgets('Ingénieur : gamme, matière et envoi depuis le téléphone ; « ⋮ » : plan, photo, besoin, retour', (tester) async {
    final c = await demoSurTelephone(tester);
    await lancer(tester, c.db, config: telephone, taille: const Size(360, 640), extra: bureauDirect(c.db));
    await entrer(tester, c, 'demo.methodes');
    await attendre(tester, cle('preparer-'));
    Future<int> nb(String sql) async => (await tester.runAsync(() => c.db.customSelect(sql).getSingle()))!.read<int>('n');
    final bouton = cle('preparer-').first;
    final id = '${tester.widget(bouton).key}'.replaceAll(RegExp(r".*preparer-|'.*"), '');
    await toucher(tester, find.byKey(Key('plus-$id')));
    for (final a in ['photo-plan', 'photo', 'commenter', 'besoin', 'reculer']) {
      expect(find.byKey(Key('$a-$id')), findsOneWidget, reason: a);
    }
    await tester.tapAt(const Offset(180, 8));
    await stabiliser(tester);
    // Une photo jointe se revoit sur le téléphone, avec un nom clair ; sans photo, pas de bouton.
    final photos = find.byKey(Key('voir-photos-$id'));
    expect(photos, findsNothing);
    await tester.runAsync(
      () => PlansRepository(c.db, c.historique, dossier: null).ajouter(
        pieceId: id,
        nomFichier: 'photo.jpg',
        contenu: Uint8List.fromList([1, 2, 3]),
        joint: true,
        acteur: const Acteur(appareilId: 'tel'),
      ),
    );
    await attendre(tester, photos);
    await tester.ensureVisible(photos);
    await tester.pump();
    await toucher(tester, photos);
    expect(find.textContaining('Photo du '), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await stabiliser(tester);
    await toucher(tester, find.byKey(Key('preparer-$id')));
    await tester.enterText(find.byKey(const Key('tel-brut')), 'Ø50 × 120');
    await tester.ensureVisible(find.byKey(const Key('tel-op-0')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('tel-op-0')), 'Tournage ébauche');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('feuille-valider')));
    await tester.pump();
    await toucher(tester, find.byKey(const Key('feuille-valider')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await stabiliser(tester);
    expect(find.byKey(const Key('feuille-valider')), findsNothing);
    expect(await nb("SELECT COUNT(*) AS n FROM operation WHERE piece_id = '$id' AND supprime = 0 AND description = 'Tournage ébauche'"), 1);
    await attendre(tester, find.byKey(Key('avancer-$id')));
    await tester.ensureVisible(find.byKey(Key('avancer-$id')));
    await tester.pump();
    await toucher(tester, find.byKey(Key('avancer-$id')));
    await toucher(tester, find.byKey(const Key('feuille-valider')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await stabiliser(tester);
    for (var i = 0; i < 10 && find.byKey(Key('piece-tel-$id')).evaluate().isNotEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await stabiliser(tester);
    }
    expect(find.byKey(Key('piece-tel-$id')), findsNothing, reason: 'partie aux Achats');
    expect(await nb("SELECT COUNT(*) AS n FROM piece WHERE id = '$id' AND etape_actuelle = 'achats'"), 1);
    expect(tester.takeException(), isNull);
    await fermerDemo(tester, c);
  });
}
