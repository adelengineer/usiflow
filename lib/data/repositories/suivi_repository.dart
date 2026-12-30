import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../core/util/periode.dart';
import '../../core/util/recherche_sql.dart';
import '../db/database.dart';
import '../../core/util/delais.dart';

/// Pièce telle qu'affichée dans le Suivi (Kanban / Tableau) et les écrans d'étape.
class PieceSuivi {
  const PieceSuivi({
    required this.piece,
    required this.societe,
    required this.commandeNumero,
    required this.delai,
    required this.matiereClient,
    this.clientId = '',
    this.livreeLe,
  });

  /// Dernière livraison (BL valide) ; renseignée dans l'Archive seulement.
  final DateTime? livreeLe;
  final String clientId;
  final Piece piece;
  final String societe;
  final String commandeNumero;
  final DateTime delai;
  final bool matiereClient;

  String get numero => piece.numero ?? '$commandeNumero-${piece.ligne.toString().padLeft(2, '0')}';
}

/// Événement de la fiche pièce (historique lisible).
class EvenementPiece {
  const EvenementPiece(this.historique, this.auteur);
  final Historique historique;
  final String? auteur;
}

class SuiviRepository {
  SuiviRepository(this.db, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final Horloge horloge;

  /// Pièces actives (ou d'une étape), les plus urgentes d'abord. [limite] : pagination.
  /// Le [filtre] est appliqué en SQL sur toute la table (n°, désignation, société, référence,
  /// n° de commande), pas seulement sur les lignes déjà chargées.
  /// [periode] : date de livraison dans la période (à défaut de BL : date d'archivage).
  /// [recentesDAbord] : tri par dernière modification décroissante (Archive : les dernières
  /// pièces archivées en tête, au lieu des plus anciennes).
  Stream<List<PieceSuivi>> surveiller({
    String? etape,
    String filtre = '',
    bool inclureArchives = false,
    int limite = 500,
    bool recentesDAbord = false,
    String? clientId,
    bool enRetard = false,
    String? commandeId,
    bool tempsNonSaisi = false,
    Periode? periode,

    /// false : la recherche ne regarde pas le nom du client (droit « Voir le nom des clients »).
    bool parClient = true,
  }) {
    final f = conditionRecherche(filtre, [
      'p.numero',
      'p.designation',
      if (parClient) 'cl.societe',
      'p.reference',
      'c.numero',
      'c.numero_provisoire',
      'c.bc_client',
    ], premiere: 9);
    const livree =
        "(SELECT MAX(li.date) FROM livraison_ligne ll JOIN livraison li ON li.id = ll.livraison_id "
        "WHERE ll.piece_id = p.id AND ll.supprime = 0 AND li.supprime = 0 AND li.statut = 'valide')";
    final avecLivraison = recentesDAbord || periode != null;
    return db
        .customSelect(
          '''
SELECT p.*, cl.societe AS societe, c.client_id AS client_id, IFNULL(c.numero, IFNULL(c.numero_provisoire, '—')) AS cmd, IFNULL(p.delai, c.delai) AS delai_eff, (c.matiere_client OR p.reparation) AS mc,
  ${avecLivraison ? livree : 'NULL'} AS livree_le
FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
WHERE p.supprime = 0 AND (?1 OR p.statut = 'active') AND (?2 IS NULL OR p.etape_actuelle = ?2)
  AND (?3 IS NULL OR c.client_id = ?3) AND (?6 IS NULL OR p.commande_id = ?6)
  AND (?5 IS NULL OR (IFNULL(p.delai, c.delai) < ?5 AND p.etape_actuelle NOT IN ('livraison','paiement','archive')))
  ${tempsNonSaisi ? 'AND p.temps_non_saisi = 1' : ''}
  ${periode == null ? 'AND ?7 IS NULL AND ?8 IS NULL' : 'AND IFNULL($livree, p.updated_at) >= ?7 AND IFNULL($livree, p.updated_at) < ?8'}
  AND (${f.sql})
ORDER BY ${recentesDAbord ? 'p.updated_at DESC, p.numero DESC' : "CASE p.priorite WHEN 'urgente' THEN 0 WHEN 'normale' THEN 1 ELSE 2 END, IFNULL(p.delai, c.delai), p.numero"}
LIMIT ?4''',
          variables: [
            Variable.withBool(inclureArchives),
            Variable<String>(etape),
            Variable<String>(clientId),
            Variable.withInt(limite),
            Variable<String>(enRetard ? debutJourLocal(horloge.maintenant()).toIso8601String() : null),
            Variable<String>(commandeId),
            Variable<String>(periode?.sqlDebut),
            Variable<String>(periode?.sqlFin),
            ...f.variables,
          ],
          readsFrom: {
            db.pieces,
            db.commandes,
            db.clients,
            if (avecLivraison) ...{db.livraisons, db.livraisonLignes},
          },
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              PieceSuivi(
                livreeLe: switch (r.readNullable<String>('livree_le')) {
                  null => null,
                  final d => DateTime.parse(d),
                },
                piece: db.pieces.map(r.data),
                societe: r.read<String>('societe'),
                commandeNumero: r.read<String>('cmd'),
                delai: DateTime.parse(r.read<String>('delai_eff')),
                matiereClient: r.read<bool>('mc'),
                clientId: r.read<String>('client_id'),
              ),
          ],
        );
  }

