import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../data/db/database.dart';
import '../data/repositories/commandes_repository.dart';
import '../data/repositories/devis_repository.dart';
import '../data/repositories/historique_repository.dart';
import '../core/util/horloge.dart';
import 'reconciliation.dart';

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
    // L'étape et la quantité faite sont recalculées par le Serveur (il voit toutes les
    // machines) : jamais prises d'un téléphone qui ne voit que sa copie.
    'piece': {'updated_at', 'appareil_origine'},
  };

  /// Historique d'un téléphone NON gardé : les changements d'étape de la pièce, que le
  /// Serveur refait (et journalise) lui-même en recalculant.
  static bool historiqueIgnore(Map<String, Object?> d, String typeAppareil) =>
      typeAppareil == 'telephone' && d['entite'] == 'piece' && const {'etape_suivante', 'retour_arriere'}.contains(d['action']);

  static const _rangOperation = {'a_faire': 0, 'en_cours': 1, 'terminee': 2};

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

  factory LigneEnvoyee.fromJson(Map<String, dynamic> j) =>
      LigneEnvoyee(seq: j['seq'] as int, table: j['table'] as String, donnees: Map<String, Object?>.from(j['donnees'] as Map));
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
    'rejetees': [
      for (final r in rejetees) {'seq': r.seq, 'raison': r.raison.name},
    ],
    'versionsServeur': versionsServeur,
  };

  factory ResultatEnvoi.fromJson(Map<String, dynamic> j) => ResultatEnvoi(
    acceptees: [for (final s in j['acceptees'] as List) s as int],
    rejetees: [
      for (final r in j['rejetees'] as List) RejetEnvoi((r as Map)['seq'] as int, RaisonRejet.values.byName(r['raison'] as String)),
    ],
    versionsServeur: {
      for (final e in (j['versionsServeur'] as Map<String, dynamic>).entries)
        e.key: [for (final r in e.value as List) Map<String, Object?>.from(r as Map)],
    },
  );
}

/// Côté Serveur : applique les lignes reçues d'un appareil.
class RecepteurEnvois {
  RecepteurEnvois(this.db, {Horloge? horloge}) : reconciliation = ReconciliationServeur(db, horloge: horloge);
  final AppDatabase db;
  final ReconciliationServeur reconciliation;
  final _colonnes = <String, Set<String>>{};

  Future<Set<String>> _colonnesDe(String table) async =>
      _colonnes[table] ??= {for (final r in await db.customSelect('PRAGMA table_info($table)').get()) r.read<String>('name')};

