import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../data/db/database.dart';
import '../data/repositories/commandes_repository.dart';
import '../data/repositories/devis_repository.dart';
import '../data/repositories/historique_repository.dart';

/// Synchro MONTANTE (appareil → Serveur) : contrat et règles.
///
/// * L'appareil envoie la version actuelle de chaque ligne écrite localement
///   (file `sync_file_attente`, une entrée par ligne).
/// * Le Serveur fait autorité : il applique la ligne si elle est plus récente
///   (`updated_at`) que la sienne, sinon il renvoie sa propre version.
/// * Les tables « ajout seulement » (historique, pointage) ne sont jamais écrasées.
/// * Ce qu'un appareil a le droit d'écrire dépend de son type (voir [ReglesEnvoi]).
abstract final class ReglesEnvoi {
  /// Jamais acceptées d'un appareil : gérées par le Serveur seul (comptes,
  /// rôles, appareils, numérotation définitive).
  static const tablesServeurSeul = {'appareil', 'sequence', 'role', 'utilisateur_role'};

  /// Le téléphone n'écrit que ce que fait un ouvrier.
  static const tablesTelephone = {
    'utilisateur', 'historique', 'pointage', 'transfert_operation', 'presence', 'commentaire', 'preference_utilisateur',
    // Effets du pointage (Début / Fin) sur l'affectation, l'opération et la pièce.
    'affectation', 'operation', 'piece',
    // Messages atelier ↔ bureau (problème signalé, 1ère pièce, « J'ai vu »…).
    'notification',
  };

  /// Lignes qu'un TÉLÉPHONE peut créer dans une table à colonnes limitées : la relève
  /// d'équipe crée l'affectation du reste au nom du nouvel ouvrier.
  static const insertionTelephone = {'affectation'};

  /// Colonnes modifiables depuis un appareil pour certaines tables (le reste
  /// — mots de passe, PIN, droits — ne se modifie que sur le Serveur).
  static const colonnesLimitees = {
    'utilisateur': {'langue', 'derniere_connexion', 'updated_at', 'appareil_origine'},
  };

  /// Colonnes qu'un TÉLÉPHONE peut modifier sur les tables de production.
  static const colonnesLimiteesTelephone = {
    'affectation': {'statut', 'premiere_statut', 'rang_file', 'updated_at', 'appareil_origine'},
    'operation': {'statut', 'updated_at', 'appareil_origine'},
    'piece': {'etape_actuelle', 'quantite_faite', 'statut', 'updated_at', 'appareil_origine'},
  };

  static Set<String>? colonnesPermises(String table, String typeAppareil) =>
      colonnesLimitees[table] ?? (typeAppareil == 'telephone' ? colonnesLimiteesTelephone[table] : null);

  static const tablesAjoutSeulement = {'historique', 'pointage', 'transfert_operation', 'mouvement_stock'};

  /// Dans une table « ajout seulement », les seules colonnes qu'on peut encore changer :
  /// un pointage corrigé ou annulé (FIN par erreur) est marqué `supprime` — jamais effacé
  /// — et un pointage vérifié perd `a_verifier`.
  static const colonnesModifiablesAjoutSeulement = {
    'pointage': {'supprime', 'a_verifier', 'corrige_par_id', 'updated_at', 'appareil_origine'},
  };

  static bool tableAutorisee(String table, String typeAppareil) {
    if (!tablesSynchronisees.contains(table) || tablesServeurSeul.contains(table)) return false;
    return typeAppareil == 'telephone' ? tablesTelephone.contains(table) : true;
  }
}

/// Une ligne envoyée : sa place dans la file ([seq]), sa table et ses colonnes.
class LigneEnvoyee {
  const LigneEnvoyee({required this.seq, required this.table, required this.donnees});
  final int seq;
  final String table;
  final Map<String, Object?> donnees;

  Map<String, Object?> toJson() => {'seq': seq, 'table': table, 'donnees': donnees};

  factory LigneEnvoyee.fromJson(Map<String, dynamic> j) => LigneEnvoyee(
        seq: j['seq'] as int,
        table: j['table'] as String,
        donnees: Map<String, Object?>.from(j['donnees'] as Map),
      );
}

enum RaisonRejet { tableInterdite, colonneInconnue, contrainte, introuvable }

class RejetEnvoi {
  const RejetEnvoi(this.seq, this.raison);
  final int seq;
  final RaisonRejet raison;
}

