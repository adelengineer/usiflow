import 'package:drift/drift.dart';

import '../../core/security/hachage.dart';
import '../../core/util/horloge.dart';
import '../../domain/acces.dart';
import '../../domain/permissions.dart';
import '../db/database.dart';
import 'historique_repository.dart';
import 'roles_repository.dart';

/// Utilisateur + ses rôles (pour les listes et formulaires).
class UtilisateurDetail {
  const UtilisateurDetail(this.utilisateur, this.roles);
  final Utilisateur utilisateur;
  final List<Role> roles;

  bool get aPin => utilisateur.pinHash != null;
  bool get aMotDePasse => utilisateur.motDePasseHash != null;
  bool get estAdmin => roles.any((r) => r.systeme || Permissions.fromJson(r.permissions).estAdmin);
}

/// Données saisies dans le formulaire utilisateur. Les secrets sont en clair
/// ici uniquement le temps d'être hachés ; null = ne pas changer.
class SaisieUtilisateur {
  const SaisieUtilisateur({
    required this.nom,
    this.identifiant,
    this.motDePasse,
    this.pin,
    this.fonction,
    this.langue = 'fr',
    this.fichePapierDefaut = false,
    required this.roleIds,
  });
  final String nom;
  final String? identifiant;
  final String? motDePasse;
  final String? pin;
  final String? fonction;
  final String langue;
  final bool fichePapierDefaut;
  final Set<String> roleIds;
}

enum ErreurUtilisateur {
  nomVide,
  identifiantPris,
  motDePasseCourt,
  pinInvalide,
  aucunAcces,
  motDePasseSansIdentifiant,
  aucunRole,
  dernierAdmin,
  soiMeme,
}

class UtilisateurException implements Exception {
  const UtilisateurException(this.erreur);
  final ErreurUtilisateur erreur;
  @override
  String toString() => 'UtilisateurException(${erreur.name})';
}

enum ResultatRetrait { supprime, archive }

/// Gestion des utilisateurs avec les règles du cahier des charges :
/// * nombre illimité ;
/// * sans historique → supprimé ; avec historique → archivé (§ 4) ;
/// * impossible de retirer le dernier responsable actif (§ 7 Sécurité).
class UtilisateursRepository {
  UtilisateursRepository(this.db, this.historique, this.roles, {Hachage? hachage, Horloge? horloge})
    : hachage = hachage ?? const Hachage(),
      horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final HistoriqueRepository historique;
  final RolesRepository roles;
  final Hachage hachage;
  final Horloge horloge;

  static String normaliserIdentifiant(String s) => s.trim().toLowerCase();

  Stream<List<UtilisateurDetail>> surveiller({bool inclureArchives = false}) {
    final q =
        db.select(db.utilisateurs).join([
            leftOuterJoin(
              db.utilisateurRoles,
              db.utilisateurRoles.utilisateurId.equalsExp(db.utilisateurs.id) & db.utilisateurRoles.supprime.equals(false),
            ),
            leftOuterJoin(db.roles, db.roles.id.equalsExp(db.utilisateurRoles.roleId)),
          ])
          ..where(db.utilisateurs.supprime.equals(false) & (inclureArchives ? const Constant(true) : db.utilisateurs.actif.equals(true)))
          ..orderBy([OrderingTerm.desc(db.utilisateurs.actif), OrderingTerm.asc(db.utilisateurs.nom)]);
    return q.watch().map(_regrouper);
  }

  Future<List<UtilisateurDetail>> lister({bool inclureArchives = false}) => surveiller(inclureArchives: inclureArchives).first;

  List<UtilisateurDetail> _regrouper(List<TypedResult> rows) {
    final ordre = <String>[];
    final users = <String, Utilisateur>{};
    final rolesPar = <String, List<Role>>{};
    for (final r in rows) {
      final u = r.readTable(db.utilisateurs);
      if (!users.containsKey(u.id)) {
        ordre.add(u.id);
        users[u.id] = u;
        rolesPar[u.id] = [];
      }
      final role = r.readTableOrNull(db.roles);
      if (role != null && role.actif && !role.supprime) rolesPar[u.id]!.add(role);
    }
    return [for (final id in ordre) UtilisateurDetail(users[id]!, rolesPar[id]!)];
  }

  Future<UtilisateurDetail?> detail(String id) async {
    final rows = await (db.select(db.utilisateurs).join([
      leftOuterJoin(
        db.utilisateurRoles,
        db.utilisateurRoles.utilisateurId.equalsExp(db.utilisateurs.id) & db.utilisateurRoles.supprime.equals(false),
      ),
      leftOuterJoin(db.roles, db.roles.id.equalsExp(db.utilisateurRoles.roleId)),
    ])..where(db.utilisateurs.id.equals(id))).get();
    final l = _regrouper(rows);
    return l.isEmpty ? null : l.first;
  }

