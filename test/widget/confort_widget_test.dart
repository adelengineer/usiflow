import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/core/diagnostic/controle_sante.dart';
import 'package:usiflow/core/licence/licence.dart';
import 'package:usiflow/core/sauvegarde/sauvegarde_service.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/devis_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/roles_repository.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/features/assistance/assistance_providers.dart';
import 'package:usiflow/features/settings/rappel_copie.dart';
import 'package:usiflow/features/shell/desktop_shell.dart';
import 'package:usiflow/providers.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, lancer, stabiliser;

/// Les vraies polices de l'application : celle des tests, plus large, ferait déborder à tort.
Future<void> _police(String famille) async {
  final l = FontLoader(famille);
  for (final g in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$famille-$g.ttf').readAsBytesSync())));
  }
  await l.load();
}

class _SanteDisque extends SanteNotifier {
  @override
  Future<ResultatSante?> build() async =>
      ResultatSante(faitLe: DateTime.utc(2026), baseIntacte: true, tailleBase: 3 << 20, libreDonnees: 1 << 20);
}

class _SauvegardeRatee extends EchecSauvegardeNotifier {
  @override
  Object? build() => 'disque absent';
}

/// Toutes les alertes de la barre du haut en même temps : licence d'essai, copie USB à faire,
/// disque presque plein, sauvegarde ratée.
List<Override> toutesAlertes(AppDatabase db) => [
  etatLicenceProvider.overrideWith((ref) => Stream.value(const EtatLicence(statut: StatutLicence.essai, joursRestants: 23))),
  sauvegardeServiceProvider.overrideWith((ref) async => SauvegardeService(db, dossier: Directory('absent'))),
  sauvegardesListeProvider.overrideWith((ref) async => const []),
  donneesReellesProvider.overrideWith((ref) => Stream.value(true)),
  joursDepuisCopieExterneProvider.overrideWith((ref) => Stream.value(null)),
  santeProvider.overrideWith(_SanteDisque.new),
  echecSauvegardeProvider.overrideWith(_SauvegardeRatee.new),
];

