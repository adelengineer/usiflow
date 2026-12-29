import 'dart:io';

import '../../data/db/database.dart';
import '../licence/licence.dart';
import '../sauvegarde/sauvegarde_service.dart';
import 'controle_sante.dart';
import 'journal_erreurs.dart';

/// Ce que l'écran sait déjà ; tout est facultatif : le rapport doit pouvoir être fait même
/// quand la base ne s'ouvre plus.
class ContexteRapport {
  const ContexteRapport({
    required this.version,
    required this.maintenant,
    this.mode,
    this.langue,
    this.appareilId,
    this.db,
    this.sante,
    this.sauvegardes,
    this.licence,
    this.synchro,
    this.erreurOuverture,
  });
  final String version;
  final DateTime maintenant;
  final String? mode;
  final String? langue;
  final String? appareilId;
  final AppDatabase? db;
  final ResultatSante? sante;
  final List<FichierSauvegarde>? sauvegardes;
  final EtatLicence? licence;

  /// Lignes « nom : valeur » déjà sans donnée personnelle.
  final Map<String, String>? synchro;

  /// La base n'a pas pu s'ouvrir au démarrage.
  final Object? erreurOuverture;
}

/// Un seul fichier texte, lisible par l'utilisateur avant l'envoi. Il ne contient ni nom de
/// client, d'ouvrier ou d'atelier, ni prix, ni plan, ni clé de licence, ni mot de passe :
/// seulement des compteurs, des dates et les erreurs techniques masquées.
class RapportErreur {
  const RapportErreur(this.reference, this.texte);

  /// Courte, à dire au téléphone : `UF-1229-1954`.
  final String reference;
  final String texte;

  String get nomFichier => 'UsiFlow-rapport-$reference.txt';

  static String _deux(int n) => '$n'.padLeft(2, '0');
  static String _date(DateTime d) {
    final x = d.toLocal();
    return '${x.year}-${_deux(x.month)}-${_deux(x.day)} ${_deux(x.hour)}:${_deux(x.minute)}';
  }

  static String _mo(int? octets) => octets == null ? 'inconnu' : '${(octets / 1024 / 1024).toStringAsFixed(1)} Mo';