  Future<Utilisateur?> parIdentifiant(String identifiant) => (db.select(
    db.utilisateurs,
  )..where((u) => u.identifiant.equals(normaliserIdentifiant(identifiant)) & u.supprime.equals(false))).getSingleOrNull();

  /// Comptes proposés sur l'écran de connexion du PC (actifs, avec identifiant et mot de passe).
  Stream<List<Utilisateur>> surveillerConnexionPc() =>
      (db.select(db.utilisateurs)
            ..where((u) => u.identifiant.isNotNull() & u.motDePasseHash.isNotNull() & u.actif.equals(true) & u.supprime.equals(false))
            ..orderBy([(u) => OrderingTerm.asc(u.nom)]))
          .watch();

  /// Utilisateurs proposés sur l'écran PIN du téléphone (actifs, avec PIN).
  Future<List<Utilisateur>> avecPin() =>
      (db.select(db.utilisateurs)
            ..where((u) => u.pinHash.isNotNull() & u.actif.equals(true) & u.supprime.equals(false))
            ..orderBy([(u) => OrderingTerm.asc(u.nom)]))
          .get();

  /// Téléphone : personnes sans PIN ici (le Serveur le garde, R9) mais avec un écran du bureau.
  Future<List<Utilisateur>> bureauSansPinLocal() async {
    final l =
        await (db.select(db.utilisateurs)
              ..where((u) => u.pinHash.isNull() & u.actif.equals(true) & u.supprime.equals(false))
              ..orderBy([(u) => OrderingTerm.asc(u.nom)]))
            .get();
    return [
      for (final u in l)
        if ((await roles.ecransTelephoneDe(u.id)).isNotEmpty) u,
    ];
  }

  Future<bool> existeAdministrateur() async => (await _adminsActifs()).isNotEmpty;

  /// Administrateurs actifs (récupération du mot de passe sur le Serveur).
  Future<List<Utilisateur>> administrateursActifs() async {
    final ids = await _adminsActifs();
    if (ids.isEmpty) return const [];
    return (db.select(db.utilisateurs)
          ..where((u) => u.id.isIn(ids))
          ..orderBy([(u) => OrderingTerm.asc(u.nom)]))
        .get();
  }

  /// Ids des utilisateurs actifs qui ont au moins un rôle administrateur.
  Future<Set<String>> _adminsActifs() async {
    final rows =
        await (db.select(db.utilisateurs).join([
              innerJoin(db.utilisateurRoles, db.utilisateurRoles.utilisateurId.equalsExp(db.utilisateurs.id)),
              innerJoin(db.roles, db.roles.id.equalsExp(db.utilisateurRoles.roleId)),
            ])..where(
              db.utilisateurs.actif.equals(true) &
                  db.utilisateurs.supprime.equals(false) &
                  db.utilisateurRoles.supprime.equals(false) &
                  db.roles.supprime.equals(false) &
                  db.roles.actif.equals(true),
            ))
            .get();
    return {
      for (final r in rows)
        if (r.readTable(db.roles).systeme || Permissions.fromJson(r.readTable(db.roles).permissions).estAdmin)
          r.readTable(db.utilisateurs).id,
    };
  }

  Future<bool> _rolesDonnentAdmin(Set<String> roleIds) async {
    if (roleIds.isEmpty) return false;
    final rs = await (db.select(db.roles)..where((r) => r.id.isIn(roleIds))).get();
    return rs.any((r) => r.systeme || Permissions.fromJson(r.permissions).estAdmin);
  }

  Future<bool> _ouvrierSeulement(Set<String> roleIds) async {
    final rs = await (db.select(db.roles)..where((r) => r.id.isIn(roleIds))).get();
    return rs.isNotEmpty && rs.every((r) => r.modele == 'ouvrier' && !Permissions.fromJson(r.permissions).estAdmin);
  }

