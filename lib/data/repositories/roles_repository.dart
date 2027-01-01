import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../domain/acces.dart';
import '../../domain/permissions.dart';
import '../db/database.dart';
import 'historique_repository.dart';

class RoleAvecUsage {
  const RoleAvecUsage(this.role, this.utilisateursActifs);
  final Role role;
  final int utilisateursActifs;
  Permissions get permissions => Permissions.fromJson(role.permissions);
  ModeleRole? get modele => ModeleRole.depuisCode(role.modele);
}

enum ResultatSuppressionRole { supprime, archive, encoreUtilise, systeme }

class RolesRepository {
  RolesRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  Stream<List<RoleAvecUsage>> surveillerRoles() {
    final q = db.customSelect(
      '''
SELECT r.*, (SELECT COUNT(*) FROM utilisateur_role ur JOIN utilisateur u ON u.id = ur.utilisateur_id
             WHERE ur.role_id = r.id AND ur.supprime = 0 AND u.actif = 1 AND u.supprime = 0) AS nb
FROM role r WHERE r.supprime = 0 AND r.actif = 1
ORDER BY r.systeme DESC, r.created_at''',
      readsFrom: {db.roles, db.utilisateurRoles, db.utilisateurs},
    );
    return q.watch().map((rows) => rows.map((r) => RoleAvecUsage(db.roles.map(r.data), r.read<int>('nb'))).toList());
  }

  Future<List<Role>> rolesActifs() =>
      (db.select(db.roles)
            ..where((r) => r.supprime.equals(false) & r.actif.equals(true))
            ..orderBy([(r) => OrderingTerm.desc(r.systeme), (r) => OrderingTerm.asc(r.createdAt)]))
          .get();

  Future<Role?> roleSysteme() => (db.select(db.roles)..where((r) => r.systeme.equals(true) & r.supprime.equals(false))).getSingleOrNull();

  /// Réglages propres à la personne (écrans du téléphone, exceptions sur PC).
  Future<AccesPersonne> accesDe(String utilisateurId) async {
    final u = await (db.select(db.utilisateurs)..where((u) => u.id.equals(utilisateurId))).getSingleOrNull();
    return AccesPersonne.fromJson(u?.acces);
  }

  /// Écrans du bureau ouverts à cette personne sur téléphone ; aucun si le compte est désactivé.
  Future<Map<EcranTelephone, Niveau>> ecransTelephoneDe(String utilisateurId) async {
    final u = await (db.select(db.utilisateurs)..where((u) => u.id.equals(utilisateurId))).getSingleOrNull();
    if (u == null || !u.actif || u.supprime) return const {};
    return AccesPersonne.fromJson(u.acces).ecransTelephone(await permissionsDesRoles(utilisateurId));
  }

  /// Permissions effectives d'un utilisateur sur PC = ses rôles actifs, puis ses réglages propres.
  Future<Permissions> permissionsDe(String utilisateurId) async =>
      (await accesDe(utilisateurId)).appliquer(await permissionsDesRoles(utilisateurId));

  /// Union des rôles actifs, sans les réglages de la personne.
  Future<Permissions> permissionsDesRoles(String utilisateurId) async {
    final rows =
        await (db.select(db.roles).join([innerJoin(db.utilisateurRoles, db.utilisateurRoles.roleId.equalsExp(db.roles.id))])..where(
              db.utilisateurRoles.utilisateurId.equals(utilisateurId) &
                  db.utilisateurRoles.supprime.equals(false) &
                  db.roles.supprime.equals(false) &
                  db.roles.actif.equals(true),
            ))
            .get();
    return Permissions.unionDe(
      rows.map((r) {
        final role = r.readTable(db.roles);
        return role.systeme ? Permissions.tout : Permissions.fromJson(role.permissions);
      }),
    );
  }

  Future<String> creer({required String nom, required Permissions permissions, required Acteur acteur}) async {
    final now = horloge.maintenant();
    final role = await db
        .into(db.roles)
        .insertReturning(
          RolesCompanion.insert(
            nom: Value(nom.trim()),
            permissions: Value(permissions.toJson()),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await historique.journaliser(
      acteur: acteur,
      entite: 'role',
      entiteId: role.id,
      action: 'creation',
      type: 'creation',
      details: {'nom': nom},
    );
    return role.id;
  }

  /// Modifie nom et permissions. Le rôle système garde toujours tous ses droits.
  Future<void> modifier({required String roleId, String? nom, Permissions? permissions, required Acteur acteur}) async {
    final role = await (db.select(db.roles)..where((r) => r.id.equals(roleId))).getSingle();
    await (db.update(db.roles)..where((r) => r.id.equals(roleId))).write(
      RolesCompanion(
        nom: nom == null ? const Value.absent() : Value(nom.trim().isEmpty ? null : nom.trim()),
        permissions: (permissions == null || role.systeme) ? const Value.absent() : Value(permissions.toJson()),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'role',
      entiteId: roleId,
      action: 'modification',
      details: {'nom': ?nom, if (permissions != null && !role.systeme) 'permissions': permissions.toJson()},
    );
  }

  /// Annule [supprimer].
  Future<void> reactiver(String roleId, {required Acteur acteur}) => db.transaction(() async {
    await (db.update(db.roles)..where((r) => r.id.equals(roleId))).write(
      RolesCompanion(
        actif: const Value(true),
        supprime: const Value(false),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'role', entiteId: roleId, action: 'reactivation');
  });

  /// Supprime un rôle jamais attribué ; archive un rôle déjà utilisé par le passé.
  Future<ResultatSuppressionRole> supprimer({required String roleId, required Acteur acteur}) async {
    return db.transaction(() async {
      final role = await (db.select(db.roles)..where((r) => r.id.equals(roleId))).getSingle();
      if (role.systeme) return ResultatSuppressionRole.systeme;
      final liens = await (db.select(db.utilisateurRoles)..where((l) => l.roleId.equals(roleId) & l.supprime.equals(false))).get();
      if (liens.isNotEmpty) {
        final actifs = await (db.select(
          db.utilisateurs,
        )..where((u) => u.id.isIn(liens.map((l) => l.utilisateurId)) & u.actif.equals(true) & u.supprime.equals(false))).get();
        if (actifs.isNotEmpty) return ResultatSuppressionRole.encoreUtilise;
      }
      final now = horloge.maintenant();
      final archiver = liens.isNotEmpty;
      await (db.update(db.roles)..where((r) => r.id.equals(roleId))).write(
        RolesCompanion(
          actif: const Value(false),
          supprime: Value(!archiver),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      await historique.journaliser(acteur: acteur, entite: 'role', entiteId: roleId, action: archiver ? 'archivage' : 'suppression');
      return archiver ? ResultatSuppressionRole.archive : ResultatSuppressionRole.supprime;
    });
  }
}
