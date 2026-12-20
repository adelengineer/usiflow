import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:usiflow/device/config_appareil.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, lancer, stabiliser;

void main() {
  testWidgets('Menu en groupes, cloche, menu replié + disposition enregistrée par utilisateur puis réinitialisée', (tester) async {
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

    // Groupes dans l'ordre du parcours ; Devis avant Commandes, Achats avant Affectation.
    for (final g in ['general', 'bureau', 'preparation', 'production', 'cloture']) {
      expect(find.byKey(Key('groupe-$g')), findsOneWidget);
    }
    double y(String k) => tester.getTopLeft(find.byKey(Key(k))).dy;
    expect(y('nav-devis'), lessThan(y('nav-commandes')));
    await tester.scrollUntilVisible(
      find.byKey(const Key('nav-affectation')),
      100,
      scrollable: find.descendant(of: find.byKey(const Key('menu-lateral')), matching: find.byType(Scrollable)).first,
    );
    expect(y('nav-achats'), lessThan(y('nav-affectation')));
    // Notifications = cloche en haut, Paramètres fixé en bas.
    expect(find.byKey(const Key('nav-notifications')), findsOneWidget);
    expect(find.byKey(const Key('nav-parametres')), findsOneWidget);

    // Replier le menu : les libellés disparaissent, les icônes restent.
    expect(find.byKey(const Key('groupe-bureau')), findsOneWidget);
    await tester.tap(find.byKey(const Key('replier-menu')));
    await stabiliser(tester);
    expect(find.byKey(const Key('groupe-bureau')), findsNothing);
    expect(find.byKey(const Key('nav-suivi')), findsOneWidget);

    // Suivi : masquer une colonne du Kanban.
    await tester.tap(find.byKey(const Key('nav-suivi')));
    await stabiliser(tester);

    String? lue;
    var fini = false;
    Future<void> lire(String cle) async {
      fini = false;
      (c.db.select(c.db.preferencesUtilisateur)..where((x) => x.cle.equals(cle) & x.supprime.equals(false))).getSingleOrNull().then((v) {
        lue = v?.valeur;
        fini = true;
      });
      for (var i = 0; i < 100 && !fini; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    await lire('disp.menu.replie');
    expect(lue, 'true', reason: 'enregistré pour cet utilisateur');

    // Réinitialiser la disposition : le menu revient déplié et la préférence est effacée.
    await tester.tap(find.byKey(const Key('menu-disposition')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('disposition-reinitialiser')));
    await stabiliser(tester);
    expect(find.byKey(const Key('groupe-bureau')), findsOneWidget);
    await lire('disp.menu.replie');
    expect(lue, isNull);
    await fermer(tester, c.db);
  });
}