  Future<void> _valider(SaisieUtilisateur s, {String? idExistant, Utilisateur? existant}) async {
    if (s.nom.trim().isEmpty) throw const UtilisateurException(ErreurUtilisateur.nomVide);
    if (s.roleIds.isEmpty) throw const UtilisateurException(ErreurUtilisateur.aucunRole);
    final ident = (s.identifiant == null || s.identifiant!.trim().isEmpty) ? null : normaliserIdentifiant(s.identifiant!);
    if (s.motDePasse != null && s.motDePasse!.isNotEmpty && !ReglesSecrets.motDePasseValide(s.motDePasse!)) {
      throw const UtilisateurException(ErreurUtilisateur.motDePasseCourt);
    }
    if (s.pin != null && s.pin!.isNotEmpty && !ReglesSecrets.pinValide(s.pin!)) {
      throw const UtilisateurException(ErreurUtilisateur.pinInvalide);
    }
    final auraMotDePasse = (s.motDePasse?.isNotEmpty ?? false) || (existant?.motDePasseHash != null);
    final auraPin = (s.pin?.isNotEmpty ?? false) || (existant?.pinHash != null);
    // Un ouvrier sans téléphone travaille avec la fiche papier : aucun accès à lui donner.
    if (!auraMotDePasse && !auraPin && !await _ouvrierSeulement(s.roleIds)) {
      throw const UtilisateurException(ErreurUtilisateur.aucunAcces);
    }
    if (auraMotDePasse && ident == null) throw const UtilisateurException(ErreurUtilisateur.motDePasseSansIdentifiant);
    if (ident != null) {
      final autre = await parIdentifiant(ident);
      if (autre != null && autre.id != idExistant) throw const UtilisateurException(ErreurUtilisateur.identifiantPris);
    }
  }

