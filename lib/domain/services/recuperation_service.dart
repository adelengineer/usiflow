import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/security/hachage.dart';
import '../../core/util/horloge.dart';
import '../../data/db/database.dart';
import '../../data/repositories/historique_repository.dart';
import '../../data/repositories/utilisateurs_repository.dart';

enum ErreurRecuperation { codeInvalide, codeExpire, tropDEssais, motDePasseCourt, pasAdministrateur }

class RecuperationException implements Exception {
  const RecuperationException(this.erreur);
  final ErreurRecuperation erreur;
  @override
  String toString() => 'RecuperationException($erreur)';
}

/// Récupération d'un compte administrateur sur le PC Serveur, sans être connecté.
///
/// Preuve d'accès : un code à usage unique est écrit dans un fichier du dossier
/// de données de l'application. Seule une personne qui ouvre ce dossier avec le
/// compte Windows du Serveur peut le lire. Le code expire après [validite] et
/// est annulé après [essaisMax] erreurs. Chaque réinitialisation est journalisée.
class RecuperationService {
  RecuperationService({
    required this.dossier,
    required this.db,
    required this.utilisateurs,
    required this.historique,
    Hachage? hachage,
    Horloge? horloge,
    Random? aleatoire,
  }) : hachage = hachage ?? const Hachage(),
       horloge = horloge ?? const HorlogeSysteme(),
       _aleatoire = aleatoire ?? Random.secure();

  static const nomFichier = 'CODE-RECUPERATION-USIFLOW.txt';
  static const validite = Duration(minutes: 15);
  static const essaisMax = 5;

  final Directory dossier;
  final AppDatabase db;
  final UtilisateursRepository utilisateurs;
  final HistoriqueRepository historique;
  final Hachage hachage;
  final Horloge horloge;
  final Random _aleatoire;

  String? _code;
  DateTime? _expire;
  int _essais = 0;
  bool _verifie = false;

  File get fichier => File('${dossier.path}${Platform.pathSeparator}$nomFichier');

  /// Crée un nouveau code (remplace le précédent) et l'écrit dans [fichier].
  Future<File> genererCode() async {
    final code = List.generate(8, (_) => _aleatoire.nextInt(10)).join();
    _code = code;
    _expire = horloge.maintenant().add(validite);
    _essais = 0;
    _verifie = false;
    await dossier.create(recursive: true);
    await fichier.writeAsString(
      'UsiFlow — code de récupération / رمز الاسترجاع\r\n\r\n'
      '$code\r\n\r\n'
      'Valable ${validite.inMinutes} min. Ne le donnez à personne.\r\n'
      'صالح ${validite.inMinutes} دقيقة. لا تعطه لأحد.\r\n',
      flush: true,
    );
    return fichier;
  }

  /// Vérifie le code saisi. Renvoie la liste des administrateurs à réinitialiser.
  Future<List<Utilisateur>> verifierCode(String saisi) async {
    final code = _code;
    if (code == null) throw const RecuperationException(ErreurRecuperation.codeInvalide);
    if (horloge.maintenant().isAfter(_expire!)) {
      await annuler();
      throw const RecuperationException(ErreurRecuperation.codeExpire);
    }
    if (saisi.replaceAll(RegExp(r'\s'), '') != code) {
      _essais++;
      if (_essais >= essaisMax) {
        await annuler();
        throw const RecuperationException(ErreurRecuperation.tropDEssais);
      }
      throw const RecuperationException(ErreurRecuperation.codeInvalide);
    }
    _verifie = true;
    return utilisateurs.administrateursActifs();
  }

  /// Nouveau mot de passe pour un administrateur ; lève aussi le verrouillage.
  Future<void> reinitialiser(String utilisateurId, String nouveauMotDePasse) async {
    if (!_verifie || _code == null || horloge.maintenant().isAfter(_expire!)) {
      throw const RecuperationException(ErreurRecuperation.codeExpire);
    }
    if (!ReglesSecrets.motDePasseValide(nouveauMotDePasse)) {
      throw const RecuperationException(ErreurRecuperation.motDePasseCourt);
    }
    final admins = await utilisateurs.administrateursActifs();
    if (!admins.any((u) => u.id == utilisateurId)) {
      throw const RecuperationException(ErreurRecuperation.pasAdministrateur);
    }
    final hash = await hachage.hacherMotDePasse(nouveauMotDePasse);
    final now = horloge.maintenant();
    await (db.update(db.utilisateurs)..where((u) => u.id.equals(utilisateurId))).write(
      UtilisateursCompanion(
        motDePasseHash: Value(hash),
        echecsConnexion: const Value(0),
        verrouilleJusqua: const Value(null),
        updatedAt: Value(now),
      ),
    );
    await historique.journaliser(
      acteur: Acteur.systeme,
      entite: 'utilisateur',
      entiteId: utilisateurId,
      action: 'recuperation_mot_de_passe',
      type: 'systeme',
    );
    await annuler();
  }

  /// Oublie le code et supprime le fichier.
  Future<void> annuler() async {
    _code = null;
    _expire = null;
    _verifie = false;
    _essais = 0;
    try {
      if (await fichier.exists()) await fichier.delete();
    } on FileSystemException {
      // Fichier déjà supprimé ou verrouillé : le code est oublié quand même.
    }
  }
}
