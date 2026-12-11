import 'package:drift/drift.dart';

import '../../core/config/app_config.dart';
import '../../core/security/hachage.dart';
import '../../core/util/horloge.dart';
import '../../data/db/database.dart';
import '../../data/repositories/historique_repository.dart';
import '../../data/repositories/roles_repository.dart';
import '../../data/repositories/utilisateurs_repository.dart';
import '../permissions.dart';

/// Utilisateur connecté et ses droits effectifs.
class Session {
  const Session({required this.utilisateur, required this.permissions});
  final Utilisateur utilisateur;
  final Permissions permissions;

  String get id => utilisateur.id;
}

sealed class ResultatConnexion {
  const ResultatConnexion();
}

class ConnexionReussie extends ResultatConnexion {
  const ConnexionReussie(this.session);
  final Session session;
}

class ConnexionRefusee extends ResultatConnexion {
  const ConnexionRefusee({this.essaisRestants});
  final int? essaisRestants;
}

class CompteVerrouille extends ResultatConnexion {
  const CompteVerrouille(this.jusqua, this.maintenant);
  final DateTime jusqua;
  final DateTime maintenant;
  int get minutesRestantes => (jusqua.difference(maintenant).inSeconds / 60).ceil().clamp(1, 1 << 30);
}

class CompteArchive extends ResultatConnexion {
  const CompteArchive();
}

/// Connexion : mot de passe sur PC, PIN sur téléphone (§ 7 Sécurité).
///
/// Après [AppConfig.echecsAvantVerrouillage] échecs, le compte est verrouillé
/// [AppConfig.dureeVerrouillage] ; le responsable peut lever le verrouillage en
/// réinitialisant le secret. Le compteur est stocké en base (survit au redémarrage).
class AuthService {
  AuthService({
    required this.db,
    required this.utilisateurs,
    required this.roles,
    required this.historique,
    Hachage? hachage,
    Horloge? horloge,
  })  : hachage = hachage ?? const Hachage(),
        horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final UtilisateursRepository utilisateurs;
  final RolesRepository roles;
  final HistoriqueRepository historique;
  final Hachage hachage;
  final Horloge horloge;

  Future<ResultatConnexion> connexionMotDePasse(String identifiant, String motDePasse, {String? appareilId}) async {
    final u = await utilisateurs.parIdentifiant(identifiant);
    // Même réponse que pour un mauvais mot de passe : ne révèle pas quels identifiants existent.
    if (u == null || u.motDePasseHash == null) return const ConnexionRefusee();
    return _verifier(u, motDePasse, u.motDePasseHash, 'pc', appareilId);
  }

  Future<ResultatConnexion> connexionPin(String utilisateurId, String pin, {String? appareilId}) async {
    final u = await (db.select(db.utilisateurs)..where((x) => x.id.equals(utilisateurId))).getSingleOrNull();
    if (u == null || u.supprime || u.pinHash == null) return const ConnexionRefusee();
    return _verifier(u, pin, u.pinHash, 'pin', appareilId);
  }

  Future<ResultatConnexion> _verifier(Utilisateur u, String secret, String? hash, String canal, String? appareilId) async {
    final now = horloge.maintenant();
    if (!u.actif) return const CompteArchive();
    if (u.verrouilleJusqua != null && u.verrouilleJusqua!.isAfter(now)) {
      return CompteVerrouille(u.verrouilleJusqua!, now);
    }
    final ok = await hachage.verifier(secret, hash);
    if (!ok) {
      final echecs = u.echecsConnexion + 1;
      final verrouiller = echecs >= AppConfig.echecsAvantVerrouillage;
      await (db.update(db.utilisateurs)..where((x) => x.id.equals(u.id))).write(UtilisateursCompanion(
            echecsConnexion: Value(verrouiller ? 0 : echecs),
            verrouilleJusqua: verrouiller ? Value(now.add(AppConfig.dureeVerrouillage)) : const Value.absent(),
          ));
      if (verrouiller) {
        await historique.journaliser(
          acteur: Acteur(appareilId: appareilId),
          entite: 'session',
          entiteId: u.id,
          action: 'verrouillage',
          type: 'systeme',
          details: {'canal': canal},
        );
        return CompteVerrouille(now.add(AppConfig.dureeVerrouillage), now);
      }
      return ConnexionRefusee(essaisRestants: AppConfig.echecsAvantVerrouillage - echecs);
    }
    await (db.update(db.utilisateurs)..where((x) => x.id.equals(u.id))).write(UtilisateursCompanion(
          echecsConnexion: const Value(0),
          verrouilleJusqua: const Value(null),
          derniereConnexion: Value(now),
        ));
    await historique.journaliser(
      acteur: Acteur(utilisateurId: u.id, appareilId: appareilId),
      entite: 'session',
      entiteId: u.id,
      action: 'connexion',
      type: 'systeme',
      details: {'canal': canal},
    );
    final perms = await roles.permissionsDe(u.id);
    final frais = await (db.select(db.utilisateurs)..where((x) => x.id.equals(u.id))).getSingle();
    return ConnexionReussie(Session(utilisateur: frais, permissions: perms));
  }
}