/// Suppressions confirmées et annulables, écrans sans débordement ni bouton trop petit.
void main() {
  late Contexte c;
  late String ouvrier, client, machine;

  Future<void> ouvrir(WidgetTester tester, {Size taille = const Size(1400, 1000), bool alertes = false}) async {
    await tester.runAsync(() async {
      c = await Contexte.creer();
      final a = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc-1');
      ouvrier = await c.creerOuvrier('Hamza B.', pin: '2468');
      client = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'SARL Atlas'), acteur: a);
      machine = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
        SaisieMachine(nom: 'Centre 1', type: 'Fraiseuse', ouvrierIds: {ouvrier}),
        acteur: a,
      );
      await CommandesRepository(c.db, c.historique, horloge: c.horloge).creer(
        SaisieCommande(
          clientId: client,
          delai: DateTime.utc(2026, 12, 15),
          matiereClient: true,
          lignes: const [SaisieLigne(designation: 'Corps de palier avec flasque et joints', quantite: 5)],
        ),
        acteur: a,
        surServeur: true,
      );
    });
    await lancer(
      tester,
      c.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
      taille: taille,
      extra: alertes ? toutesAlertes(c.db) : const [],
    );
    await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
    await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
    await tester.tap(find.byKey(const Key('login-valider')));
    await stabiliser(tester);
  }

  Future<void> toucher(WidgetTester tester, String cle) async {
    await tester.tap(find.byKey(Key(cle)));
    await stabiliser(tester);
  }

  /// Compte les lignes encore actives, dans la zone de temps simulé du test.
  Future<int> actif(WidgetTester tester, String table, String id) async {
    int? n;
    c.db
        .customSelect("SELECT COUNT(*) AS n FROM $table WHERE id = '$id' AND actif = 1 AND supprime = 0")
        .getSingle()
        .then((r) => n = r.read<int>('n'));
    for (var i = 0; i < 20 && n == null; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    return n!;
  }

  testWidgets('Paramètres : rien ne se supprime sans confirmation, et « Annuler » remet tout', (tester) async {
    await ouvrir(tester);
    await toucher(tester, 'nav-parametres');
    for (final (onglet, bouton, table, id) in [
      ('Utilisateurs', 'retirer-$ouvrier', 'utilisateur', ouvrier),
      ('Machines', 'retirer-machine-$machine', 'machine', machine),
      ('Clients', 'retirer-client-$client', 'client', client),
    ]) {
      await toucher(tester, 'onglet-$onglet');
      await toucher(tester, bouton);
      await tester.tap(find.widgetWithText(TextButton, 'Annuler'));
      await stabiliser(tester);
      expect(await actif(tester, table, id), 1, reason: '$table : refusé au dialogue');
      await toucher(tester, bouton);
      await toucher(tester, 'confirmer-retrait');
      expect(await actif(tester, table, id), 0, reason: table);
      await tester.tap(find.widgetWithText(SnackBarAction, 'Annuler'));
      await stabiliser(tester);
      expect(await actif(tester, table, id), 1, reason: '$table : remis');
    }
    await fermer(tester, c.db);
  });

  testWidgets('Le message avec « Annuler » disparaît tout seul et ne cache pas les boutons', (tester) async {
    await ouvrir(tester);
    await toucher(tester, 'nav-parametres');
    await toucher(tester, 'onglet-Clients');
    await toucher(tester, 'retirer-client-$client');
    await toucher(tester, 'confirmer-retrait');
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    await stabiliser(tester);
    expect(find.byType(SnackBar), findsNothing);
    await fermer(tester, c.db);
  });

  testWidgets('Fenêtre minimale : aucun écran ne déborde, boutons à icône d’au moins 32 px', (tester) async {
    await tester.runAsync(() async {
      await _police('IBMPlexSans');
      await _police('IBMPlexSansArabic');
    });
    await ouvrir(tester, taille: const Size(1100, 700));
    for (final e in [
      'suivi',
      'commandes',
      'devis',
      'preparation',
      'achats',
      'stock',
      'affectation',
      'saisie',
      'sous-traitance',
      'journee',
      'controle',
      'tarification',
      'livraison',
      'archive',
      'parametres',
    ]) {
      GoRouter.of(tester.element(find.byType(Scaffold).last)).go('/app/$e');
      await stabiliser(tester);
      expect(tester.takeException(), isNull, reason: e);
      expect(tester.widget<DesktopShell>(find.byType(DesktopShell)).chemin, '/app/$e');
      for (final b in find.byType(IconButton).evaluate()) {
        final s = b.size!;
        expect(s.shortestSide, greaterThanOrEqualTo(32), reason: '$e : ${(b.widget as IconButton).tooltip}');
      }
    }
    await fermer(tester, c.db);
  });

  for (final taille in const [Size(1456, 819), Size(1100, 700), Size(1920, 1080)]) {
    testWidgets(
      'Recherche globale avec toutes les alertes affichées, fenêtre ${taille.width.toInt()}',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        await tester.runAsync(() async {
          await _police('IBMPlexSans');
          await _police('IBMPlexSansArabic');
        });
        await ouvrir(tester, taille: taille, alertes: true);
        expect(find.byKey(const Key('alertes-delai')).hitTestable(), findsOneWidget);
        // Pas assez de place pour les écrire toutes : un seul bouton ouvre leur liste.
        final liste = find.byKey(const Key('alertes-appareil'));
        final repliees = liste.evaluate().isNotEmpty;
        if (repliees) {
          await tester.tap(liste);
          await stabiliser(tester);
        }
        for (final cle in ['bandeau-licence', 'rappel-copie-externe', 'alerte-sante', 'alerte-sauvegarde']) {
          expect(find.byKey(Key(cle)).hitTestable(), findsOneWidget, reason: cle);
        }
        if (repliees) {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await stabiliser(tester);
        }
        // Rien ne touche le champ de recherche.
        final champ = tester.getRect(find.byKey(const Key('recherche')));
        for (final b in [find.byKey(const Key('alertes-delai')), if (repliees) liste]) {
          expect(champ.overlaps(tester.getRect(b)), isFalse);
        }
        expect(tester.getSize(find.byKey(const Key('recherche'))).width, greaterThanOrEqualTo(330));
        await tester.enterText(find.byKey(const Key('recherche')), 'palier');
        await stabiliser(tester);
        expect(tester.takeException(), isNull);
        final resultat = find.byWidgetPredicate((w) => w is ListTile && '${w.key}'.contains('resultat-'));
        expect(resultat.hitTestable(), findsOneWidget);
        expect(find.descendant(of: resultat, matching: find.text('SARL Atlas')), findsOneWidget);
        await tester.tap(resultat);
        await stabiliser(tester);
        expect(tester.widget<DesktopShell>(find.byType(DesktopShell)).chemin, '/app/commandes');
        await fermer(tester, c.db);
      },
    );
  }

  test('retraits annulés : PIN de l’utilisateur, ouvriers de la machine et rôle sont remis ; devis démo supprimable', () async {
    c = await Contexte.creer();
    addTearDown(c.db.close);
    final a = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc-1');
    final id = await c.creerOuvrier('Karim', pin: '1357');
    final avant = (await c.utilisateurs.detail(id))!.utilisateur;
    await c.utilisateurs.retirer(id, acteur: a);
    await c.utilisateurs.annulerRetrait(avant, acteur: a);
    final apres = (await c.utilisateurs.detail(id))!.utilisateur;
    expect((apres.actif, apres.supprime, apres.pinHash), (true, false, avant.pinHash));

    final machines = MachinesRepository(c.db, c.historique, horloge: c.horloge);
    final m = await machines.creer(
      SaisieMachine(nom: 'Tour', type: 'Tour', ouvrierIds: {id}),
      acteur: a,
    );
    Future<int> liens() async =>
        (await c.db.customSelect("SELECT COUNT(*) AS n FROM utilisateur_machine WHERE machine_id = '$m' AND supprime = 0").getSingle())
            .read<int>('n');
    expect(await liens(), 1);
    await machines.retirer(m, acteur: a);
    await machines.reactiver(m, acteur: a, ouvriers: {id});
    expect(await liens(), 1);

    final roles = RolesRepository(c.db, c.historique, horloge: c.horloge);
    final r = await roles.creer(nom: 'Magasinier', permissions: (await roles.surveillerRoles().first).last.permissions, acteur: a);
    await roles.supprimer(roleId: r, acteur: a);
    await roles.reactiver(r, acteur: a);
    expect((await roles.surveillerRoles().first).map((x) => x.role.id), contains(r));

    // Un devis de la démo, même déjà envoyé, se supprime ; un vrai devis envoyé reste.
    final devis = DevisRepository(c.db, c.historique, horloge: c.horloge);
    final client = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(const SaisieClient(societe: 'X'), acteur: a);
    final d = await devis.creer(
      clientId: client,
      lignes: const [SaisieLigneDevis(designation: 'Axe', quantite: 2, prixUnitaire: 100)],
      surServeur: true,
      acteur: a,
    );
    await devis.changerStatut(d, 'envoye', acteur: a);
    await expectLater(devis.supprimer(d, acteur: a), throwsA(isA<DevisException>()));
    await c.db.customStatement("UPDATE devis SET numero = 'DEMO-DEV-2026-0001' WHERE id = '$d'");
    await devis.supprimer(d, acteur: a);
  });
}