  static Future<RapportErreur> creer(ContexteRapport c, {String description = '', JournalErreurs? journal}) async {
    final m = c.maintenant.toLocal();
    final reference = 'UF-${_deux(m.month)}${_deux(m.day)}-${_deux(m.hour)}${_deux(m.minute)}';
    final b = StringBuffer();
    void titre(String t) => b.writeln('\n== $t ==');
    Future<void> partie(String t, Future<void> Function() f) async {
      titre(t);
      try {
        await f();
      } on Object catch (e) {
        b.writeln('non disponible (${masquer('$e').split('\n').first})');
      }
    }

    b
      ..writeln('UsiFlow — rapport d\'erreur $reference')
      ..writeln('Ce fichier ne contient ni nom de client, ni prix, ni plan, ni clé de licence, ni mot de passe.')
      ..writeln()
      ..writeln('Date      : ${_date(m)} (UTC${m.timeZoneOffset.isNegative ? '' : '+'}${(m.timeZoneOffset.inMinutes / 60).toStringAsFixed(1)} h)')
      ..writeln('Version   : ${c.version}')
      ..writeln('Système   : ${Platform.operatingSystem} ${Platform.operatingSystemVersion}')
      ..writeln('Utilisation : ${c.mode ?? 'pas encore choisie'} · langue ${c.langue ?? '?'}')
      ..writeln('Appareil  : ${c.appareilId?.split('-').last ?? '?'}');

    titre('Ce que l\'utilisateur a écrit');
    b.writeln(description.trim().isEmpty ? '(rien)' : description.trim());

    if (c.erreurOuverture != null) {
      titre('La base ne s\'ouvre pas');
      b.writeln(masquer('${c.erreurOuverture}').split('\n').take(4).join('\n'));
    }

    titre('Santé');
    final s = c.sante;
    if (s == null) {
      b.writeln('pas de contrôle');
    } else {
      b
        ..writeln('Contrôle du ${_date(s.faitLe)}')
        ..writeln(
          'Base : ${switch (s.baseIntacte) {
            true => 'intacte',
            false => 'ENDOMMAGÉE',
            null => 'non vérifiée',
          }}, ${_mo(s.tailleBase)}',
        )
        ..writeln('Place libre : données ${_mo(s.libreDonnees)}, sauvegardes ${_mo(s.libreSauvegardes)}');
    }

    titre('Sauvegardes');
    final sauv = c.sauvegardes;
    if (sauv == null || sauv.isEmpty) {
      b.writeln(sauv == null ? 'pas sur cet appareil' : 'AUCUNE');
    } else {
      b.writeln('${sauv.length} copies');
      for (final f in sauv.take(5)) {
        b.writeln('- ${_date(f.date)} · ${_mo(f.taille)}');
      }
    }

    if (c.licence != null) {
      titre('Licence');
      b.writeln('${c.licence!.statut.name}, ${c.licence!.joursRestants} jours restants');
    }
    if (c.synchro != null) {
      titre('Synchronisation');
      c.synchro!.forEach((k, v) => b.writeln('$k : ${masquer(v).split('\n').first}'));
    }

    final db = c.db;
    var noms = const <String>[];
    if (db != null) {
      await partie('Contenu de la base (nombre de lignes)', () async {
        b.writeln('schéma ${db.schemaVersion}');
        for (final t in db.allTables) {
          final n = (await db.customSelect('SELECT COUNT(*) AS n FROM "${t.actualTableName}"').getSingle()).read<int>('n');
          if (n > 0) b.writeln('${t.actualTableName} : $n');
        }
      });
      try {
        noms = await _nomsConnus(db);
      } on Object {
        // Base illisible : le masquage à l'écriture du journal reste.
      }
    }

    titre('Dernières erreurs (la plus récente d\'abord)');
    final erreurs = StringBuffer();
    final liste = (journal ?? journalErreurs).dernieres();
    if (liste.isEmpty) erreurs.writeln('aucune');
    for (final e in liste) {
      erreurs.writeln('[${_date(e.date)}] ${e.source}${e.fois > 1 ? ' (×${e.fois})' : ''} : ${e.erreur}');
      for (final p in e.pile) {
        erreurs.writeln('    $p');
      }
    }
    b.write(retirerNoms(erreurs.toString(), noms));
    return RapportErreur(reference, b.toString());
  }

  /// Deuxième filet : les noms présents dans la base (clients, comptes, atelier) sont retirés
  /// des erreurs même s'ils ont échappé à [masquer].
  static String retirerNoms(String texte, Iterable<String> noms) {
    final bas = texte.toLowerCase();
    // Des milliers de clients possibles : seuls les noms vraiment présents passent au remplacement.
    final presents = {
      for (final n in noms)
        if (n.trim().length >= 3 && bas.contains(n.trim().toLowerCase())) n.trim(),
    }.toList()..sort((a, b) => b.length - a.length);
    for (final n in presents) {
      texte = texte.replaceAll(
        RegExp('(?<![\\p{L}\\p{N}_])${RegExp.escape(n)}(?![\\p{L}\\p{N}_])', caseSensitive: false, unicode: true),
        '<nom>',
      );
    }
    return texte;
  }

  static Future<List<String>> _nomsConnus(AppDatabase db) async {
    final r = await db
        .customSelect(
          'SELECT societe AS n FROM client UNION SELECT nom FROM client_contact UNION SELECT nom FROM utilisateur '
          'UNION SELECT identifiant FROM utilisateur UNION SELECT nom FROM appareil UNION SELECT nom FROM machine '
          'UNION SELECT fournisseur FROM achat UNION SELECT fournisseur FROM commande_fournisseur '
          'UNION SELECT fournisseur FROM sous_traitance UNION SELECT fournisseur FROM operation '
          "UNION SELECT TRIM(valeur, '\"') FROM parametre WHERE cle = 'nom_atelier'",
        )
        .get();
    return [for (final x in r) ?x.readNullable<String>('n')];
  }
}
