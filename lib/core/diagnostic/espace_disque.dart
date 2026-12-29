import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// Octets libres sur le disque qui contient [dossier] (null : inconnu, ou disque absent).
Future<int?> espaceLibre(String dossier) async {
  try {
    // Le dossier peut ne pas exister encore : on remonte au premier parent présent.
    var d = Directory(dossier).absolute;
    while (!d.existsSync()) {
      if (d.parent.path == d.path) return null;
      d = d.parent;
    }
    if (Platform.isWindows) return _windows(d.path);
    final r = await Process.run('df', ['-Pk', d.path]);
    return r.exitCode == 0 ? lireDf('${r.stdout}') : null;
  } on Object {
    return null;
  }
}

/// Colonne « Available » (en Ko) de la dernière ligne de `df -Pk`.
int? lireDf(String sortie) {
  final m = RegExp(r'\s\d+\s+\d+\s+(\d+)\s+\d+%').firstMatch(sortie.trim().split('\n').last);
  return m == null ? null : int.parse(m.group(1)!) * 1024;
}

int? _windows(String dossier) {
  final f = DynamicLibrary.open('kernel32.dll')
      .lookupFunction<
        Int32 Function(Pointer<Utf16>, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>),
        int Function(Pointer<Utf16>, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>)
      >('GetDiskFreeSpaceExW');
  // Barre finale obligatoire pour un dossier réseau (\\PC\partage\).
  final chemin = (dossier.endsWith(r'\') ? dossier : '$dossier\\').toNativeUtf16();
  final libre = calloc<Uint64>();
  try {
    return f(chemin, libre, nullptr, nullptr) == 0 ? null : libre.value;
  } finally {
    calloc.free(libre);
    calloc.free(chemin);
  }
}
