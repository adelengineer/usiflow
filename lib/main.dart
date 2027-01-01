import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/diagnostic/journal_erreurs.dart';
import 'core/sauvegarde/sauvegarde_service.dart';
import 'data/db/database.dart';
import 'domain/services/demo_service.dart';
import 'data/repositories/historique_repository.dart';
import 'data/repositories/roles_repository.dart';
import 'data/repositories/utilisateurs_repository.dart';
import 'device/config_appareil.dart';
import 'device/fenetre.dart';
import 'features/assistance/assistance_providers.dart';
import 'features/assistance/ecran_secours.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // J3 — toute écriture refusée faute de place allume le bandeau « disque plein ».
  final surErreurFlutter = FlutterError.onError;
  FlutterError.onError = (d) {
    signalerSiDisquePlein(d.exception);
    journalErreurs.noter('ecran', d.exception, d.stack);
    surErreurFlutter?.call(d);
  };
  PlatformDispatcher.instance.onError = (e, pile) {
    signalerSiDisquePlein(e);
    journalErreurs.noter('application', e, pile);
    return false;
  };
  // Usage algérien : chiffres latins (0-9) aussi dans les dates en arabe.
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
  await preparerFenetre();

  final stockage = StockageConfigPreferences();
  var config = await stockage.charger();
  // Un appareil Android est toujours un téléphone/tablette d'atelier.
  if (config.mode == null && Platform.isAndroid) {
    config = config.copyWith(mode: ModeAppareil.telephone);
    await stockage.enregistrer(config);
  }

  // Base SQLite dans le dossier de l'application (pas dans « Documents »).
  final donnees = await getApplicationSupportDirectory();
  journalErreurs.ouvrir(donnees);
  final fichierBase = File('${donnees.path}${Platform.pathSeparator}${AppConfig.nomBaseDeDonnees}.sqlite');
  // Restauration demandée dans Paramètres → Sauvegarde : faite AVANT d'ouvrir la base.
  final dossierRestaure = await SauvegardeService.appliquerRestaurationEnAttente(fichierBase);
  final db = AppDatabase(
    driftDatabase(
      name: AppConfig.nomBaseDeDonnees,
      native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
    ),
    // Clés étrangères vérifiées sur le Serveur ; les clients appliquent ce que le Serveur envoie.
    clesEtrangeres: config.mode == null || config.mode == ModeAppareil.serveur,
  );

  final bool adminExiste;
  try {
    // Première lecture : c'est ici qu'une base endommagée se voit (en-tête, mise à niveau).
    await db.customSelect('SELECT COUNT(*) FROM sqlite_master').getSingle();
    if (dossierRestaure != null) {
      // Jamais de numéro réutilisé : les séquences remontent au niveau de la copie de protection.
      await SauvegardeService(db, dossier: dossierRestaure).appliquerProtection();
      // R1 — nouvelle époque : les appareils rendent au Serveur ce qu'il a perdu.
      await db.nouvelleEpoque(DateTime.now());
    }
    final historique = HistoriqueRepository(db);
    adminExiste =
        config.mode == ModeAppareil.serveur &&
        await UtilisateursRepository(db, historique, RolesRepository(db, historique)).existeAdministrateur();
    if (config.mode == ModeAppareil.serveur) {
      try {
        await DemoService(db).reparerComptes();
      } on Object catch (e, pile) {
        journalErreurs.noter('comptes de démo', e, pile); // jamais bloquant
      }
    }
  } on Object catch (e, pile) {
    signalerSiDisquePlein(e);
    journalErreurs.noter('ouverture', e, pile);
    runApp(EcranSecours(erreur: e, config: config, db: db, donnees: donnees));
    return;
  }

  runApp(
    ProviderScope(
      observers: const [ObservateurErreurs()],
      overrides: [
        databaseProvider.overrideWithValue(db),
        stockageConfigProvider.overrideWithValue(stockage),
        configInitialeProvider.overrideWithValue(config),
        adminExisteInitialProvider.overrideWithValue(adminExiste),
        dossierDonneesProvider.overrideWithValue(donnees),
      ],
      child: const UsiFlowApp(),
    ),
  );
}
