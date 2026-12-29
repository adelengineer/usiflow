import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import 'historique_repository.dart';

/// Machine + ouvriers qui savent l'utiliser (utilisateur_machine).
class MachineDetail {
  const MachineDetail(this.machine, this.ouvriers);
  final Machine machine;
  final List<Utilisateur> ouvriers;

  bool get enPanne => machine.statut == MachinesRepository.statutEnPanne;
}

class SaisieMachine {
  const SaisieMachine({required this.nom, required this.type, this.commandeNum, this.tauxHoraire, required this.ouvrierIds});
  final String nom;
  final String type;

  /// Commande numérique (Fanuc, Siemens…) ; null = machine conventionnelle.
  final String? commandeNum;

  /// DA/h. Aucune valeur par défaut : saisi par l'atelier (sert à la tarification).
  final double? tauxHoraire;
  final Set<String> ouvrierIds;
}

enum ErreurMachine { nomVide, typeVide, nomPris, tauxNegatif }

class MachineException implements Exception {
  const MachineException(this.erreur);
  final ErreurMachine erreur;
  @override
  String toString() => 'MachineException(${erreur.name})';
}

enum ResultatRetraitMachine { supprimee, archivee }

/// Paramètres → Machines. Mêmes règles que pour les utilisateurs :
/// une machine qui a déjà servi (affectation, opération) est archivée, jamais effacée.
class MachinesRepository {
  MachinesRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  static const statutActive = 'active';
  static const statutEnPanne = 'en_panne';

  Stream<List<MachineDetail>> surveiller({bool inclureArchives = false}) {
    final q =
        db.select(db.machines).join([
            leftOuterJoin(
              db.utilisateurMachines,
              db.utilisateurMachines.machineId.equalsExp(db.machines.id) & db.utilisateurMachines.supprime.equals(false),
            ),
            leftOuterJoin(
              db.utilisateurs,
              db.utilisateurs.id.equalsExp(db.utilisateurMachines.utilisateurId) &
                  db.utilisateurs.supprime.equals(false) &
                  db.utilisateurs.actif.equals(true),
            ),
          ])
          ..where(db.machines.supprime.equals(false) & (inclureArchives ? const Constant(true) : db.machines.actif.equals(true)))
          ..orderBy([OrderingTerm.desc(db.machines.actif), OrderingTerm.asc(db.machines.nom), OrderingTerm.asc(db.utilisateurs.nom)]);
    return q.watch().map((rows) {
      final ordre = <String>[];
      final machines = <String, Machine>{};
      final ouvriers = <String, List<Utilisateur>>{};
      for (final r in rows) {
        final m = r.readTable(db.machines);
        if (!machines.containsKey(m.id)) {
          ordre.add(m.id);
          machines[m.id] = m;
          ouvriers[m.id] = [];
        }
        final u = r.readTableOrNull(db.utilisateurs);
        if (u != null) ouvriers[m.id]!.add(u);
      }
      return [for (final id in ordre) MachineDetail(machines[id]!, ouvriers[id]!)];
    });
  }

  Future<List<MachineDetail>> lister({bool inclureArchives = false}) => surveiller(inclureArchives: inclureArchives).first;

  /// Types déjà utilisés dans l'atelier (proposés à la saisie).
  Future<List<String>> typesUtilises() async {
    final rows = await db
        .customSelect('SELECT DISTINCT type FROM machine WHERE supprime = 0 ORDER BY type COLLATE NOCASE', readsFrom: {db.machines})
        .get();
    return [for (final r in rows) r.read<String>('type')];
  }

  /// Machines actives qu'un ouvrier sait utiliser.
  Future<Set<String>> machinesDe(String utilisateurId) async {
    final rows = await (db.select(
      db.utilisateurMachines,
    )..where((l) => l.utilisateurId.equals(utilisateurId) & l.supprime.equals(false))).get();
    return {for (final r in rows) r.machineId};
  }

  Future<void> _verifier(SaisieMachine s, {String? sauf}) async {
    if (s.nom.trim().isEmpty) throw const MachineException(ErreurMachine.nomVide);
    if (s.type.trim().isEmpty) throw const MachineException(ErreurMachine.typeVide);
    if (s.tauxHoraire != null && s.tauxHoraire! < 0) throw const MachineException(ErreurMachine.tauxNegatif);
    final meme = await db
        .customSelect(
          'SELECT id FROM machine WHERE supprime = 0 AND lower(trim(nom)) = lower(trim(?1)) AND id <> ?2 LIMIT 1',
          variables: [Variable.withString(s.nom), Variable.withString(sauf ?? '')],
        )
        .getSingleOrNull();
    if (meme != null) throw const MachineException(ErreurMachine.nomPris);
  }

