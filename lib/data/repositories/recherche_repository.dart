import 'package:drift/drift.dart';

import '../../core/config/app_config.dart';
import '../db/database.dart';

class ResultatRecherche {
  const ResultatRecherche({required this.pieceId, this.numero, required this.designation, this.societe, required this.etape});
  final String pieceId;
  final String? numero;
  final String designation;
  final String? societe;
  final String etape;
}

/// Recherche globale (Ctrl+K) : n° de commande/pièce/BL, désignation, référence, société.
/// Requête paginée côté base : jamais tout charger (§ 7 Volume important).
class RechercheRepository {
  RechercheRepository(this.db);
  final AppDatabase db;

  Future<List<ResultatRecherche>> rechercher(String texte, {int limite = AppConfig.resultatsRecherche}) async {
    final t = texte.trim();
    if (t.length < 2) return const [];
    final motif = '%${t.replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
    final rows = await db
        .customSelect(
          r'''
SELECT p.id, p.numero, p.designation, p.etape_actuelle, c.societe
FROM piece p
JOIN commande cmd ON cmd.id = p.commande_id
JOIN client c ON c.id = cmd.client_id
WHERE p.supprime = 0 AND (
  p.numero LIKE ?1 ESCAPE '\' OR p.designation LIKE ?1 ESCAPE '\' OR p.reference LIKE ?1 ESCAPE '\'
  OR c.societe LIKE ?1 ESCAPE '\' OR cmd.numero LIKE ?1 ESCAPE '\'
  OR EXISTS (SELECT 1 FROM livraison_ligne ll JOIN livraison l ON l.id = ll.livraison_id
             WHERE ll.piece_id = p.id AND l.numero_bl LIKE ?1 ESCAPE '\'))
ORDER BY p.updated_at DESC
LIMIT ?2''',
          variables: [Variable.withString(motif), Variable.withInt(limite)],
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
        ),
    ];
  }
}
