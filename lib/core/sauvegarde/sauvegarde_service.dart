import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../../data/db/database.dart';
import '../util/disque_plein.dart';
import '../util/horloge.dart';

export '../util/disque_plein.dart';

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

/// J3 — la sauvegarde n'a pas pu être écrite ([disquePlein] : plus de place sur le disque).
/// Rien n'est laissé derrière (pas de fichier `.partiel`) ; les copies précédentes sont gardées.
class SauvegardeEchouee implements Exception, EchecDisquePlein {
  const SauvegardeEchouee({required this.disquePlein, this.cause});
  @override
  final bool disquePlein;
  final Object? cause;
  @override
  String toString() => 'SauvegardeEchouee(disquePlein: $disquePlein, $cause)';
}

class SauvegardeService {
  SauvegardeService(this.db, {required this.dossier, this.conserver = 7, this.dossierPlans, Horloge? horloge})
    : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final Directory dossier;

  /// Plans, photos, fichiers CAO et BC clients (`<données>/Plans`) : ils ne sont pas dans la
  /// base, ils sont recopiés à chaque sauvegarde dans `<dossier>/Plans` (seulement les nouveaux).
  final Directory? dossierPlans;
  final int conserver;
  final Horloge horloge;

  static const prefixe = 'UsiFlow-';
  static const extension = '.sqlite';

  /// Copies plus anciennes que la dernière : compressées (≈ 5 fois plus petites).
  static const extensionCompressee = '.sqlite.gz';
  static const sousDossierPlans = 'Plans';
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
    final m = RegExp(r'^UsiFlow-(\d{4})(\d{2})(\d{2})-(\d{2})(\d{2})(\d{2})\.sqlite(\.gz)?$').firstMatch(nom);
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

  Future<void> _fond = Future.value();

  /// Se termine quand la compression des anciennes copies et la copie des plans sont faites.
  Future<void> get travauxEnCours => _fond;

  Future<FichierSauvegarde> sauvegarder() async {
    // Jamais pendant une compression en cours (elle lit les anciennes copies).
    await _fond;
    await dossier.create(recursive: true);
    // J3 — restes d'essais ratés (disque plein, coupure) : ils prennent la place d'une copie entière.
    await supprimerPartiels();
    final maintenant = horloge.maintenant().toLocal();
    final cible = File('${dossier.path}${Platform.pathSeparator}${nomPour(maintenant)}');
    // R5 — écrite sous un nom temporaire puis renommée : une coupure de courant ne laisse
    // jamais une copie « la plus récente » à moitié écrite dans la liste.
    final tmp = File('${cible.path}.partiel');
    try {
      await db.customStatement('VACUUM INTO ?', [tmp.path]);
    } catch (e) {
      try {
        if (await tmp.exists()) await tmp.delete();
      } on FileSystemException {
        // Rien de plus à faire : supprimé au prochain essai.
      }
      throw SauvegardeEchouee(disquePlein: estDisquePlein(e), cause: e);
    }
    // Copie vérifiée avant de prendre la place d'une bonne : une base endommagée (disque
    // qui lâche) est vue le jour même (alerte rouge), pas le jour où on veut restaurer.
    if (!await verifierAPart(tmp.path)) {
      try {
        await tmp.delete();
      } on FileSystemException {
        // Supprimé au prochain essai.
      }
      throw SauvegardeEchouee(disquePlein: false, cause: 'PRAGMA quick_check : copie endommagée');
    }
    if (await cible.exists()) await cible.delete();
    await tmp.rename(cible.path);
    await ecrireProtection();
    await _nettoyer();
    // Compression des anciennes copies et copie des plans : après la réponse, pour que
    // « Sauvegarder maintenant » rende la main dès que la base est copiée et vérifiée.
    _fond = _fond.then((_) => _travauxDeFond()).catchError((Object _) {});
    return FichierSauvegarde(cible, maintenant, await cible.length());
  }