/// Réponse du Serveur à un envoi.
class ResultatEnvoi {
  const ResultatEnvoi({required this.acceptees, required this.rejetees, required this.versionsServeur});

  final List<int> acceptees;
  final List<RejetEnvoi> rejetees;

  /// Lignes dont le Serveur garde SA version (plus récente) : l'appareil les applique.
  final Map<String, List<Map<String, Object?>>> versionsServeur;

  int get traitees => acceptees.length + rejetees.length;

  Map<String, Object?> toJson() => {
        'acceptees': acceptees,
        'rejetees': [for (final r in rejetees) {'seq': r.seq, 'raison': r.raison.name}],
        'versionsServeur': versionsServeur,
      };

  factory ResultatEnvoi.fromJson(Map<String, dynamic> j) => ResultatEnvoi(
        acceptees: [for (final s in j['acceptees'] as List) s as int],
        rejetees: [
          for (final r in j['rejetees'] as List)
            RejetEnvoi((r as Map)['seq'] as int, RaisonRejet.values.byName(r['raison'] as String)),
        ],
        versionsServeur: {
          for (final e in (j['versionsServeur'] as Map<String, dynamic>).entries)
            e.key: [for (final r in e.value as List) Map<String, Object?>.from(r as Map)],
        },
      );
}

/// Côté Serveur : applique les lignes reçues d'un appareil.
class RecepteurEnvois {
  RecepteurEnvois(this.db);
  final AppDatabase db;
  final _colonnes = <String, Set<String>>{};

  Future<Set<String>> _colonnesDe(String table) async => _colonnes[table] ??=
      {for (final r in await db.customSelect('PRAGMA table_info($table)').get()) r.read<String>('name')};

  Future<ResultatEnvoi> appliquer(List<LigneEnvoyee> lignes, {required String appareilId, required String typeAppareil}) async {
    final acceptees = <int>[];
    final rejetees = <RejetEnvoi>[];
    final versions = <String, List<Map<String, Object?>>>{};
    // Parents avant enfants (clés étrangères actives sur le Serveur).
    final triees = [...lignes]..sort((a, b) {
        final c = tablesSynchronisees.indexOf(a.table).compareTo(tablesSynchronisees.indexOf(b.table));
        return c != 0 ? c : a.seq.compareTo(b.seq);
      });
    for (final l in triees) {
      if (!ReglesEnvoi.tableAutorisee(l.table, typeAppareil)) {
        rejetees.add(RejetEnvoi(l.seq, RaisonRejet.tableInterdite));
        continue;
      }
      final valides = await _colonnesDe(l.table);
      final id = l.donnees['id'];
      if (id is! String || l.donnees.keys.any((c) => !valides.contains(c))) {
        rejetees.add(RejetEnvoi(l.seq, RaisonRejet.colonneInconnue));
        continue;
      }
      try {
        final garde = await db.transaction(() => _appliquerLigne(l, id, appareilId, typeAppareil));
        if (garde != null) (versions[l.table] ??= []).add(garde);
        acceptees.add(l.seq);
      } on SqliteException {
        rejetees.add(RejetEnvoi(l.seq, RaisonRejet.contrainte));
      } on _Introuvable {
        rejetees.add(RejetEnvoi(l.seq, RaisonRejet.introuvable));
      }
    }
    // Commandes créées hors ligne : le Serveur leur donne leur numéro définitif.
    if (lignes.any((l) => l.table == 'commande' || l.table == 'piece')) {
      await NumerotationServeur(db).completer();
    }
    // Devis faits hors ligne : numéro DEV-… donné par le Serveur.
    if (lignes.any((l) => l.table == 'devis')) {
      await DevisRepository(db, HistoriqueRepository(db)).completer();
    }
    return ResultatEnvoi(acceptees: acceptees, rejetees: rejetees, versionsServeur: versions);
  }