  /// Une pièce, quelle que soit son étape (pour ouvrir sa fiche depuis n'importe quelle liste).
  Stream<PieceSuivi?> surveillerPiece(String id) => db
      .customSelect(
        '''
SELECT p.*, cl.societe AS societe, c.client_id AS client_id, IFNULL(c.numero, IFNULL(c.numero_provisoire, '—')) AS cmd, IFNULL(p.delai, c.delai) AS delai_eff, (c.matiere_client OR p.reparation) AS mc
FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
WHERE p.id = ?1''',
        variables: [Variable.withString(id)],
        readsFrom: {db.pieces, db.commandes, db.clients},
      )
      .watch()
      .map(
        (rows) => rows.isEmpty
            ? null
            : PieceSuivi(
                piece: db.pieces.map(rows.first.data),
                societe: rows.first.read<String>('societe'),
                commandeNumero: rows.first.read<String>('cmd'),
                delai: DateTime.parse(rows.first.read<String>('delai_eff')),
                matiereClient: rows.first.read<bool>('mc'),
                clientId: rows.first.read<String>('client_id'),
              ),
      );

  Future<PieceSuivi?> piece(String id) => surveillerPiece(id).first;

  /// Clients ayant des pièces à une étape (ou actives, [etape] null) : choix du filtre « Client ».
  Stream<Map<String, String>> surveillerClients({String? etape, bool inclureArchives = false}) => db
      .customSelect(
        '''
SELECT cl.id AS id, cl.societe AS societe FROM client cl WHERE cl.id IN (
  SELECT c.client_id FROM piece p JOIN commande c ON c.id = p.commande_id
  WHERE p.supprime = 0 AND (?1 OR p.statut = 'active') AND (?2 IS NULL OR p.etape_actuelle = ?2))
ORDER BY cl.societe''',
        variables: [Variable.withBool(inclureArchives), Variable<String>(etape)],
        readsFrom: {db.pieces, db.commandes, db.clients},
      )
      .watch()
      .map((rows) => {for (final r in rows) r.read<String>('id'): r.read<String>('societe')});

  Stream<List<EvenementPiece>> surveillerHistorique(String pieceId) => db
      .customSelect(
        '''
SELECT h.*, u.nom AS auteur FROM historique h LEFT JOIN utilisateur u ON u.id = h.utilisateur_id
WHERE h.piece_id = ?1 ORDER BY h.horodatage DESC''',
        variables: [Variable.withString(pieceId)],
        readsFrom: {db.historiques, db.utilisateurs},
      )
      .watch()
      .map((rows) => [for (final r in rows) EvenementPiece(db.historiques.map(r.data), r.readNullable<String>('auteur'))]);