  /// Recopie les fichiers des plans absents (ou de taille différente) de la copie : un
  /// fichier de plan n'est jamais modifié (nouvel indice = nouveau fichier), la copie
  /// n'ajoute donc chaque jour que les nouveaux. Rien n'est supprimé de la copie.
  /// Ne fait pas échouer la sauvegarde de la base : renvoie le nombre de fichiers copiés,
  /// ou -1 si la copie n'a pas pu se faire (réessayée à la prochaine sauvegarde).
  Future<int> copierPlans({Directory? vers}) async {
    final source = dossierPlans;
    if (source == null) return 0;
    final de = source.path;
    final versChemin = (vers ?? Directory('${dossier.path}${Platform.pathSeparator}$sousDossierPlans')).path;
    try {
      return await _synchroniserAPart(de, versChemin);
    } on FileSystemException {
      return -1;
    }
  }

  static Future<int> _synchroniserAPart(String de, String vers) => Isolate.run(() => synchroniserDossier(de, vers));

  /// Copie de [source] vers [cible] (sous-dossiers compris) des fichiers absents ou de taille
  /// différente. Les fichiers `.tmp` (écriture en cours) sont ignorés.
  static int synchroniserDossier(String source, String cible) {
    final s = Directory(source);
    if (!s.existsSync()) return 0;
    var n = 0;
    for (final e in s.listSync(recursive: true, followLinks: false)) {
      if (e is! File || e.path.endsWith('.tmp')) continue;
      final relatif = e.path.substring(s.path.length);
      final dest = File('$cible$relatif');
      final taille = e.lengthSync();
      if (dest.existsSync() && dest.lengthSync() == taille) continue;
      dest.parent.createSync(recursive: true);
      final tmp = File('${dest.path}.tmp');
      e.copySync(tmp.path);
      tmp.renameSync(dest.path);
      n++;
    }
    return n;
  }

  /// Compresse une copie `.sqlite` en `.sqlite.gz` (dans un autre isolate) puis supprime l'originale.
  static Future<File> compresser(File f) async {
    final chemin = f.path;
    final dest = await Isolate.run(() async {
      final gz = File('${chemin.substring(0, chemin.length - extension.length)}$extensionCompressee');
      final tmp = File('${gz.path}.partiel');
      await File(chemin).openRead().transform(GZipCodec(level: 3).encoder).pipe(tmp.openWrite());
      if (gz.existsSync()) gz.deleteSync();
      tmp.renameSync(gz.path);
      File(chemin).deleteSync();
      return gz.path;
    });
    return File(dest);
  }

  /// Décompresse une copie `.sqlite.gz` vers [dest] (écrit à côté puis renommé).
  static Future<void> decompresser(File gz, String dest) async {
    final tmp = File('$dest.partiel');
    await gz.openRead().transform(gzip.decoder).pipe(tmp.openWrite());
    final d = File(dest);
    if (d.existsSync()) d.deleteSync();
    tmp.renameSync(dest);
  }

  /// Supprime les fichiers `.partiel` laissés par une sauvegarde interrompue.
  Future<int> supprimerPartiels() async {
    if (!await dossier.exists()) return 0;
    var n = 0;
    await for (final e in dossier.list()) {
      if (e is File && (e.path.endsWith('$extension.partiel') || e.path.endsWith('$extensionCompressee.partiel'))) {
        try {
          await e.delete();
          n++;
        } on FileSystemException {
          // Fichier verrouillé : réessayé la prochaine fois.
        }
      }
    }
    return n;
  }

  /// J4 — copies gardées : les [conserver] plus récentes (une par jour), puis la plus
  /// récente de chacune des [semainesGardees] semaines et des [moisGardes] mois précédents.
  /// Un an d'historique avec ~23 copies au lieu de 365.
  static const semainesGardees = 4;
  static const moisGardes = 12;

  static Set<String> aGarder(List<FichierSauvegarde> liste, int conserver) {
    final triee = [...liste]..sort((a, b) => b.date.compareTo(a.date));
    final n = conserver < 1 ? 1 : conserver;
    String semaine(DateTime d) {
      final lundi = DateTime(d.year, d.month, d.day - (d.weekday - 1));
      return '${lundi.year}-${lundi.month}-${lundi.day}';
    }

    String mois(DateTime d) => '${d.year}-${d.month}';
    final garder = <String>{};
    final semaines = <String>{}, moisVus = <String>{};
    for (final (i, f) in triee.indexed) {
      final s = semaine(f.date), m = mois(f.date);
      var garde = i < n;
      // Les copies quotidiennes couvrent déjà leur semaine et leur mois.
      if (!garde && !semaines.contains(s) && semaines.length < semainesGardees + 1) garde = true;
      if (!garde && !moisVus.contains(m) && moisVus.length < moisGardes + 1) garde = true;
      if (garde) {
        garder.add(f.fichier.path);
        semaines.add(s);
        moisVus.add(m);
      }
    }
    return garder;
  }

