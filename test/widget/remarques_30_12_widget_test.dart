import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/utilisateurs_repository.dart';
import 'package:usiflow/domain/services/demo_service.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, lancer, stabiliser;

/// Remarques d'Adel du 30/12/2026, sur PC (marges de Windows).
void main() {
  final windows = TargetPlatformVariant.only(TargetPlatform.windows);
  const pc = ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur);
  const ecran = Size(1456, 819);

  Future<void> toucher(WidgetTester tester, String cle) async {
    await tester.tap(find.byKey(Key(cle)));
    await stabiliser(tester);
  }

  /// La liste des comptes est fermée au départ.
  Future<void> ouvrirDemo(WidgetTester tester, String identifiant) async {
    expect(find.byKey(Key('demo-compte-$identifiant')), findsNothing);
    await toucher(tester, 'login-liste');
    final ligne = find.byKey(Key('demo-compte-$identifiant'));
    await tester.scrollUntilVisible(
      ligne,
      80,
      scrollable: find.descendant(of: find.byKey(const Key('login-liste-comptes')), matching: find.byType(Scrollable)).last,
    );
    await tester.ensureVisible(ligne);
    await tester.pump();
    await toucher(tester, 'demo-compte-$identifiant');
  }

  Future<void> admin(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
    await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
    await toucher(tester, 'login-valider');
  }

  testWidgets('Démo : passer d’un compte à l’autre d’un clic', (tester) async {
    final c = (await tester.runAsync(Contexte.creer))!;
    await tester.runAsync(() async {
      await c.creerAdmin();
      await DemoService(c.db, hachage: const Hachage.rapide()).charger();
    });
    await lancer(tester, c.db, config: pc, adminExiste: true, taille: ecran);
    for (final x in DemoService.comptesBureau) {
      await ouvrirDemo(tester, x.identifiant);
      expect(find.byKey(const Key('login-valider')), findsNothing, reason: '${x.identifiant} est entré');
      expect(find.byKey(const Key('nav-parametres')), x.role == 'responsable' ? findsOneWidget : findsNothing);
      await toucher(tester, 'deconnexion');
      if (find.byKey(const Key('login-valider')).evaluate().isEmpty) {
        fail('déconnexion attendue');
      }
    }
    expect(tester.takeException(), isNull);
    // Fermeture hors du temps simulé : la démo a été chargée dans la zone réelle.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => c.db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));
  }, variant: windows);

  testWidgets('Connexion : liste fermée, noms ajoutés par le responsable, puis mot de passe', (tester) async {
    final c = (await tester.runAsync(Contexte.creer))!;
    final id = (await tester.runAsync(() async {
      await c.creerAdmin();
      await c.creerOuvrier('Omar'); // téléphone seulement : pas de connexion PC
      return c.utilisateurs.creer(
        SaisieUtilisateur(
          nom: 'Nadia B',
          identifiant: 'nadia',
          motDePasse: 'secret456',
          fonction: 'Méthodes',
          roleIds: {await c.roleId('ingenieur')},
        ),
        acteur: Acteur.systeme,
      );
    }))!;
    await lancer(tester, c.db, config: pc, adminExiste: true, taille: ecran);
    expect(find.text('Nadia B'), findsNothing);
    await toucher(tester, 'login-liste');
    expect(find.text('Nadia B'), findsOneWidget);
    expect(find.text('Omar'), findsNothing);
    await toucher(tester, 'login-compte-$id');
    expect(find.byKey(const Key('login-liste-comptes')), findsNothing);
    expect(find.text('nadia'), findsOneWidget);
    tester.testTextInput.enterText('secret456'); // le curseur est déjà dans le mot de passe
    await tester.pump();
    await toucher(tester, 'login-valider');
    expect(find.byKey(const Key('login-valider')), findsNothing);
    expect(tester.takeException(), isNull);
    await fermer(tester, c.db);
  }, variant: windows);

  testWidgets('sans « Voir le nom des clients » : aucun nom, aucune commande à créer (14, 15)', (tester) async {
    final c = (await tester.runAsync(Contexte.creer))!;
    await tester.runAsync(() async {
      await c.creerAdmin();
      await DemoService(c.db, hachage: const Hachage.rapide()).charger();
    });
    await lancer(tester, c.db, config: pc, adminExiste: true, taille: ecran);
    final client = find.textContaining('Méca Blida');
    await ouvrirDemo(tester, 'demo.methodes'); // Ingénieur : voit les noms, ne crée pas de commande
    expect(find.byKey(const Key('barre-nouvelle-commande')), findsNothing);
    await toucher(tester, 'nav-suivi');
    expect(client, findsWidgets);
    await toucher(tester, 'deconnexion');
    await ouvrirDemo(tester, 'demo.achats'); // Achats : le rôle n'a pas ce droit
    for (final page in ['nav-suivi', 'nav-achats']) {
      if (find.byKey(Key(page)).evaluate().isEmpty) continue;
      await toucher(tester, page);
      expect(client, findsNothing, reason: page);
      expect(find.textContaining('•••'), findsWidgets, reason: page);
      expect(find.byKey(const Key('filtre-client')), findsNothing, reason: page);
    }
    await tester.enterText(find.byKey(const Key('recherche')), 'blida');
    await stabiliser(tester);
    expect(find.byWidgetPredicate((w) => '${w.key}'.contains('resultat-')), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => c.db.close().timeout(const Duration(seconds: 5), onTimeout: () {}));
  }, variant: windows);

  testWidgets('PC neuf : « Bien démarrer » guide, puis disparaît', (tester) async {
    final c = (await tester.runAsync(Contexte.creer))!;
    await tester.runAsync(c.creerAdmin);
    await lancer(tester, c.db, config: pc, adminExiste: true, taille: ecran);
    await admin(tester);
    expect(find.byKey(const Key('bien-demarrer')), findsOneWidget);
    expect(find.textContaining('0 sur 5'), findsOneWidget);
    await toucher(tester, 'bien-demarrer-machines');
    expect(find.byKey(const Key('ajouter-machine')), findsOneWidget);
    await toucher(tester, 'nav-a-faire');
    await toucher(tester, 'bien-demarrer-demo');
    expect(find.byKey(const Key('carte-demo')), findsOneWidget);
    await toucher(tester, 'nav-a-faire');
    await toucher(tester, 'bien-demarrer-masquer');
    expect(find.byKey(const Key('bien-demarrer')), findsNothing);
    expect(tester.takeException(), isNull);
    await fermer(tester, c.db);
  }, variant: windows);

  testWidgets('une vraie commande existe : la démo n’est plus proposée ; terminée ou annulée : elle revient', (tester) async {
    final c = (await tester.runAsync(Contexte.creer))!;
    await tester.runAsync(() async {
      await c.creerAdmin();
      await c.db.into(c.db.clients).insert(ClientsCompanion.insert(id: const Value('cl'), societe: 'Atlas', societeNormalisee: 'atlas'));
      await c.db
          .into(c.db.commandes)
          .insert(
            CommandesCompanion.insert(
              id: const Value('A'),
              numero: const Value('CMD-A'),
              clientId: 'cl',
              dateCommande: DateTime.now().toUtc(),
              delai: DateTime.now().toUtc(),
            ),
          );
      await c.db
          .into(c.db.pieces)
          .insert(PiecesCompanion.insert(id: const Value('p'), commandeId: 'A', ligne: 1, designation: 'Axe', quantite: 1));
    });
    await lancer(tester, c.db, config: pc, adminExiste: true, taille: ecran);
    await admin(tester);
    expect(find.byKey(const Key('bien-demarrer')), findsOneWidget);
    expect(find.byKey(const Key('bien-demarrer-demo')), findsNothing);
    await toucher(tester, 'bien-demarrer-entreprise');
    expect(find.byKey(const Key('carte-demo')), findsNothing);
    // On dit pourquoi, au lieu de faire disparaître le bouton.
    expect(find.byKey(const Key('demo-masquee')), findsOneWidget);
    unawaited(c.db.customUpdate("UPDATE piece SET statut = 'archivee'", updates: {c.db.pieces}));
    await stabiliser(tester);
    expect(find.byKey(const Key('demo-charger')), findsOneWidget, reason: 'terminée');
    unawaited(c.db.customUpdate("UPDATE piece SET statut = 'active'", updates: {c.db.pieces}));
    await stabiliser(tester);
    expect(find.byKey(const Key('demo-charger')), findsNothing);
    unawaited(c.db.customUpdate("UPDATE commande SET statut = 'annulee'", updates: {c.db.commandes}));
    await stabiliser(tester);
    expect(find.byKey(const Key('demo-charger')), findsOneWidget, reason: 'annulée');
    expect(tester.takeException(), isNull);
    await fermer(tester, c.db);
  }, variant: windows);

  testWidgets('Commandes : en cours par défaut, terminées, recherche par mois', (tester) async {
    final c = (await tester.runAsync(Contexte.creer))!;
    await tester.runAsync(() async {
      await c.creerAdmin();
      final db = c.db;
      await db.into(db.clients).insert(ClientsCompanion.insert(id: const Value('cl'), societe: 'Atlas', societeNormalisee: 'atlas'));
      for (final (id, statut, date) in [('A', 'archivee', DateTime.now()), ('B', 'active', DateTime(2020, 5, 5))]) {
        await db
            .into(db.commandes)
            .insert(
              CommandesCompanion.insert(
                id: Value(id),
                numero: Value('CMD-$id'),
                clientId: 'cl',
                dateCommande: date.toUtc(),
                delai: date.toUtc(),
              ),
            );
        await db
            .into(db.pieces)
            .insert(
              PiecesCompanion.insert(
                numero: Value('CMD-$id-01'),
                commandeId: id,
                ligne: 1,
                designation: 'Axe',
                quantite: 1,
                etapeActuelle: Value(statut == 'active' ? 'fabrication' : 'archive'),
                statut: Value(statut),
              ),
            );
      }
    });
    await lancer(tester, c.db, config: pc, adminExiste: true, taille: ecran);
    await admin(tester);
    await toucher(tester, 'nav-commandes');
    expect(find.text('CMD-B'), findsOneWidget);
    expect(find.text('CMD-A'), findsNothing);
    expect(find.byKey(const Key('barre-nouvelle-commande')), findsNothing, reason: 'un seul bouton Nouvelle commande');
    // Ce mois-ci : rien en cours ; « Chercher dans toutes les commandes » la trouve.
    await toucher(tester, 'filtre-periode');
    await toucher(tester, 'periode-mois-${DateTime.now().month}');
    expect(find.text('CMD-B'), findsNothing);
    await toucher(tester, 'commandes-chercher-partout');
    expect(find.text('CMD-A'), findsOneWidget);
    expect(find.text('CMD-B'), findsNothing);
    expect(tester.takeException(), isNull);
    await fermer(tester, c.db);
  }, variant: windows);
}
