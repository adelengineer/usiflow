import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/features/impression/modele_impression.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, lancer, stabiliser;

Future<void> _voir(WidgetTester tester, String cle) async {
  await tester.scrollUntilVisible(
    find.byKey(Key(cle)),
    150,
    scrollable: find.descendant(of: find.byKey(const Key('impression-formulaire')), matching: find.byType(Scrollable)).first,
  );
  await stabiliser(tester);
}

void main() {
  testWidgets('Paramètres → Impression : titre, colonne masquée, couleur, enregistrés pour le devis', (tester) async {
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
    await tester.ensureVisible(find.byKey(const Key('onglet-Impression')));
    await stabiliser(tester);
    await tester.tap(find.byKey(const Key('onglet-Impression')));
    await stabiliser(tester);

    for (var i = 0; i < 20 && find.byKey(const Key('impression-apercu')).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('impression-apercu')), findsOneWidget);
    expect(
      tester.widget<ButtonStyleButton>(find.byKey(const Key('impression-enregistrer'))).onPressed,
      isNull,
      reason: 'rien à enregistrer',
    );

    await tester.tap(find.byKey(const Key('impression-doc-devis')));
    await stabiliser(tester);
    await _voir(tester, 'impression-couleur-15803D');
    await tester.tap(find.byKey(const Key('impression-couleur-15803D')));
    await stabiliser(tester);
    await _voir(tester, 'impression-titre');
    await tester.enterText(find.byKey(const Key('impression-titre')), 'OFFRE DE PRIX');
    await _voir(tester, 'impression-colonne-reference');
    await tester.tap(find.byKey(const Key('impression-colonne-reference')));
    await stabiliser(tester);
    // Désignation est obligatoire : sa case est désactivée.
    expect(tester.widget<Checkbox>(find.byKey(const Key('impression-colonne-designation'))).onChanged, isNull);
    expect(find.text('Modifications non enregistrées'), findsOneWidget);

    await tester.tap(find.byKey(const Key('impression-enregistrer')));
    await stabiliser(tester);
    expect(find.text('Modifications non enregistrées'), findsNothing);

    ModeleImpression? lu;
    var fini = false;
    ModelesImpressionRepository(ParametresRepository(c.db)).lire(TypeDocument.devis).then((m) {
      lu = m;
      fini = true;
    });
    for (var i = 0; i < 100 && !fini; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(lu!.titreEffectif, 'OFFRE DE PRIX');
    expect(lu!.couleur, 0xFF15803D);
    expect([for (final x in lu!.colonnesVisibles) x.id], ['designation', 'quantite', 'prixUnitaire', 'montant']);
    await fermer(tester, c.db);
  });
}