  Future<void> _nettoyer() async {
    final liste = await lister();
    final garder = aGarder(liste, conserver);
    for (final f in liste) {
      if (!garder.contains(f.fichier.path)) await f.fichier.delete();
    }
  }

  Future<void> _travauxDeFond() async {
    await _compresserAnciennes();
    await copierPlans();
  }

  Future<void> _compresserAnciennes() async {
    final liste = await lister();
    // La plus récente reste telle quelle (restauration et copie sur clé immédiates) ; les
    // autres sont compressées : un an de copies ≈ 1,6 Go au lieu de ≈ 7 Go (base de 300 Mo).
    for (final f in liste.skip(1)) {
      if (!f.fichier.path.endsWith(extension)) continue;
      try {
        await compresser(f.fichier);
      } on FileSystemException {
        // Disque plein ou fichier verrouillé : la copie reste non compressée, réessayé demain.
      }
    }
  }

  /// Copie sur clé USB / disque externe : une sauvegarde fraîche + la copie de protection
  /// des séquences, dans `<cible>/UsiFlow-Sauvegardes/`. Renvoie le fichier copié.
  Future<File> copierVers(Directory cible) async {
    final f = await sauvegarder();
    await travauxEnCours;
    final dossierCible = Directory('${cible.path}${Platform.pathSeparator}$dossierCopieExterne');
    await dossierCible.create(recursive: true);
    final copie = await f.fichier.copy('${dossierCible.path}${Platform.pathSeparator}${f.nom}');
    final protection = File('${dossier.path}${Platform.pathSeparator}$fichierProtection');
    if (await protection.exists()) await protection.copy('${dossierCible.path}${Platform.pathSeparator}$fichierProtection');
    await copierPlans(vers: Directory('${dossierCible.path}${Platform.pathSeparator}$sousDossierPlans'));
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

  /// [estIntacte] dans un autre isolate (fonction statique : rien de l'instance n'y est envoyé).
  static Future<bool> verifierAPart(String chemin) => Isolate.run(() => estIntacte(File(chemin)));

  /// R5 — la copie est-elle une base SQLite intacte (PRAGMA quick_check) ?
  static bool estIntacte(File f) {
    if (f.path.endsWith(extensionCompressee)) {
      // Décompressée à côté le temps de la vérification.
      final tmp = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}usiflow-verif-${DateTime.now().microsecondsSinceEpoch}.sqlite',
      );
      try {
        tmp.writeAsBytesSync(gzip.decode(f.readAsBytesSync()), flush: true);
        return estIntacte(tmp);
      } catch (_) {
        return false;
      } finally {
        if (tmp.existsSync()) tmp.deleteSync();
      }
    }
    try {
      // Un fichier vide ou qui n'est pas une base SQLite passerait quick_check.
      final r = f.openSync();
      final entete = r.readSync(16);
      r.closeSync();
      if (String.fromCharCodes(entete) != 'SQLite format 3\u0000') return false;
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
    if (!await verifierAPart(s.fichier.path)) throw const SauvegardeEndommagee();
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
    if (source.path.endsWith(extensionCompressee)) {
      await decompresser(source, base.path);
    } else {
      await source.copy(base.path);
    }
    // Plans absents de ce PC (nouveau PC, disque changé) : repris de la copie des sauvegardes.
    final dossierSauv = Directory(j['dossier'] as String);
    try {
      synchroniserDossier(
        '${dossierSauv.path}${Platform.pathSeparator}$sousDossierPlans',
        '${base.parent.path}${Platform.pathSeparator}Plans',
      );
    } on FileSystemException {
      // La base est restaurée ; les plans manquants restent à recopier à la main.
    }
    return dossierSauv;
  }
}
