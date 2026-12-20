import 'dart:io';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:sqlite3/sqlite3.dart' as sql;

/// Erreur qui sait si elle vient d'un disque plein.
abstract interface class EchecDisquePlein {
  bool get disquePlein;
}

/// J3 — levé à vrai dès qu'une écriture échoue faute de place (base, sauvegarde, photo) :
/// l'application affiche alors un bandeau rouge « disque plein » jusqu'au prochain succès.
final disquePleinSignale = ValueNotifier<bool>(false);

/// Note l'erreur si c'est un disque plein ; renvoie true dans ce cas.
bool signalerSiDisquePlein(Object? e) {
  final plein = estDisquePlein(e);
  if (plein) disquePleinSignale.value = true;
  return plein;
}

/// J3 — l'erreur vient-elle d'un disque plein ? (SQLite SQLITE_FULL = 13, Linux/Android
/// ENOSPC = 28, Windows ERROR_DISK_FULL = 112 / ERROR_HANDLE_DISK_FULL = 39).
bool estDisquePlein(Object? e) {
  if (e == null) return false;
  if (e is EchecDisquePlein) return e.disquePlein;
  if (e is sql.SqliteException && (e.extendedResultCode & 0xff) == 13) return true;
  if (e is FileSystemException && const {28, 39, 112}.contains(e.osError?.errorCode)) return true;
  final t = '$e'.toLowerCase();
  return t.contains('database or disk is full') || t.contains('no space left') || t.contains('disk is full') || t.contains('(code 13)');
}

