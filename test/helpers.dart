import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/roles_repository.dart';
import 'package:usiflow/data/repositories/utilisateurs_repository.dart';
import 'package:usiflow/domain/services/auth_service.dart';

/// Base en mémoire. [serveur] = données initiales + révisions actives.
Future<AppDatabase> baseDeTest({bool serveur = true}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(NativeDatabase.memory(), clesEtrangeres: serveur);
  if (serveur) await db.activerModeServeur();
  return db;
}

/// Ensemble des services sur une base de test.
class Contexte {
  Contexte(this.db, {DateTime? maintenant}) : horloge = HorlogeFixe(maintenant ?? DateTime.utc(2026, 12, 11, 9)) {
    historique = HistoriqueRepository(db, horloge: horloge);
    roles = RolesRepository(db, historique, horloge: horloge);
    utilisateurs = UtilisateursRepository(db, historique, roles, hachage: const Hachage.rapide(), horloge: horloge);
    auth = AuthService(
      db: db,
      utilisateurs: utilisateurs,
      roles: roles,
      historique: historique,
      hachage: const Hachage.rapide(),
      horloge: horloge,
    );
  }

  final AppDatabase db;
  final HorlogeFixe horloge;
  late final HistoriqueRepository historique;
  late final RolesRepository roles;
  late final UtilisateursRepository utilisateurs;
  late final AuthService auth;

  static Future<Contexte> creer({bool serveur = true}) async => Contexte(await baseDeTest(serveur: serveur));

  Future<String> roleId(String modele) async => (await (db.select(db.roles)..where((r) => r.modele.equals(modele))).getSingle()).id;

  /// Crée le responsable « admin / secret123 » (PIN 1234).
  Future<String> creerAdmin({String identifiant = 'admin'}) async => utilisateurs.creer(
    SaisieUtilisateur(
      nom: 'Adel Responsable',
      identifiant: identifiant,
      motDePasse: 'secret123',
      pin: '1234',
      roleIds: {await roleId('responsable')},
    ),
    acteur: Acteur.systeme,
  );

  Future<String> creerOuvrier(String nom, {String pin = '4321'}) async => utilisateurs.creer(
    SaisieUtilisateur(nom: nom, pin: pin, roleIds: {await roleId('ouvrier')}),
    acteur: Acteur.systeme,
  );
}