  Future<ResultatEnvoi> appliquer(List<LigneEnvoyee> lignes, {required String appareilId, required String typeAppareil}) async {
    final acceptees = <int>[];
    final rejetees = <RejetEnvoi>[];
    final versions = <String, List<Map<String, Object?>>>{};
    // Parents avant enfants (clés étrangères actives sur le Serveur).
    final triees = [...lignes]
      ..sort((a, b) {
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
    // Ce qui a été fait hors ligne est recalculé et vérifié par le Serveur (conflits → bureau).
    final ok = acceptees.toSet();
    final faites = [
      for (final l in lignes)
        if (ok.contains(l.seq)) l,
    ];
    final affectations = <String>{
      for (final l in faites)
        if (l.table == 'affectation')
          l.donnees['id'] as String
        else if (l.table == 'pointage' && l.donnees['affectation_id'] is String)
          l.donnees['affectation_id'] as String,
    };
    final pieces = <String>{
      for (final l in faites)
        if (l.table == 'piece')
          l.donnees['id'] as String
        else if (l.table == 'operation' && l.donnees['piece_id'] is String)
          l.donnees['piece_id'] as String,
    };
    final livraisons = <String>{
      for (final l in faites)
        if (l.table == 'paiement' && l.donnees['livraison_id'] is String) l.donnees['livraison_id'] as String,
    };
    if (affectations.isNotEmpty || pieces.isNotEmpty || livraisons.isNotEmpty) {
      final retour = await reconciliation.apresEnvoi(
        affectationIds: affectations,
        pieceIds: pieces,
        livraisonIds: livraisons,
        appareilId: appareilId,
      );
      for (final e in retour.entries) {
        (versions[e.key] ??= []).addAll(e.value);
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
    if (t == 'historique' && ReglesEnvoi.historiqueIgnore(l.donnees, typeAppareil)) return null;
    final donneesRecues = {...l.donnees};
    if (existante != null && t == 'affectation' && (existante.data['statut'] == 'retiree' || existante.data['supprime'] == 1)) {
      // Retirée par le bureau : reste retirée (le travail fait est signalé, pas effacé).
      donneesRecues
        ..remove('statut')
        ..remove('supprime');
    }
    if (existante != null && t == 'operation' && typeAppareil == 'telephone') {
      // Une opération n'avance qu'en avant depuis un téléphone (retour : FIN annulée, vu par le Serveur).
      final avant = ReglesEnvoi._rangOperation[existante.data['statut']] ?? 0;
      final apres = ReglesEnvoi._rangOperation[donneesRecues['statut']] ?? 0;
      if (apres < avant) donneesRecues.remove('statut');
    }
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
      for (final e in donneesRecues.entries)
        if (e.key != 'rev' && (permises == null || permises.contains(e.key) || e.key == 'id')) e.key: e.value,
    };
    donnees['appareil_origine'] ??= appareilId;
    if (existante == null) {
      donnees['rev'] = 0; // la rev est donnée par le déclencheur du Serveur
      final cols = donnees.keys.toList();
      await db.customStatement('INSERT INTO $t (${cols.join(', ')}) VALUES (${List.filled(cols.length, '?').join(', ')})', [
        for (final c in cols) donnees[c],
      ]);
    } else {
      final cols = donnees.keys.where((c) => c != 'id' && c != 'created_at').toList();
      if (cols.isEmpty) return null;
      await db.customStatement('UPDATE $t SET ${cols.map((c) => '$c = ?').join(', ')} WHERE id = ?', [
        for (final c in cols) donnees[c],
        id,
      ]);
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

  /// Rang d'une table : parents avant enfants (le client avant ses commandes),
  /// pour qu'une ligne n'arrive jamais au Serveur avant celle dont elle dépend,
  /// même si le parent a été modifié après (B6, simulation 2026-12-16).
  static final String _ordreTables =
      'CASE nom_table ${[for (var i = 0; i < tablesSynchronisees.length; i++) "WHEN '${tablesSynchronisees[i]}' THEN $i"].join(' ')} ELSE ${tablesSynchronisees.length} END';

  /// Prochain lot : la version ACTUELLE de chaque ligne en attente, parents d'abord.
  /// [exclure] : lignes déjà reportées pendant ce cycle (réessayées au prochain).
  Future<List<LigneEnvoyee>> lot(int limite, {Set<int> exclure = const {}}) async {
    final entrees = await db
        .customSelect(
          'SELECT seq, nom_table, ligne_id FROM sync_file_attente '
          '${exclure.isEmpty ? '' : 'WHERE seq NOT IN (${exclure.join(', ')}) '}'
          'ORDER BY $_ordreTables, seq LIMIT ?',
          variables: [Variable.withInt(limite)],
          readsFrom: {db.syncFileAttente},
        )
        .get();
    final lignes = <LigneEnvoyee>[];
    final disparues = <int>[];
    for (final e in entrees) {
      final seq = e.read<int>('seq');
      final table = e.read<String>('nom_table');
      final r = await db
          .customSelect('SELECT * FROM $table WHERE id = ?', variables: [Variable.withString(e.read<String>('ligne_id'))])
          .getSingleOrNull();
      if (r == null) {
        disparues.add(seq);
      } else {
        lignes.add(LigneEnvoyee(seq: seq, table: table, donnees: Map<String, Object?>.from(r.data)));
      }
    }
    if (disparues.isNotEmpty) await (db.delete(db.syncFileAttente)..where((f) => f.seq.isIn(disparues))).go();
    return lignes;
  }

  /// Une ligne refusée pour une contrainte (parent pas encore arrivé…) n'est PAS
  /// perdue : elle reste dans la file et repart aux cycles suivants. Abandonnée
  /// (et comptée en rejet) seulement après [essaisContrainte] cycles.
  static const essaisContrainte = 10;

  /// Retire les entrées traitées (une ligne modifiée entre-temps a un nouveau
  /// `seq` et reste donc dans la file) ; compte les rejets. Renvoie les `seq`
  /// reportées (contrainte, réessayées au prochain cycle).
  Future<Set<int>> acquitter(ResultatEnvoi r) => db.transaction(() async {
    final reportees = <int>{};
    final abandonnees = <int>[];
    for (final x in r.rejetees.where((x) => x.raison == RaisonRejet.contrainte)) {
      final e = await (db.select(db.syncFileAttente)..where((f) => f.seq.equals(x.seq))).getSingleOrNull();
      if (e != null && e.tentatives + 1 < essaisContrainte) {
        await (db.update(
          db.syncFileAttente,
        )..where((f) => f.seq.equals(x.seq))).write(SyncFileAttenteCompanion(tentatives: Value(e.tentatives + 1)));
        reportees.add(x.seq);
      } else {
        abandonnees.add(x.seq);
      }
    }
    final faits = [
      ...r.acceptees,
      for (final x in r.rejetees)
        if (!reportees.contains(x.seq)) x.seq,
    ];
    if (faits.isNotEmpty) await (db.delete(db.syncFileAttente)..where((f) => f.seq.isIn(faits))).go();
    final definitifs = r.rejetees.length - reportees.length;
    if (definitifs > 0) {
      final avant = int.tryParse(await db.lireEtat('rejets_envoi') ?? '0') ?? 0;
      await db.ecrireEtat('rejets_envoi', '${avant + definitifs}');
    }
    return reportees;
  });
}
