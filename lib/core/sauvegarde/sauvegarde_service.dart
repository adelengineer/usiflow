import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../../data/db/database.dart';
import '../util/horloge.dart';

/// Une sauvegarde présente dans le dossier.
class FichierSauvegarde {
  const FichierSauvegarde(this.fichier, this.date, this.taille);
  final File fichier;
  final DateTime date;

  /// Octets.
  final int taille;
  String get nom => fichier.uri.pathSegments.last;
}

/// Sauvegarde quotidienne de la base du Serveur (cahier des charges : sauvegarde
/// automatique chaque jour dans un dossier dédié, 2e disque conseillé).
///
/// - Copie cohérente par `VACUUM INTO` (la base reste utilisable pendant la copie).
/// - On garde les [conserver] plus récentes ; les plus anciennes sont supprimées.
/// - « Copie de protection des séquences » (`sequences-protection.json`) : mise à jour à
///   chaque numéro émis, pour qu'après la restauration d'une vieille sauvegarde on ne
///   réutilise JAMAIS un numéro de commande ou de BL déjà donné.
/// La copie choisie est abîmée (coupure pendant l'écriture, disque) : pas de restauration.
class SauvegardeEndommagee implements Exception {
  const SauvegardeEndommagee();
}

class SauvegardeService {
  SauvegardeService(this.db, {required this.dossier, this.conserver = 14, Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final Directory dossier;
  final int conserver;
  final Horloge horloge;

  static const prefixe = 'UsiFlow-';
  static const extension = '.sqlite';
  static const fichierProtection = 'sequences-protection.json';
  static const marqueurRestauration = 'restauration-en-attente.json';

  /// Paramètre (un par appareil) : date de la dernière copie sur clé USB / disque externe
  /// (rappel après [joursRappelCopieExterne] jours).
  static String cleDerniereCopieExterne(String appareilId) => 'derniere_copie_externe_$appareilId';
  static const joursRappelCopieExterne = 7;
  static const dossierCopieExterne = 'UsiFlow-Sauvegardes';

  /// Intervalle entre deux sauvegardes automatiques.
  static const intervalle = Duration(hours: 24);

  static String _deux(int n) => n.toString().padLeft(2, '0');

  static String nomPour(DateTime d) =>
      '$prefixe${d.year}${_deux(d.month)}${_deux(d.day)}-${_deux(d.hour)}${_deux(d.minute)}${_deux(d.second)}$extension';

  static DateTime? dateDepuisNom(String nom) {
    final m = RegExp(r'^UsiFlow-(\d{4})(\d{2})(\d{2})-(\d{2})(\d{2})(\d{2})\.sqlite$').firstMatch(nom);
    if (m == null) return null;
    final v = [for (var i = 1; i <= 6; i++) int.parse(m.group(i)!)];
    return DateTime(v[0], v[1], v[2], v[3], v[4], v[5]);
  }

  /// Sauvegardes, la plus récente d'abord.
  Future<List<FichierSauvegarde>> lister() async {
    if (!await dossier.exists()) return const [];
    final liste = <FichierSauvegarde>[];
    await for (final e in dossier.list()) {
      if (e is! File) continue;
      final d = dateDepuisNom(e.uri.pathSegments.last);
      if (d != null) liste.add(FichierSauvegarde(e, d, await e.length()));
    }
    liste.sort((a, b) => b.date.compareTo(a.date));
    return liste;
  }

  Future<FichierSauvegarde> sauvegarder() async {
    await dossier.create(recursive: true);
    final maintenant = horloge.maintenant().toLocal();
    final cible = File('${dossier.path}${Platform.pathSeparator}${nomPour(maintenant)}');
    if (await cible.exists()) await cible.delete();
    // R5 — écrite sous un nom temporaire puis renommée : une coupure de courant ne laisse
    // jamais une copie « la plus récente » à moitié écrite dans la liste.
    final tmp = File('${cible.path}.partiel');
    if (await tmp.exists()) await tmp.delete();
    await db.customStatement('VACUUM INTO ?', [tmp.path]);
    await tmp.rename(cible.path);
    await ecrireProtection();
    await _nettoyer();
    return FichierSauvegarde(cible, maintenant, await cible.length());
  }

  Future<void> _nettoyer() async {
    final liste = await lister();
    for (final f in liste.skip(conserver < 1 ? 1 : conserver)) {
      await f.fichier.delete();
    }
  }

  /// Copie sur clé USB / disque externe : une sauvegarde fraîche + la copie de protection
  /// des séquences, dans `<cible>/UsiFlow-Sauvegardes/`. Renvoie le fichier copié.
  Future<File> copierVers(Directory cible) async {
    final f = await sauvegarder();
    final dossierCible = Directory('${cible.path}${Platform.pathSeparator}$dossierCopieExterne');
    await dossierCible.create(recursive: true);
    final copie = await f.fichier.copy('${dossierCible.path}${Platform.pathSeparator}${f.nom}');
    final protection = File('${dossier.path}${Platform.pathSeparator}$fichierProtection');
    if (await protection.exists()) await protection.copy('${dossierCible.path}${Platform.pathSeparator}$fichierProtection');
    return copie;
  }

  /// Sauvegarde si la dernière date de plus de [intervalle]. Renvoie la nouvelle, sinon null.
  Future<FichierSauvegarde?> sauvegarderSiNecessaire() async {
    final liste = await lister();
    final maintenant = horloge.maintenant().toLocal();
    if (liste.isNotEmpty && maintenant.difference(liste.first.date) < intervalle) return null;
    return sauvegarder();
  }

  // ------------------------------------------------------------------ Séquences
  Future<Map<String, int>> _sequences() async {
    final rows = await db.select(db.sequences).get();
    return {for (final s in rows) '${s.serie}:${s.annee}': s.dernierNumero};
  }

  Future<void> _file = Future.value();

  /// Se termine quand toutes les écritures de protection en file sont faites.
  Future<void> get protectionsEcrites => _file.catchError((Object _) {});

  /// Écrit la copie de protection (plus grand numéro émis par série et année).
  /// Les écritures sont mises en file (jamais deux à la fois) et atomiques (fichier
  /// temporaire puis renommage) : une coupure de courant ne laisse pas un fichier vide.
  Future<void> ecrireProtection() => _file = _file.then((_) => _ecrireProtection(), onError: (Object _) => _ecrireProtection());

  Future<void> _ecrireProtection() async {
    await dossier.create(recursive: true);
    final actuel = await lireProtection(dossier);
    final seq = await _sequences();
    for (final e in seq.entries) {
      if ((actuel[e.key] ?? 0) < e.value) actuel[e.key] = e.value;
    }
    final chemin = '${dossier.path}${Platform.pathSeparator}$fichierProtection';
    final tmp = File('$chemin.tmp');
    await tmp.writeAsString(jsonEncode(actuel), flush: true);
    await tmp.rename(chemin);
  }

  static Future<Map<String, int>> lireProtection(Directory dossier) async {
    final f = File('${dossier.path}${Platform.pathSeparator}$fichierProtection');
    if (!await f.exists()) return {};
    try {
      return (jsonDecode(await f.readAsString()) as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toInt()));
    } on FormatException {
      return {};
    }
  }

  /// Après une restauration : les séquences remontent au moins au niveau protégé.
  Future<void> appliquerProtection() async {
    final p = await lireProtection(dossier);
    final now = horloge.maintenant();
    for (final e in p.entries) {
      final parts = e.key.split(':');
      if (parts.length != 2) continue;
      final serie = parts[0];
      final annee = int.tryParse(parts[1]);
      if (annee == null) continue;
      final s = await (db.select(db.sequences)..where((x) => x.serie.equals(serie) & x.annee.equals(annee))).getSingleOrNull();
      if (s == null) {
        await db
            .into(db.sequences)
            .insert(
              SequencesCompanion.insert(
                serie: serie,
                annee: annee,
                dernierNumero: Value(e.value),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      } else if (s.dernierNumero < e.value) {
        await (db.update(
          db.sequences,
        )..where((x) => x.id.equals(s.id))).write(SequencesCompanion(dernierNumero: Value(e.value), updatedAt: Value(now)));
      }
    }
  }

  /// R5 — la copie est-elle une base SQLite intacte (PRAGMA quick_check) ?
  static bool estIntacte(File f) {
    try {
      final d = sql.sqlite3.open(f.path, mode: sql.OpenMode.readOnly);
      try {
        final r = d.select('PRAGMA quick_check');
        return r.length == 1 && r.first.values.first == 'ok';
      } finally {
        d.close();
      }
    } catch (_) {
      return false;
    }
  }

  // ------------------------------------------------------------------ Restauration
  /// Prépare la restauration : elle se fait au prochain démarrage, avant l'ouverture de la base.
  Future<void> preparerRestauration(FichierSauvegarde s, {required File base}) async {
    if (!estIntacte(s.fichier)) throw const SauvegardeEndommagee();
    final marqueur = File('${base.parent.path}${Platform.pathSeparator}$marqueurRestauration');
    await marqueur.writeAsString(jsonEncode({'source': s.fichier.path, 'dossier': dossier.path}), flush: true);
  }

  /// Appelée par `main()` AVANT d'ouvrir la base. L'ancienne base est gardée à côté
  /// (`avant-restauration-…`). Renvoie le dossier des sauvegardes si une restauration a eu lieu
  /// (pour appliquer ensuite la protection des séquences).
  static Future<Directory?> appliquerRestaurationEnAttente(File base) async {
    final marqueur = File('${base.parent.path}${Platform.pathSeparator}$marqueurRestauration');
    if (!await marqueur.exists()) return null;
    final j = jsonDecode(await marqueur.readAsString()) as Map<String, dynamic>;
    await marqueur.delete();
    final source = File(j['source'] as String);
    if (!await source.exists() || !estIntacte(source)) return null;
    if (await base.exists()) {
      final d = DateTime.now();
      await base.copy('${base.parent.path}${Platform.pathSeparator}avant-restauration-${nomPour(d).substring(prefixe.length)}');
    }
    for (final suffixe in ['-wal', '-shm', '-journal']) {
      final f = File('${base.path}$suffixe');
      if (await f.exists()) await f.delete();
    }
    await source.copy(base.path);
    return Directory(j['dossier'] as String);
  }
}
