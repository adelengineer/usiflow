part of '../atelier_repository.dart';

/// Pointage fait par le bureau à la place de l'ouvrier (pas de téléphone, téléphone éteint
/// ou en panne) : les heures sont choisies par le bureau, le temps appartient à l'ouvrier,
/// et la ligne garde qui l'a saisie (`source` = `pc`, `saisi_par_id`).
extension PointageBureau on AtelierRepository {
  /// Ce que le bureau a saisi l'emporte sur un téléphone resté hors ligne (voir ReconciliationServeur).
  static const sourcePc = 'pc';

  /// Heure choisie : pas dans le futur, pas avant le dernier pointage de ce travail.
  Future<void> _verifierHeure(String affectationId, DateTime heure) async {
    if (heure.isAfter(horloge.maintenant())) throw const FluxException(ErreurFlux.horodatageInvalide);
    final r = await db
        .customSelect(
          'SELECT MAX(horodatage) AS h FROM pointage WHERE affectation_id = ?1 AND supprime = 0',
          variables: [Variable.withString(affectationId)],
        )
        .getSingle();
    final h = r.readNullable<String>('h');
    if (h != null && heure.isBefore(DateTime.parse(h))) throw const FluxException(ErreurFlux.horodatageInvalide);
  }

  Future<void> _tracer(Affectation a, String type, DateTime heure, Acteur acteur) async {
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    await historique.journaliser(
      acteur: acteur,
      entite: 'affectation',
      entiteId: a.id,
      pieceId: op.pieceId,
      action: 'pointage_bureau',
      details: {'type': type, 'heure': heure.toIso8601String(), 'operation': op.description},
    );
  }

  /// L'ouvrier apprend sur son téléphone que le bureau a arrêté ou terminé son travail.
  Future<void> _prevenir(Affectation a, String type, Acteur acteur, {String? texte}) async {
    if (a.ouvrierId == null || a.ouvrierId == acteur.utilisateurId) return;
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    await notifications.envoyer(
      type: type,
      destinataireId: a.ouvrierId,
      pieceId: op.pieceId,
      affectationId: a.id,
      texte: texte ?? op.description,
      acteur: acteur,
    );
  }

  /// DÉBUT (ou REPRISE après une pause) depuis le PC.
  Future<void> demarrerBureau(String affectationId, {required DateTime heure, required Acteur acteur}) => db.transaction(() async {
    await _verifierHeure(affectationId, heure);
    final reprise = await _dernier(affectationId) == 'pause';
    await debut(affectationId, acteur: acteur, horodatage: heure, saisie: true, source: sourcePc);
    await _tracer(await _affectation(affectationId), reprise ? 'reprise' : 'debut', heure, acteur);
  });

  /// PAUSE depuis le PC : arrête le temps, la pièce reste sur la machine.
  Future<void> pauseBureau(String affectationId, {required DateTime heure, required String motifId, required Acteur acteur}) =>
      db.transaction(() async {
        await _verifierHeure(affectationId, heure);
        await pause(affectationId, motifId: motifId, acteur: acteur, horodatage: heure, saisie: true, source: sourcePc);
        final a = await _affectation(affectationId);
        await _tracer(a, 'pause', heure, acteur);
        await _prevenir(a, TypeNotification.bureauPause, acteur);
      });

  /// FIN depuis le PC : arrête le temps à [heure] avec la quantité faite. Quand toutes les
  /// opérations sont finies, la pièce passe à l'étape suivante (comme FIN sur le téléphone).
  Future<void> terminerBureau(
    String affectationId, {
    required DateTime heure,
    required int quantite,
    int rebut = 0,
    String? motifRebut,
    bool forcer = false,
    required Acteur acteur,
  }) => db.transaction(() async {
    await _verifierHeure(affectationId, heure);
    await fin(
      affectationId,
      quantite: quantite,
      rebut: rebut,
      motifRebut: motifRebut,
      horodatage: heure,
      saisie: true,
      source: sourcePc,
      forcer: forcer,
      acteur: acteur,
    );
    final a = await _affectation(affectationId);
    final op = await (db.select(db.operations)..where((o) => o.id.equals(a.operationId))).getSingle();
    await _prevenir(a, TypeNotification.bureauFin, acteur, texte: '${op.description} · ×$quantite');
  });
}
