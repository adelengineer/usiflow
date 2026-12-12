import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'data/db/database.dart';
import 'data/repositories/historique_repository.dart';
import 'data/repositories/roles_repository.dart';
import 'data/repositories/utilisateurs_repository.dart';
import 'device/config_appareil.dart';
import 'device/fenetre.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await preparerFenetre();

  final stockage = StockageConfigPreferences();
  var config = await stockage.charger();
  // Un appareil Android est toujours un téléphone/tablette d'atelier.
  if (config.mode == null && Platform.isAndroid) {
    config = config.copyWith(mode: ModeAppareil.telephone);
    await stockage.enregistrer(config);
  }

  // Base SQLite dans le dossier de l'application (pas dans « Documents »).
  final db = AppDatabase(
    driftDatabase(
      name: AppConfig.nomBaseDeDonnees,
      native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
    ),
    // Clés étrangères vérifiées sur le Serveur ; les clients appliquent ce que le Serveur envoie.
    clesEtrangeres: config.mode == null || config.mode == ModeAppareil.serveur,
  );

  final historique = HistoriqueRepository(db);
  final adminExiste = config.mode == ModeAppareil.serveur &&
      await UtilisateursRepository(db, historique, RolesRepository(db, historique)).existeAdministrateur();

  runApp(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      stockageConfigProvider.overrideWithValue(stockage),
      configInitialeProvider.overrideWithValue(config),
      adminExisteInitialProvider.overrideWithValue(adminExiste),
    ],
    child: const UsiFlowApp(),
  ));
}
