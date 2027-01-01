import 'package:drift/drift.dart';

import '../../core/config/app_config.dart';
import '../../core/util/recherche_sql.dart';
import '../db/database.dart';

class ResultatRecherche {
  const ResultatRecherche({
    required this.pieceId,
    this.numero,
    required this.designation,
    this.societe,
    required this.etape,
    this.annulee = false,
  });
  final String pieceId;
  final String? numero;
  final String designation;
  final String? societe;
  final String etape;
  final bool annulee;
}

/// Recherche globale (Ctrl+K) : n° de commande/pièce/BL, désignation, référence, société.
/// Requête paginée côté base : jamais tout charger (§ 7 Volume important).
class RechercheRepository {
  RechercheRepository(this.db);
  final AppDatabase db;

  Future<List<ResultatRecherche>> rechercher(String texte, {int limite = AppConfig.resultatsRecherche, bool parClient = true}) async {
    final t = texte.trim();
    if (t.length < 2) return const [];
    final f = conditionRecherche(t, [
      'p.numero',
      'p.designation',
      'p.reference',
      if (parClient) 'c.societe',
      'cmd.numero',
      'cmd.numero_provisoire',
      'cmd.bc_client',
      "(SELECT group_concat(l.numero_bl, ' ') FROM livraison_ligne ll JOIN livraison l ON l.id = ll.livraison_id WHERE ll.piece_id = p.id)",
    ], premiere: 2);
    final rows = await db
        .customSelect(
          '''
SELECT p.id, p.numero, p.designation, p.etape_actuelle, p.statut, c.societe
FROM piece p
JOIN commande cmd ON cmd.id = p.commande_id
JOIN client c ON c.id = cmd.client_id
WHERE p.supprime = 0 AND (${f.sql})
ORDER BY p.updated_at DESC
LIMIT ?1''',
          variables: [Variable.withInt(limite), ...f.variables],
          readsFrom: {db.pieces, db.commandes, db.clients, db.livraisonLignes, db.livraisons},
        )
        .get();
    return [
      for (final r in rows)
        ResultatRecherche(
          pieceId: r.read<String>('id'),
          numero: r.readNullable<String>('numero'),
          designation: r.read<String>('designation'),
          societe: r.readNullable<String>('societe'),
          etape: r.read<String>('etape_actuelle'),
          annulee: r.read<String>('statut') == 'annulee',
        ),
    ];
  }
}
