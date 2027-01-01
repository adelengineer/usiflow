import 'dart:io';
import 'dart:isolate';

import 'package:sqlite3/sqlite3.dart' as sql;

import '../config/app_config.dart';
import 'espace_disque.dart';

enum NiveauSante { bon, attention, danger }

/// Erreur SQLite « base endommagée » (SQLITE_CORRUPT = 11, SQLITE_NOTADB = 26), même
/// transmise en texte par l'isolate de la base.
bool estBaseEndommagee(Object e) {
  bool grave(int code) => (code & 0xff) == 11 || (code & 0xff) == 26;
  if (e is sql.SqliteException) return grave(e.extendedResultCode);
  final m = RegExp(r'SqliteException\((\d+)\)').firstMatch('$e');
  return m != null && grave(int.parse(m.group(1)!));
}

/// Résultat du contrôle de santé fait au démarrage.
class ResultatSante {
  const ResultatSante({required this.faitLe, this.baseIntacte, this.tailleBase = 0, this.libreDonnees, this.libreSauvegardes});
  final DateTime faitLe;

  /// null : contrôle impossible pour l'instant (base occupée…), ce n'est pas une panne.
  final bool? baseIntacte;

  /// Octets.
  final int tailleBase;
  final int? libreDonnees;

  /// Disque des sauvegardes (null : pas de sauvegarde sur cet appareil, ou disque absent).
  final int? libreSauvegardes;

  /// Le plus petit des deux disques.
  int? get libreMinimum => switch ((libreDonnees, libreSauvegardes)) {
    (final a?, final b?) => a < b ? a : b,
    (final a, final b) => a ?? b,
  };

  NiveauSante get niveauBase => baseIntacte == false ? NiveauSante.danger : NiveauSante.bon;

  NiveauSante get niveauEspace {
    final l = libreMinimum;
    if (l == null) return NiveauSante.bon;
    if (l < AppConfig.espaceDisqueDanger) return NiveauSante.danger;
    // Une sauvegarde écrit une copie entière de la base avant de supprimer les anciennes.
    final s = libreSauvegardes;
    if (s != null && s < tailleBase * 2) return NiveauSante.danger;
    return l < AppConfig.espaceDisqueAttention ? NiveauSante.attention : NiveauSante.bon;
  }

  NiveauSante get niveau => NiveauSante.values[niveauBase.index > niveauEspace.index ? niveauBase.index : niveauEspace.index];
}

/// Contrôle de santé : intégrité de la base et place libre. Lecture seule, dans un autre
/// isolate : l'écran reste utilisable pendant le contrôle.
Future<ResultatSante> controlerSante({
  required File base,
  required DateTime maintenant,
  Directory? dossierSauvegardes,
  Future<int?> Function(String dossier) espace = espaceLibre,
}) async => ResultatSante(
  faitLe: maintenant,
  baseIntacte: await verifierBaseOuverte(base.path),
  tailleBase: base.existsSync() ? base.lengthSync() : 0,
  libreDonnees: await espace(base.parent.path),
  libreSauvegardes: dossierSauvegardes == null ? null : await espace(dossierSauvegardes.path),
);

/// `PRAGMA quick_check` sur la base EN COURS D'UTILISATION. Elle n'est lue qu'à travers
/// SQLite : ouvrir puis fermer le fichier directement ferait perdre les verrous POSIX de
/// l'application (Android), ce qui peut justement endommager la base.
Future<bool?> verifierBaseOuverte(String chemin) => Isolate.run(() {
  sql.Database? d;
  try {
    d = sql.sqlite3.open(chemin, mode: sql.OpenMode.readOnly);
    d.execute('PRAGMA busy_timeout = 5000');
    final r = d.select('PRAGMA quick_check(1)');
    return r.length == 1 && r.first.values.first == 'ok';
  } on Object catch (e) {
    return estBaseEndommagee(e) ? false : null;
  } finally {
    d?.close();
  }
});
