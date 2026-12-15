import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';

/// Qui agit, depuis quel appareil : joint à chaque ligne d'historique.
class Acteur {
  const Acteur({this.utilisateurId, this.appareilId});
  final String? utilisateurId;
  final String? appareilId;

  static const systeme = Acteur();
}

/// Journal des actions (ajout seulement).
class HistoriqueRepository {
  HistoriqueRepository(this.db, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final Horloge horloge;

  /// X3 — dernière action faite par QUELQU'UN D'AUTRE (autre utilisateur ou autre appareil)
  /// sur ces pièces / cette entité depuis [depuis] (ouverture d'une fenêtre de modification).
  Future<({String qui, DateTime quand})?> modifieeDepuis({
    List<String> pieceIds = const [],
    String? entiteId,
    required DateTime depuis,
    required Acteur moi,
  }) async {
    if (pieceIds.isEmpty && entiteId == null) return null;
    final ph = [for (var i = 0; i < pieceIds.length; i++) '?${i + 5}'].join(', ');
    final r = await db
        .customSelect(
          '''
SELECT h.horodatage AS h, IFNULL(u.nom, '—') AS qui FROM historique h LEFT JOIN utilisateur u ON u.id = h.utilisateur_id
WHERE julianday(h.horodatage) > julianday(?1)
  AND (${pieceIds.isEmpty ? '0' : 'h.piece_id IN ($ph)'} OR (?2 IS NOT NULL AND h.entite_id = ?2))
  AND NOT (h.utilisateur_id IS ?3 AND h.appareil_id IS ?4)
ORDER BY h.horodatage DESC LIMIT 1''',
          variables: [
            Variable.withString(depuis.toUtc().toIso8601String()),
            Variable<String>(entiteId),
            Variable<String>(moi.utilisateurId),
            Variable<String>(moi.appareilId),
            for (final id in pieceIds) Variable.withString(id),
          ],
        )
        .getSingleOrNull();
    if (r == null) return null;
    return (qui: r.read<String>('qui'), quand: DateTime.parse(r.read<String>('h')).toLocal());
  }

  Future<void> journaliser({
    required Acteur acteur,
    required String entite,
    String? entiteId,
    required String action,
    String type = 'modification',
    String? pieceId,
    String? etapeAvant,
    String? etapeApres,
    String? motif,
    Map<String, Object?>? details,
  }) async {
    final now = horloge.maintenant();
    await db
        .into(db.historiques)
        .insert(
          HistoriquesCompanion.insert(
            entite: entite,
            entiteId: Value(entiteId),
            utilisateurId: Value(acteur.utilisateurId),
            appareilId: Value(acteur.appareilId),
            appareilOrigine: Value(acteur.appareilId),
            action: action,
            type: type,
            pieceId: Value(pieceId),
            etapeAvant: Value(etapeAvant),
            etapeApres: Value(etapeApres),
            motif: Value(motif),
            details: Value(details == null ? null : jsonEncode(details)),
            horodatage: now,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  /// Vrai si l'utilisateur apparaît dans l'historique, les pointages, contrôles…
  /// comme AUTEUR d'une action (hors actions de gestion de son propre compte).
  Future<bool> utilisateurATravaille(String utilisateurId) async {
    final row = await db
        .customSelect(
          '''
SELECT EXISTS(SELECT 1 FROM historique WHERE utilisateur_id = ?1 AND entite <> 'session')
    OR EXISTS(SELECT 1 FROM pointage WHERE ouvrier_id = ?1 OR saisi_par_id = ?1)
    OR EXISTS(SELECT 1 FROM affectation WHERE ouvrier_id = ?1)
    OR EXISTS(SELECT 1 FROM controle WHERE controleur_id = ?1)
    OR EXISTS(SELECT 1 FROM commande WHERE cree_par_id = ?1)
    OR EXISTS(SELECT 1 FROM commentaire WHERE auteur_id = ?1)
    OR EXISTS(SELECT 1 FROM tarification WHERE par_id = ?1) AS a''',
          variables: [Variable.withString(utilisateurId)],
        )
        .getSingle();
    return row.read<bool>('a');
  }
}