  /// Matière de la pièce (lignes valides : achetée et/ou prise du stock).
  Stream<List<Achat>> surveillerMatierePiece(String pieceId) =>
      (db.select(db.achats)
            ..where((a) => a.pieceId.equals(pieceId) & a.statut.equals('valide') & a.supprime.equals(false))
            ..orderBy([(a) => OrderingTerm.asc(a.createdAt)]))
          .watch();

  /// Alertes de délai : pièces pas encore livrées dont le délai est dépassé ou
  /// tombe dans les [joursAvant] prochains jours, la plus en retard d'abord.
  Stream<List<PieceSuivi>> surveillerAlertesDelai({required int joursAvant, int limite = 300}) {
    final seuil = horloge.maintenant().add(Duration(days: joursAvant)).toIso8601String();
    return db
        .customSelect(
          '''
SELECT p.*, cl.societe AS societe, c.client_id AS client_id, IFNULL(c.numero, IFNULL(c.numero_provisoire, '—')) AS cmd, IFNULL(p.delai, c.delai) AS delai_eff, (c.matiere_client OR p.reparation) AS mc
FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
WHERE p.supprime = 0 AND p.statut = 'active' AND IFNULL(p.delai, c.delai) < ?1
  AND p.etape_actuelle NOT IN ('livraison','paiement','archive')
ORDER BY IFNULL(p.delai, c.delai), p.numero
LIMIT ?2''',
          variables: [Variable.withString(seuil), Variable.withInt(limite)],
          readsFrom: {db.pieces, db.commandes, db.clients},
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              PieceSuivi(
                piece: db.pieces.map(r.data),
                societe: r.read<String>('societe'),
                commandeNumero: r.read<String>('cmd'),
                delai: DateTime.parse(r.read<String>('delai_eff')),
                matiereClient: r.read<bool>('mc'),
                clientId: r.read<String>('client_id'),
              ),
          ],
        );
  }

  bool enRetard(PieceSuivi p) =>
      delaiDepasse(p.delai, horloge.maintenant()) && delaiSuivi(statut: p.piece.statut, etape: p.piece.etapeActuelle);

  // ------------------------------------------------------------ Préférences (vue Kanban/Tableau…)
  Future<String?> preference(String utilisateurId, String cle) async {
    final r = await (db.select(
      db.preferencesUtilisateur,
    )..where((x) => x.utilisateurId.equals(utilisateurId) & x.cle.equals(cle) & x.supprime.equals(false))).getSingleOrNull();
    return r?.valeur;
  }

  /// Préférences d'un utilisateur dont la clé commence par [prefixe] (disposition des écrans…).
  Future<Map<String, String>> preferences(String utilisateurId, String prefixe) async {
    final r = await (db.select(
      db.preferencesUtilisateur,
    )..where((x) => x.utilisateurId.equals(utilisateurId) & x.cle.like('$prefixe%') & x.supprime.equals(false))).get();
    return {for (final p in r) p.cle: p.valeur};
  }

  /// Efface (suppression synchronisée) les préférences dont la clé commence par [prefixe].
  Future<void> effacerPreferences(String utilisateurId, String prefixe, {String? appareilId}) =>
      (db.update(db.preferencesUtilisateur)..where((x) => x.utilisateurId.equals(utilisateurId) & x.cle.like('$prefixe%'))).write(
        PreferencesUtilisateurCompanion(
          supprime: const Value(true),
          updatedAt: Value(horloge.maintenant()),
          appareilOrigine: Value(appareilId),
        ),
      );

  Future<void> definirPreference(String utilisateurId, String cle, String valeur, {String? appareilId}) async {
    final now = horloge.maintenant();
    final n = await (db.update(db.preferencesUtilisateur)..where((x) => x.utilisateurId.equals(utilisateurId) & x.cle.equals(cle))).write(
      PreferencesUtilisateurCompanion(
        valeur: Value(valeur),
        supprime: const Value(false),
        updatedAt: Value(now),
        appareilOrigine: Value(appareilId),
      ),
    );
    if (n == 0) {
      await db
          .into(db.preferencesUtilisateur)
          .insert(
            PreferencesUtilisateurCompanion.insert(
              utilisateurId: utilisateurId,
              cle: cle,
              valeur: valeur,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(appareilId),
            ),
          );
    }
  }
}