  static String? _vide(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();

  Future<String> creer(SaisieMachine s, {required Acteur acteur}) => db.transaction(() async {
    await _verifier(s);
    final now = horloge.maintenant();
    final id =
        (await db
                .into(db.machines)
                .insertReturning(
                  MachinesCompanion.insert(
                    nom: s.nom.trim(),
                    type: s.type.trim(),
                    commandeNum: Value(_vide(s.commandeNum)),
                    tauxHoraire: Value(s.tauxHoraire),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    await _definirOuvriers(id, s.ouvrierIds, acteur);
    await historique.journaliser(
      acteur: acteur,
      entite: 'machine',
      entiteId: id,
      action: 'creation',
      type: 'creation',
      details: {'nom': s.nom.trim()},
    );
    return id;
  });

  Future<void> modifier(String id, SaisieMachine s, {required Acteur acteur}) => db.transaction(() async {
    await _verifier(s, sauf: id);
    await (db.update(db.machines)..where((m) => m.id.equals(id))).write(
      MachinesCompanion(
        nom: Value(s.nom.trim()),
        type: Value(s.type.trim()),
        commandeNum: Value(_vide(s.commandeNum)),
        tauxHoraire: Value(s.tauxHoraire),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await _definirOuvriers(id, s.ouvrierIds, acteur);
    await historique.journaliser(acteur: acteur, entite: 'machine', entiteId: id, action: 'modification');
  });

  /// En panne : la machine reste visible mais refuse les nouvelles affectations.
  Future<void> definirEnPanne(String id, bool enPanne, {required Acteur acteur}) => db.transaction(() async {
    await (db.update(db.machines)..where((m) => m.id.equals(id))).write(
      MachinesCompanion(
        statut: Value(enPanne ? statutEnPanne : statutActive),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'machine', entiteId: id, action: enPanne ? 'panne' : 'remise_en_service');
  });

  Future<bool> aServi(String id) async {
    final r = await db
        .customSelect(
          // Tout pointage passe par une affectation : une affectation suffit à dire « a servi ».
          'SELECT EXISTS(SELECT 1 FROM affectation WHERE machine_id = ?1) AS a',
          variables: [Variable.withString(id)],
        )
        .getSingle();
    return r.read<bool>('a');
  }

  Future<ResultatRetraitMachine> retirer(String id, {required Acteur acteur}) => db.transaction(() async {
    final servi = await aServi(id);
    final now = horloge.maintenant();
    await (db.update(db.machines)..where((m) => m.id.equals(id))).write(
      MachinesCompanion(
        actif: const Value(false),
        supprime: Value(!servi),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    if (!servi) await _definirOuvriers(id, const {}, acteur);
    await historique.journaliser(acteur: acteur, entite: 'machine', entiteId: id, action: servi ? 'archivage' : 'suppression');
    return servi ? ResultatRetraitMachine.archivee : ResultatRetraitMachine.supprimee;
  });

  /// Réactive une machine archivée, ou annule une suppression qui vient d'être faite
  /// ([ouvriers] : ceux qui y étaient habilités).
  Future<void> reactiver(String id, {required Acteur acteur, Set<String>? ouvriers}) => db.transaction(() async {
    await (db.update(db.machines)..where((m) => m.id.equals(id))).write(
      MachinesCompanion(
        actif: const Value(true),
        supprime: const Value(false),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    if (ouvriers != null) await _definirOuvriers(id, ouvriers, acteur);
    await historique.journaliser(acteur: acteur, entite: 'machine', entiteId: id, action: 'reactivation');
  });

  Future<void> _definirOuvriers(String machineId, Set<String> ouvrierIds, Acteur acteur) async {
    final actuels = await (db.select(db.utilisateurMachines)..where((l) => l.machineId.equals(machineId))).get();
    await _synchroniserLiens(
      actuels: {for (final l in actuels) l.utilisateurId: l},
      voulus: ouvrierIds,
      acteur: acteur,
      creer: (uid, now) => UtilisateurMachinesCompanion.insert(
        utilisateurId: uid,
        machineId: machineId,
        createdAt: Value(now),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
  }

  /// Machines d'un ouvrier (depuis la fiche utilisateur).
  Future<void> definirMachinesDe(String utilisateurId, Set<String> machineIds, {required Acteur acteur}) async {
    final actuels = await (db.select(db.utilisateurMachines)..where((l) => l.utilisateurId.equals(utilisateurId))).get();
    await _synchroniserLiens(
      actuels: {for (final l in actuels) l.machineId: l},
      voulus: machineIds,
      acteur: acteur,
      creer: (mid, now) => UtilisateurMachinesCompanion.insert(
        utilisateurId: utilisateurId,
        machineId: mid,
        createdAt: Value(now),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
  }

  /// Un lien retiré est marqué `supprime` (jamais effacé : la synchro le propage).
  Future<void> _synchroniserLiens({
    required Map<String, UtilisateurMachine> actuels,
    required Set<String> voulus,
    required Acteur acteur,
    required UtilisateurMachinesCompanion Function(String cle, DateTime now) creer,
  }) async {
    final now = horloge.maintenant();
    for (final e in actuels.entries) {
      final garder = voulus.contains(e.key);
      if (e.value.supprime == garder) {
        await (db.update(db.utilisateurMachines)..where((x) => x.id.equals(e.value.id))).write(
          UtilisateurMachinesCompanion(supprime: Value(!garder), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
    }
    for (final cle in voulus.difference(actuels.keys.toSet())) {
      await db.into(db.utilisateurMachines).insert(creer(cle, now));
    }
  }
}
