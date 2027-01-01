import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import 'historique_repository.dart';

/// Type de message de l'atelier (table `notification`).
abstract final class TypeNotification {
  /// Ouvrier → bureau : problème sur une pièce (plan faux, cote impossible…).
  static const probleme = 'probleme';

  /// Bureau → ouvrier : réponse à un problème.
  static const reponse = 'reponse';
  static const planModifie = 'plan_modifie';

  /// Pièce retirée / transférée / interrompue : l'ouvrier ne l'a plus (ou plus toute).
  static const retrait = 'retrait';
  static const transfert = 'transfert';
  static const interruption = 'interruption';

  /// Contrôle de la 1ère pièce : demande (au bureau) puis réponse (à l'ouvrier).
  static const premiere = 'premiere';
  static const premiereValidee = 'premiere_validee';
  static const premiereRefusee = 'premiere_refusee';

  /// Pièces ratées sur la machine (FIN « dont rebut ») : le bureau prévoit la matière.
  static const rebutMachine = 'rebut_machine';
  static const commandeModifiee = 'commande_modifiee';

  /// Le bureau a arrêté (pause) ou terminé le travail à la place de l'ouvrier.
  static const bureauPause = 'bureau_pause';
  static const bureauFin = 'bureau_fin';

  /// Serveur → bureau : conflit entre appareils hors ligne (texte = code, voir `CodeConflit`).
  static const conflitSynchro = 'conflit_synchro';
}

/// Message avec le numéro et la désignation de sa pièce (pour l'affichage).
class NotificationDetail {
  const NotificationDetail(this.n, {this.numero, this.designation, this.auteur});
  final NotificationAtelier n;
  final String? numero;
  final String? designation;
  final String? auteur;
}

/// Messages entre l'atelier (téléphones) et le bureau (PC) : rien n'est effacé, un
/// message est « lu » (ouvrier) ou « traité » (problème, avec la réponse du bureau).
class NotificationsRepository {
  NotificationsRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  Future<String> envoyer({
    required String type,
    String? destinataireId,
    String? pieceId,
    String? affectationId,
    String? texte,
    String? photo,
    required Acteur acteur,
  }) async {
    final now = horloge.maintenant();
    return (await db
            .into(db.notificationsAtelier)
            .insertReturning(
              NotificationsAtelierCompanion.insert(
                type: type,
                destinataireId: Value(destinataireId),
                auteurId: Value(acteur.utilisateurId),
                pieceId: Value(pieceId),
                affectationId: Value(affectationId),
                texte: Value(texte == null || texte.trim().isEmpty ? null : texte.trim()),
                photo: Value(photo),
                date: now,
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ),
            ))
        .id;
  }

  /// Ouvriers qui ont la pièce dans leur file (en file ou en cours).
  Future<Set<String>> ouvriersDeLaPiece(String pieceId) async {
    final r = await db
        .customSelect(
          "SELECT DISTINCT a.ouvrier_id AS o FROM affectation a JOIN operation op ON op.id = a.operation_id "
          "WHERE op.piece_id = ?1 AND a.supprime = 0 AND a.statut IN ('en_file','en_cours') AND a.ouvrier_id IS NOT NULL",
          variables: [Variable.withString(pieceId)],
        )
        .get();
    return {for (final x in r) x.read<String>('o')};
  }

  /// Message à chaque ouvrier qui a la pièce dans sa file.
  Future<void> envoyerAuxOuvriersDeLaPiece(String pieceId, String type, {String? texte, String? sauf, required Acteur acteur}) async {
    for (final o in await ouvriersDeLaPiece(pieceId)) {
      if (o == sauf) continue;
      await envoyer(type: type, destinataireId: o, pieceId: pieceId, texte: texte, acteur: acteur);
    }
  }

  Future<void> marquerLu(String id, {required Acteur acteur}) async {
    await (db.update(db.notificationsAtelier)..where((x) => x.id.equals(id))).write(
      NotificationsAtelierCompanion(
        lu: const Value(true),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
  }

  /// Le bureau répond à un problème : il est « traité », l'ouvrier reçoit la réponse.
  Future<void> repondre(String id, {required String reponse, required Acteur acteur}) => db.transaction(() async {
    final n = await (db.select(db.notificationsAtelier)..where((x) => x.id.equals(id))).getSingle();
    final now = horloge.maintenant();
    await (db.update(db.notificationsAtelier)..where((x) => x.id.equals(id))).write(
      NotificationsAtelierCompanion(
        statut: const Value('traite'),
        lu: const Value(true),
        reponse: Value(reponse.trim().isEmpty ? null : reponse.trim()),
        traiteParId: Value(acteur.utilisateurId),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    if (n.auteurId != null && reponse.trim().isNotEmpty) {
      await envoyer(
        type: TypeNotification.reponse,
        destinataireId: n.auteurId,
        pieceId: n.pieceId,
        affectationId: n.affectationId,
        texte: reponse,
        acteur: acteur,
      );
    }
    if (n.pieceId != null) {
      await historique.journaliser(
        acteur: acteur,
        entite: 'notification',
        entiteId: id,
        pieceId: n.pieceId,
        action: 'probleme_traite',
        details: {if (reponse.trim().isNotEmpty) 'reponse': reponse.trim()},
      );
    }
  });

  static const _select = '''
SELECT n.*, p.numero AS p_numero, p.designation AS p_designation, u.nom AS auteur_nom
FROM notification n
LEFT JOIN piece p ON p.id = n.piece_id
LEFT JOIN utilisateur u ON u.id = n.auteur_id
WHERE n.supprime = 0''';

  NotificationDetail _detail(QueryRow r) => NotificationDetail(
    db.notificationsAtelier.map(r.data),
    numero: r.readNullable<String>('p_numero'),
    designation: r.readNullable<String>('p_designation'),
    auteur: r.readNullable<String>('auteur_nom'),
  );

  /// Bureau : messages non lus / problèmes ouverts (les plus récents d'abord).
  Stream<List<NotificationDetail>> surveillerBureau() => db
      .customSelect(
        "$_select AND n.destinataire_id IS NULL AND ((n.type = 'probleme' AND n.statut = 'ouvert') OR (n.type <> 'probleme' AND n.lu = 0)) "
        'ORDER BY n.date DESC LIMIT 300',
        readsFrom: {db.notificationsAtelier, db.pieces, db.utilisateurs},
      )
      .watch()
      .map((rows) => [for (final r in rows) _detail(r)]);

  /// Ouvrier : messages non lus qui lui sont adressés.
  Stream<List<NotificationDetail>> surveillerOuvrier(String ouvrierId) => db
      .customSelect(
        '$_select AND n.destinataire_id = ?1 AND n.lu = 0 ORDER BY n.date DESC LIMIT 50',
        variables: [Variable.withString(ouvrierId)],
        readsFrom: {db.notificationsAtelier, db.pieces, db.utilisateurs},
      )
      .watch()
      .map((rows) => [for (final r in rows) _detail(r)]);
}