  Future<String> creer(SaisieUtilisateur s, {required Acteur acteur}) async {
    await _valider(s);
    final mdp = (s.motDePasse?.isNotEmpty ?? false) ? await hachage.hacherMotDePasse(s.motDePasse!) : null;
    final pin = (s.pin?.isNotEmpty ?? false) ? await hachage.hacherPin(s.pin!) : null;
    return db.transaction(() async {
      final now = horloge.maintenant();
      final u = await db
          .into(db.utilisateurs)
          .insertReturning(
            UtilisateursCompanion.insert(
              nom: s.nom.trim(),
              identifiant: Value(s.identifiant == null || s.identifiant!.trim().isEmpty ? null : normaliserIdentifiant(s.identifiant!)),
              motDePasseHash: Value(mdp),
              pinHash: Value(pin),
              fonction: Value(_vide(s.fonction)),
              langue: Value(s.langue),
              fichePapierDefaut: Value(s.fichePapierDefaut),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
      await _ecrireRoles(u.id, s.roleIds, acteur, now);
      await historique.journaliser(
        acteur: acteur,
        entite: 'utilisateur',
        entiteId: u.id,
        action: 'creation',
        type: 'creation',
        details: {'nom': u.nom, 'roles': s.roleIds.toList()},
      );
      return u.id;
    });
  }

  Future<void> modifier(String id, SaisieUtilisateur s, {required Acteur acteur}) async {
    final existant = await (db.select(db.utilisateurs)..where((u) => u.id.equals(id))).getSingle();
    await _valider(s, idExistant: id, existant: existant);
    // Protection : retirer le rôle admin au dernier administrateur actif est interdit.
    final admins = await _adminsActifs();
    if (admins.length == 1 && admins.contains(id) && !await _rolesDonnentAdmin(s.roleIds)) {
      throw const UtilisateurException(ErreurUtilisateur.dernierAdmin);
    }
    final mdp = (s.motDePasse?.isNotEmpty ?? false) ? await hachage.hacherMotDePasse(s.motDePasse!) : null;
    final pin = (s.pin?.isNotEmpty ?? false) ? await hachage.hacherPin(s.pin!) : null;
    await db.transaction(() async {
      final now = horloge.maintenant();
      await (db.update(db.utilisateurs)..where((u) => u.id.equals(id))).write(
        UtilisateursCompanion(
          nom: Value(s.nom.trim()),
          identifiant: Value(s.identifiant == null || s.identifiant!.trim().isEmpty ? null : normaliserIdentifiant(s.identifiant!)),
          motDePasseHash: mdp == null ? const Value.absent() : Value(mdp),
          pinHash: pin == null ? const Value.absent() : Value(pin),
          fonction: Value(_vide(s.fonction)),
          langue: Value(s.langue),
          fichePapierDefaut: Value(s.fichePapierDefaut),
          // Un secret réinitialisé par le responsable lève aussi le verrouillage.
          echecsConnexion: (mdp != null || pin != null) ? const Value(0) : const Value.absent(),
          verrouilleJusqua: (mdp != null || pin != null) ? const Value(null) : const Value.absent(),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      await _ecrireRoles(id, s.roleIds, acteur, now);
      await historique.journaliser(
        acteur: acteur,
        entite: 'utilisateur',
        entiteId: id,
        action: 'modification',
        details: {
          'nom': s.nom.trim(),
          'roles': s.roleIds.toList(),
          if (mdp != null) 'mot_de_passe': 'reinitialise',
          if (pin != null) 'pin': 'reinitialise',
        },
      );
    });
  }

  /// Ce que CETTE personne voit et modifie, sur PC et sur téléphone. L'ancien et le nouveau
  /// réglage restent dans l'historique.
  Future<void> definirAcces(String id, AccesPersonne acces, {required Acteur acteur}) => db.transaction(() async {
    final u = await (db.select(db.utilisateurs)..where((u) => u.id.equals(id))).getSingle();
    final nouveau = acces.toJson();
    if (u.acces == nouveau) return;
    await (db.update(db.utilisateurs)..where((x) => x.id.equals(id))).write(
      UtilisateursCompanion(acces: Value(nouveau), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'utilisateur',
      entiteId: id,
      action: 'acces',
      details: {'nom': u.nom, 'avant': u.acces, 'apres': nouveau},
    );
  });

  /// Synchronise les liens utilisateur ↔ rôle (marque supprime au lieu d'effacer).
  Future<void> _ecrireRoles(String userId, Set<String> roleIds, Acteur acteur, DateTime now) async {
    final actuels = await (db.select(db.utilisateurRoles)..where((l) => l.utilisateurId.equals(userId))).get();
    for (final l in actuels) {
      final garder = roleIds.contains(l.roleId);
      if (l.supprime == garder) {
        await (db.update(db.utilisateurRoles)..where((x) => x.id.equals(l.id))).write(
          UtilisateurRolesCompanion(supprime: Value(!garder), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
    }
    final existants = actuels.map((l) => l.roleId).toSet();
    for (final r in roleIds.difference(existants)) {
      await db
          .into(db.utilisateurRoles)
          .insert(
            UtilisateurRolesCompanion.insert(
              utilisateurId: userId,
              roleId: r,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
    }
  }

  /// Retire un utilisateur : suppression s'il n'a jamais travaillé, archivage sinon.
  Future<ResultatRetrait> retirer(String id, {required Acteur acteur}) async {
    if (acteur.utilisateurId == id) throw const UtilisateurException(ErreurUtilisateur.soiMeme);
    final admins = await _adminsActifs();
    if (admins.length == 1 && admins.contains(id)) throw const UtilisateurException(ErreurUtilisateur.dernierAdmin);
    final aTravaille = await historique.utilisateurATravaille(id);
    final now = horloge.maintenant();
    await db.transaction(() async {
      await (db.update(db.utilisateurs)..where((u) => u.id.equals(id))).write(
        UtilisateursCompanion(
          actif: const Value(false),
          // Suppression : marque de suppression propagée aux appareils, secrets effacés.
          supprime: Value(!aTravaille),
          pinHash: aTravaille ? const Value.absent() : const Value(null),
          motDePasseHash: aTravaille ? const Value.absent() : const Value(null),
          identifiant: aTravaille ? const Value.absent() : const Value(null),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      await historique.journaliser(acteur: acteur, entite: 'utilisateur', entiteId: id, action: aTravaille ? 'archivage' : 'suppression');
    });
    return aTravaille ? ResultatRetrait.archive : ResultatRetrait.supprime;
  }

  /// Annule [retirer] juste après : [avant] = le compte tel qu'il était (une suppression
  /// efface l'identifiant, le mot de passe et le PIN).
  Future<void> annulerRetrait(Utilisateur avant, {required Acteur acteur}) => db.transaction(() async {
    await (db.update(db.utilisateurs)..where((u) => u.id.equals(avant.id))).write(
      UtilisateursCompanion(
        actif: Value(avant.actif),
        supprime: const Value(false),
        identifiant: Value(avant.identifiant),
        motDePasseHash: Value(avant.motDePasseHash),
        pinHash: Value(avant.pinHash),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'utilisateur', entiteId: avant.id, action: 'reactivation');
  });

  Future<void> reactiver(String id, {required Acteur acteur}) async {
    await (db.update(db.utilisateurs)..where((u) => u.id.equals(id))).write(
      UtilisateursCompanion(
        actif: const Value(true),
        echecsConnexion: const Value(0),
        verrouilleJusqua: const Value(null),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'utilisateur', entiteId: id, action: 'reactivation');
  }

  /// Change la langue de l'interface d'un utilisateur (choix personnel).
  Future<void> changerLangue(String id, String langue) => (db.update(
    db.utilisateurs,
  )..where((u) => u.id.equals(id))).write(UtilisateursCompanion(langue: Value(langue), updatedAt: Value(horloge.maintenant())));

  static String? _vide(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
}