  /// Renvoie la ligne du Serveur quand c'est elle qui est gardée, sinon null.
  Future<Map<String, Object?>?> _appliquerLigne(LigneEnvoyee l, String id, String appareilId, String typeAppareil) async {
    final t = l.table;
    final existante = await db.customSelect('SELECT * FROM $t WHERE id = ?', variables: [Variable.withString(id)]).getSingleOrNull();
    final limitees = ReglesEnvoi.colonnesPermises(t, typeAppareil);

    var permises = limitees;
    if (existante != null) {
      if (ReglesEnvoi.tablesAjoutSeulement.contains(t)) {
        // Déjà reçue : seules quelques colonnes peuvent encore changer (pointage annulé…).
        final modifiables = ReglesEnvoi.colonnesModifiablesAjoutSeulement[t];
        if (modifiables == null || !_plusRecente(l.donnees['updated_at'], existante.data['updated_at'])) return null;
        permises = modifiables;
      } else if (!_plusRecente(l.donnees['updated_at'], existante.data['updated_at'])) {
        return existante.data;
      }
    } else if (limitees != null) {
      // Un appareil ne crée pas de compte ; un téléphone crée seulement l'affectation d'une relève.
      if (!(typeAppareil == 'telephone' && ReglesEnvoi.insertionTelephone.contains(t))) throw const _Introuvable();
      permises = null;
    }

    final donnees = {
      for (final e in l.donnees.entries)
        if (e.key != 'rev' && (permises == null || permises.contains(e.key) || e.key == 'id')) e.key: e.value,
    };
    donnees['appareil_origine'] ??= appareilId;
    if (existante == null) {
      donnees['rev'] = 0; // la rev est donnée par le déclencheur du Serveur
      final cols = donnees.keys.toList();
      await db.customStatement(
        'INSERT INTO $t (${cols.join(', ')}) VALUES (${List.filled(cols.length, '?').join(', ')})',
        [for (final c in cols) donnees[c]],
      );
    } else {
      final cols = donnees.keys.where((c) => c != 'id' && c != 'created_at').toList();
      if (cols.isEmpty) return null;
      await db.customStatement(
        'UPDATE $t SET ${cols.map((c) => '$c = ?').join(', ')} WHERE id = ?',
        [for (final c in cols) donnees[c], id],
      );
    }
    return null;
  }

  static bool _plusRecente(Object? recue, Object? actuelle) {
    final r = recue is String ? DateTime.tryParse(recue) : null;
    final a = actuelle is String ? DateTime.tryParse(actuelle) : null;
    if (r == null) return false;
    if (a == null) return true;
    return !r.isBefore(a); // égalité : la dernière arrivée gagne
  }
}

class _Introuvable implements Exception {
  const _Introuvable();
}

/// Côté appareil : lit la file d'envoi et la vide après réponse du Serveur.
class FileEnvoi {
  FileEnvoi(this.db);
  final AppDatabase db;

  Future<int> taille() async {
    final r = await db.customSelect('SELECT COUNT(*) AS n FROM sync_file_attente').getSingle();
    return r.read<int>('n');
  }

  /// Prochain lot : la version ACTUELLE de chaque ligne en attente.
  Future<List<LigneEnvoyee>> lot(int limite) async {
    final entrees = await (db.select(db.syncFileAttente)
          ..orderBy([(f) => OrderingTerm.asc(f.seq)])
          ..limit(limite))
        .get();
    final lignes = <LigneEnvoyee>[];
    final disparues = <int>[];
    for (final e in entrees) {
      final r = await db.customSelect('SELECT * FROM ${e.nomTable} WHERE id = ?', variables: [Variable.withString(e.ligneId)]).getSingleOrNull();
      if (r == null) {
        disparues.add(e.seq);
      } else {
        lignes.add(LigneEnvoyee(seq: e.seq, table: e.nomTable, donnees: Map<String, Object?>.from(r.data)));
      }
    }
    if (disparues.isNotEmpty) await (db.delete(db.syncFileAttente)..where((f) => f.seq.isIn(disparues))).go();
    return lignes;
  }

  /// Retire les entrées traitées (une ligne modifiée entre-temps a un nouveau
  /// `seq` et reste donc dans la file) ; compte les rejets.
  Future<void> acquitter(ResultatEnvoi r) => db.transaction(() async {
        final faits = [...r.acceptees, for (final x in r.rejetees) x.seq];
        if (faits.isNotEmpty) await (db.delete(db.syncFileAttente)..where((f) => f.seq.isIn(faits))).go();
        if (r.rejetees.isNotEmpty) {
          final avant = int.tryParse(await db.lireEtat('rejets_envoi') ?? '0') ?? 0;
          await db.ecrireEtat('rejets_envoi', '${avant + r.rejetees.length}');
        }
      });
}
