import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/app.dart';
import 'package:usiflow/core/licence/licence.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/utilisateurs_repository.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/features/shell/section_page.dart';
import 'package:usiflow/providers.dart';

import '../helpers.dart';

/// Lance l'application complète sur une base en mémoire.
Future<void> lancer(
  WidgetTester tester,
  AppDatabase db, {
  required ConfigAppareil config,
  bool adminExiste = false,
  Size taille = const Size(1400, 1000),
  List<Override> extra = const [],
}) async {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        stockageConfigProvider.overrideWithValue(StockageConfigMemoire(config)),
        configInitialeProvider.overrideWithValue(config),
        adminExisteInitialProvider.overrideWithValue(adminExiste),
        hachageProvider.overrideWithValue(const Hachage.rapide()),
        serveurLocalProvider.overrideWith((ref) async => StatutServeur.demarre),
        adressesLocalesProvider.overrideWith((ref) async => ['192.168.1.10']),
        visiteGuideeAutoProvider.overrideWithValue(false),
        ...extra,
      ],
      child: const UsiFlowApp(),
    ),
  );
  await stabiliser(tester);
}

/// Laisse passer animations et requêtes (pas de pumpAndSettle : le curseur
/// clignotant d'un champ actif empêcherait de « stabiliser »).
Future<void> stabiliser(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Démonte l'application et ferme la base (évite les minuteries en attente).
Future<void> fermer(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await db.close();
}

void main() {
  testWidgets('premier démarrage PC : mode Serveur → assistant → À faire maintenant', (tester) async {
    final db = await tester.runAsync(() => baseDeTest(serveur: false));
    await lancer(tester, db!, config: const ConfigAppareil(appareilId: 'pc-1'));

    expect(find.text('Comment cet appareil sera-t-il utilisé ?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mode-serveur')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('mode-continuer')));
    await stabiliser(tester);

    expect(find.text('Premier démarrage du Serveur'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('assistant-atelier')), 'Atelier Blida');
    await tester.enterText(find.byKey(const Key('assistant-nom')), 'Adel');
    await tester.enterText(find.byKey(const Key('assistant-identifiant')), 'adel');
    await tester.enterText(find.byKey(const Key('assistant-mdp')), 'secret123');
    await tester.enterText(find.byKey(const Key('assistant-mdp2')), 'secret123');
    await tester.ensureVisible(find.byKey(const Key('assistant-creer')));
    await tester.tap(find.byKey(const Key('assistant-creer')));
    await stabiliser(tester);

    // Le responsable arrive sur son écran « que dois-je faire maintenant ».
    expect(find.text('À faire maintenant'), findsWidgets);
    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.byKey(const Key('nav-parametres')), findsOneWidget);
    // PC neuf : la carte « Bien démarrer » d'abord, les machines plus bas.
    expect(find.byKey(const Key('bien-demarrer')), findsOneWidget);
    final aucune = find.text('Aucune machine pour l’instant. Elles s’ajoutent dans Paramètres → Machines.');
    await tester.drag(find.byKey(const Key('bien-demarrer')), const Offset(0, -500));
    await stabiliser(tester);
    expect(aucune, findsOneWidget);
    await fermer(tester, db);
  });

  testWidgets('connexion PC, langue arabe en RTL, déconnexion', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    await tester.runAsync(() => c!.creerAdmin());
    await lancer(
      tester,
      c!.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );

    await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
    await tester.enterText(find.byKey(const Key('login-mdp')), 'faux');
    await tester.tap(find.byKey(const Key('login-valider')));
    await stabiliser(tester);
    expect(find.text('Identifiant ou mot de passe incorrect.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
    await tester.tap(find.byKey(const Key('login-valider')));
    await stabiliser(tester);
    expect(find.byKey(const Key('nav-parametres')), findsOneWidget);

    // Langue de l'utilisateur → arabe : interface de droite à gauche.
    await tester.tap(find.byKey(const Key('selecteur-langue')).first);
    await stabiliser(tester);
    await tester.tap(find.text('العربية').last);
    await stabiliser(tester);
    expect(find.text('ماذا أفعل الآن'), findsWidgets);
    expect(Directionality.of(tester.element(find.byKey(const Key('nav-parametres')))), TextDirection.rtl);

    await tester.tap(find.byKey(const Key('deconnexion')));
    await stabiliser(tester);
    expect(find.byKey(const Key('login-identifiant')), findsOneWidget);
    await fermer(tester, c.db);
  });

  testWidgets('licence expirée : bandeau rouge, nouvelle commande et nouveau devis bloqués', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    await tester.runAsync(() => c!.creerAdmin());
    await lancer(
      tester,
      c!.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
      extra: [etatLicenceProvider.overrideWith((ref) => Stream.value(const EtatLicence(statut: StatutLicence.expiree, joursRestants: -9)))],
    );
    await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
    await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
    await tester.tap(find.byKey(const Key('login-valider')));
    await stabiliser(tester);
    expect(find.text('Licence expirée : lecture seule'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-commandes')));
    await stabiliser(tester);
    expect(tester.widget<ButtonStyleButton>(find.byKey(const Key('nouvelle-commande'))).onPressed, isNull);
    await tester.tap(find.byKey(const Key('nav-devis')));
    await stabiliser(tester);
    expect(tester.widget<ButtonStyleButton>(find.byKey(const Key('nouveau-devis'))).onPressed, isNull);

    await tester.tap(find.byKey(const Key('bandeau-licence')));
    await stabiliser(tester);
    await tester.ensureVisible(find.byKey(const Key('onglet-Licence')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('onglet-Licence')));
    await stabiliser(tester);
    expect(find.byKey(const Key('carte-licence')), findsOneWidget);
    expect(find.text('Licence expirée : lecture seule'), findsNWidgets(2));
    await fermer(tester, c.db);
  });

  testWidgets('Paramètres : créer un ouvrier avec PIN', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    await tester.runAsync(() => c!.creerAdmin());
    await lancer(
      tester,
      c!.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
    await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
    await tester.tap(find.byKey(const Key('login-valider')));
    await stabiliser(tester);

    await tester.tap(find.byKey(const Key('nav-parametres')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('ajouter-utilisateur')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('u-nom')), 'Karim B.');
    await tester.tap(find.byKey(const Key('u-role-ouvrier')));
    await tester.enterText(find.byKey(const Key('u-pin')), '1111');
    await tester.tap(find.byKey(const Key('u-enregistrer')));
    await stabiliser(tester);

    expect(find.text('Karim B.'), findsOneWidget);
    final users = await tester.runAsync(() => UtilisateursRepository(c.db, HistoriqueRepository(c.db), c.roles).lister());
    expect(users!.map((u) => u.utilisateur.nom), contains('Karim B.'));
    await fermer(tester, c.db);
  });

  testWidgets('Paramètres : machine avec ses ouvriers, visible dans la fiche de l’ouvrier', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    await tester.runAsync(() => c!.creerAdmin());
    final karim = await tester.runAsync(() => c!.creerOuvrier('Karim B.'));
    await lancer(
      tester,
      c!.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
    await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
    await tester.tap(find.byKey(const Key('login-valider')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('nav-parametres')));
    await stabiliser(tester);

    await tester.tap(find.byKey(const Key('onglet-Machines')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('ajouter-machine')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('m-nom')), 'Tour CN 1');
    await tester.enterText(find.byKey(const Key('m-type')), 'Tour CN');
    await tester.enterText(find.byKey(const Key('m-cn')), 'Fanuc 0i-TF');
    await tester.enterText(find.byKey(const Key('m-taux')), '1500');
    await tester.tap(find.byKey(Key('m-ouvrier-$karim')));
    await tester.tap(find.byKey(const Key('m-enregistrer')));
    await stabiliser(tester);

    expect(find.text('Tour CN 1'), findsOneWidget);
    expect(find.text('Karim B.'), findsOneWidget, reason: 'ouvrier habilité affiché sur la machine');
    expect(find.text('En service'), findsOneWidget);

    // Dans Utilisateurs, la machine apparaît sur la ligne de Karim.
    await tester.tap(find.byKey(const Key('onglet-Utilisateurs')));
    await stabiliser(tester);
    expect(find.text('Tour CN 1'), findsOneWidget);
    await fermer(tester, c.db);
  });

  testWidgets('Paramètres : client avec contact, puis Étapes et Motifs', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    await tester.runAsync(() => c!.creerAdmin());
    await lancer(
      tester,
      c!.db,
      config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
      adminExiste: true,
    );
    await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
    await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
    await tester.tap(find.byKey(const Key('login-valider')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('nav-parametres')));
    await stabiliser(tester);

    await tester.tap(find.byKey(const Key('onglet-Clients')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('ajouter-client')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('c-societe')), 'SARL Méca Blida');
    await tester.tap(find.byKey(const Key('c-ajouter-contact')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('c-contact-nom-0')), 'M. Benali');
    await tester.tap(find.byKey(const Key('c-enregistrer')));
    await stabiliser(tester);
    expect(find.text('SARL Méca Blida'), findsOneWidget);
    expect(find.text('M. Benali'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onglet-Étapes')));
    await stabiliser(tester);
    expect(find.byKey(const Key('etape-commande')), findsOneWidget);
    expect(find.byKey(const Key('etape-fabrication')), findsOneWidget);

    await tester.tap(find.byKey(const Key('onglet-Motifs')));
    await stabiliser(tester);
    expect(find.text('Panne'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('nouveau-motif')), 'Changement d’outil');
    await tester.tap(find.byKey(const Key('ajouter-motif')));
    await stabiliser(tester);
    expect(find.text('Changement d’outil'), findsOneWidget);
    await fermer(tester, c.db);
  });

  testWidgets('téléphone : carte du nom puis PIN → Pièce suivante', (tester) async {
    final c = await tester.runAsync(Contexte.creer);
    final id = await tester.runAsync(() => c!.creerOuvrier('Sofiane H.', pin: '2468'));
    await lancer(
      tester,
      c!.db,
      config: const ConfigAppareil(appareilId: 'tel-1', mode: ModeAppareil.telephone, hoteServeur: '127.0.0.1', portServeur: 1, jeton: 'j'),
      taille: const Size(390, 844),
    );
    expect(find.text('Qui êtes-vous ?'), findsOneWidget);
    await tester.tap(find.byKey(Key('carte-$id')));
    await stabiliser(tester);
    for (final ch in '2468'.split('')) {
      await tester.tap(find.byKey(Key('pin-$ch')));
      await tester.pump();
    }
    await stabiliser(tester);
    expect(find.text('PIÈCE SUIVANTE'), findsOneWidget);
    expect(find.text('Sofiane H.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('changer-utilisateur')));
    await stabiliser(tester);
    expect(find.text('Qui êtes-vous ?'), findsOneWidget);
    expect(find.text('Dernier'), findsOneWidget);
    await fermer(tester, c.db);
  });
}
