import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import 'historique_repository.dart';

/// Appareils appairés au Serveur et leurs jetons d'accès.
class AppareilsRepository {
  AppareilsRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  Stream<List<Appareil>> surveiller() =>
      (db.select(db.appareils)
            ..where((a) => a.supprime.equals(false))
            ..orderBy([(a) => OrderingTerm.desc(a.actif), (a) => OrderingTerm.asc(a.nom)]))
          .watch();

  /// Le jeton est un secret aléatoire de 256 bits ; seul son SHA-256 est stocké.
  static String hacherJeton(String jeton) => sha256.convert(utf8.encode(jeton)).toString();

  static String nouveauJeton() {
    final r = Random.secure();
    return base64Url.encode(List.generate(32, (_) => r.nextInt(256))).replaceAll('=', '');
  }

  /// Enregistre (ou ré-enregistre) le Serveur lui-même.
  Future<void> enregistrerServeur({required String appareilId, required String nom, required String version}) async {
    final existant = await (db.select(db.appareils)..where((a) => a.id.equals(appareilId))).getSingleOrNull();
    final now = horloge.maintenant();
    if (existant == null) {
      await db
          .into(db.appareils)
          .insert(
            AppareilsCompanion.insert(
              id: Value(appareilId),
              type: 'serveur',
              nom: nom,
              versionApp: Value(version),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(appareilId),
            ),
          );
    } else if (existant.versionApp != version) {
      await (db.update(
        db.appareils,
      )..where((a) => a.id.equals(appareilId))).write(AppareilsCompanion(versionApp: Value(version), updatedAt: Value(now)));
    }
  }

  /// Crée l'appareil et renvoie son jeton en clair (transmis une seule fois).
  Future<String> appairer({required String appareilId, required String type, required String nom, String? version}) async {
    final jeton = nouveauJeton();
    final now = horloge.maintenant();
    await db
        .into(db.appareils)
        .insertOnConflictUpdate(
          AppareilsCompanion.insert(
            id: Value(appareilId),
            type: type,
            nom: nom,
            jetonHash: Value(hacherJeton(jeton)),
            versionApp: Value(version),
            actif: const Value(true),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(appareilId),
          ),
        );
    await historique.journaliser(
      acteur: Acteur(appareilId: appareilId),
      entite: 'appareil',
      entiteId: appareilId,
      action: 'appairage',
      type: 'systeme',
      details: {'type': type, 'nom': nom},
    );
    return jeton;
  }

  /// Renvoie l'appareil si le jeton est valide ET l'appareil actif.
  Future<Appareil?> authentifier(String appareilId, String jeton) async {
    final a = await (db.select(db.appareils)..where((x) => x.id.equals(appareilId) & x.supprime.equals(false))).getSingleOrNull();
    if (a == null || !a.actif || a.jetonHash == null) return null;
    return a.jetonHash == hacherJeton(jeton) ? a : null;
  }

  /// Note la dernière synchronisation (sans créer de révision : voir `colonnesSansRevision`).
  Future<void> noterSynchro(String appareilId, {String? version}) async {
    await (db.update(
      db.appareils,
    )..where((a) => a.id.equals(appareilId))).write(AppareilsCompanion(derniereSynchro: Value(horloge.maintenant())));
    if (version != null) {
      await (db.update(db.appareils)..where((a) => a.id.equals(appareilId) & (a.versionApp.isNull() | a.versionApp.equals(version).not())))
          .write(AppareilsCompanion(versionApp: Value(version)));
    }
  }

  Future<void> definirActif(String appareilId, bool actif, {required Acteur acteur}) async {
    await (db.update(
      db.appareils,
    )..where((a) => a.id.equals(appareilId))).write(AppareilsCompanion(actif: Value(actif), updatedAt: Value(horloge.maintenant())));
    await historique.journaliser(acteur: acteur, entite: 'appareil', entiteId: appareilId, action: actif ? 'activation' : 'desactivation');
  }

  Future<int> nombreAppairesActifs() async {
    final c = db.appareils.id.count();
    final q = db.selectOnly(db.appareils)
      ..addColumns([c])
      ..where(db.appareils.actif.equals(true) & db.appareils.supprime.equals(false) & db.appareils.type.isNotValue('serveur'));
    return (await q.getSingle()).read(c) ?? 0;
  }
}
