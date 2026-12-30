import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/core/diagnostic/controle_sante.dart';
import 'package:usiflow/core/diagnostic/rapport_erreur.dart';
import 'package:usiflow/core/sauvegarde/sauvegarde_service.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/features/assistance/assistance_providers.dart';
import 'package:usiflow/features/assistance/ecran_secours.dart';
import 'package:usiflow/features/assistance/rapport_dialog.dart';
import 'package:usiflow/l10n/l10n.dart';

import '../helpers.dart';
import 'app_test.dart' show fermer, lancer, stabiliser;

const _go = 1024 * 1024 * 1024;

class _Sante extends SanteNotifier {
  _Sante(this.r);
  final ResultatSante r;
  @override
  Future<ResultatSante?> build() async => r;
}

Future<Contexte> _ouvrir(WidgetTester tester, ResultatSante r) async {
  final c = await tester.runAsync(Contexte.creer);
  await tester.runAsync(() => c!.creerAdmin());
  await lancer(
    tester,
    c!.db,
    config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
    adminExiste: true,
    extra: [santeProvider.overrideWith(() => _Sante(r))],
  );
  return c;
}

Future<void> _connecter(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('login-identifiant')), 'admin');
  await tester.enterText(find.byKey(const Key('login-mdp')), 'secret123');
  await tester.tap(find.byKey(const Key('login-valider')));
  await stabiliser(tester);
}

void main() {
  testWidgets('tout va bien : aucune alerte ; carte de santé dans Paramètres', (tester) async {
    final c = await _ouvrir(tester, ResultatSante(faitLe: DateTime(2026), baseIntacte: true, tailleBase: 3 << 20, libreDonnees: 50 * _go));
    await _connecter(tester);
    expect(find.byKey(const Key('alerte-sante')), findsNothing);
    await tester.tap(find.byKey(const Key('nav-parametres')));
    await stabiliser(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('onglet-Santé et assistance')), 100, scrollable: find.byType(Scrollable).at(1));
    await tester.tap(find.byKey(const Key('onglet-Santé et assistance')));
    await stabiliser(tester);
    expect(find.byKey(const Key('sante-base-bon')), findsOneWidget);
    expect(find.byKey(const Key('sante-espace-bon')), findsOneWidget);
    expect(find.byKey(const Key('rapport-erreur')), findsOneWidget);
    await fermer(tester, c.db);
  });

  testWidgets('base endommagée : fenêtre une seule fois, puis alerte rouge qui reste', (tester) async {
    final c = await _ouvrir(tester, ResultatSante(faitLe: DateTime(2026), baseIntacte: false, libreDonnees: 50 * _go));
    await _connecter(tester);
    expect(find.byKey(const Key('sante-dialogue')), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await stabiliser(tester);
    expect(find.byKey(const Key('sante-dialogue')), findsNothing);
    expect(find.byKey(const Key('alerte-sante')), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-parametres')));
    await stabiliser(tester);
    expect(find.byKey(const Key('sante-dialogue')), findsNothing);
    await tester.tap(find.byKey(const Key('alerte-sante')));
    await stabiliser(tester);
    expect(find.byKey(const Key('sante-dialogue')), findsOneWidget);
    await fermer(tester, c.db);
  });

  testWidgets('disque presque plein : alerte sans fenêtre ; rapport possible avant la connexion', (tester) async {
    final c = await _ouvrir(tester, ResultatSante(faitLe: DateTime(2026), baseIntacte: true, libreDonnees: _go));
    await tester.ensureVisible(find.byKey(const Key('rapport-erreur')));
    await tester.tap(find.byKey(const Key('rapport-erreur')));
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('rapport-description')), 'écran figé');
    await tester.tap(find.byKey(const Key('rapport-voir')));
    await stabiliser(tester);
    final texte = tester.widget<SelectableText>(find.byKey(const Key('rapport-apercu'))).data!;
    expect(texte, contains('écran figé'));
    expect(texte, contains('utilisateur : 1'));
    expect(texte, isNot(contains('Adel')));
    await tester.tap(find.text('Fermer'));
    await stabiliser(tester);
    await _connecter(tester);
    expect(find.byKey(const Key('alerte-sante')), findsOneWidget);
    expect(find.byKey(const Key('sante-dialogue')), findsNothing);
    await fermer(tester, c.db);
  });

  testWidgets('fichier créé : nom affiché ; échec affiché sans perdre le texte', (tester) async {
    var echouer = true;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        supportedLocales: languesSupportees,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: RapportDialog(
            generer: (d) async => RapportErreur('UF-1', d),
            ecrire: (r) async => echouer ? throw const FileSystemException('refusé') : File('/x/${r.nomFichier}'),
          ),
        ),
      ),
    );
    await stabiliser(tester);
    await tester.enterText(find.byKey(const Key('rapport-description')), 'abc');
    await tester.tap(find.byKey(const Key('rapport-creer')));
    await stabiliser(tester);
    expect(find.textContaining('refusé'), findsOneWidget);
    expect(find.text('abc'), findsOneWidget);
    echouer = false;
    await tester.tap(find.byKey(const Key('rapport-creer')));
    await stabiliser(tester);
    expect(find.byKey(const Key('rapport-pret')), findsOneWidget);
    expect(find.textContaining('UsiFlow-rapport-UF-1.txt'), findsOneWidget);
  });

  testWidgets('base illisible au démarrage : écran de secours → copie choisie → restaurée au démarrage suivant', (tester) async {
    late Directory donnees;
    late File base;
    late AppDatabase casse;
    late Object erreur;
    await tester.runAsync(() async {
      donnees = await Directory.systemTemp.createTemp('usiflow_secours');
      base = fichierBaseDans(donnees);
      final db = AppDatabase(NativeDatabase(base));
      await db.activerModeServeur();
      final ailleurs = Directory('${donnees.path}/Ailleurs');
      await SauvegardeService(db, dossier: ailleurs).sauvegarder();
      await db.close();
      File('${donnees.path}/$fichierDossierSauvegarde').writeAsStringSync(ailleurs.path);
      base.writeAsStringSync('disque abîmé ' * 500);
      casse = AppDatabase(NativeDatabase(base));
      try {
        await casse.customSelect('SELECT COUNT(*) FROM sqlite_master').getSingle();
        fail('la base devait être illisible');
      } on Exception catch (e) {
        erreur = e;
      }
    });
    addTearDown(() => donnees.deleteSync(recursive: true));
    expect(estBaseEndommagee(erreur), isTrue);

    Future<void> attendre() async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.pumpWidget(
      EcranSecours(
        erreur: erreur,
        config: const ConfigAppareil(appareilId: 'pc-1', mode: ModeAppareil.serveur),
        db: casse,
        donnees: donnees,
      ),
    );
    await attendre();
    expect(find.byKey(const Key('secours-copie-0')), findsOneWidget);
    await tester.tap(find.text('Restaurer').first);
    await attendre();
    await tester.tap(find.byKey(const Key('secours-confirmer')));
    await attendre();
    expect(find.byKey(const Key('secours-pret')), findsOneWidget);

    await tester.runAsync(() async {
      await casse.close();
      expect(await SauvegardeService.appliquerRestaurationEnAttente(base), isNotNull);
      expect(await verifierBaseOuverte(base.path), isTrue);
    });
  });
}
