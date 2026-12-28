import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';

import '../helpers.dart';

/// Revue de code v0.3.33 : l'Archive n'affichait que les 500 pièces les plus anciennes
/// (tri priorité + délai, LIMIT 500) et la recherche ne portait que sur elles.
void main() {
  test('Archive : les dernières archivées en tête, recherche sur toute l\'archive, pages suivantes', () async {
    final db = await baseDeTest();
    addTearDown(db.close);
    final debut = DateTime.utc(2025, 1, 1);
    await db.into(db.clients).insert(ClientsCompanion.insert(id: const Value('cl'), societe: 'Sonelgaz', societeNormalisee: 'sonelgaz'));
    await db.batch((b) {
      for (var i = 0; i < 700; i++) {
        final jour = debut.add(Duration(days: i ~/ 2));
        b.insert(
          db.commandes,
          CommandesCompanion.insert(
            id: Value('c$i'),
            numero: Value('CMD-2025-${i.toString().padLeft(5, '0')}'),
            clientId: 'cl',
            dateCommande: jour,
            delai: jour.add(const Duration(days: 10)),
          ),
        );
        b.insert(
          db.pieces,
          PiecesCompanion.insert(
            id: Value('p$i'),
            numero: Value('CMD-2025-${i.toString().padLeft(5, '0')}-01'),
            commandeId: 'c$i',
            ligne: 1,
            designation: i == 3 ? 'Bride spéciale Ø120' : 'Axe $i',
            quantite: 1,
            etapeActuelle: const Value('archive'),
            statut: const Value('archivee'),
            // Archivée dans l'ordre de création : la n° 699 est la plus récente.
            updatedAt: Value(jour.add(const Duration(days: 20))),
          ),
        );
      }
    });
    final suivi = SuiviRepository(db);

    final page1 = await suivi.surveiller(etape: 'archive', inclureArchives: true, limite: 200, recentesDAbord: true).first;
    expect(page1, hasLength(200));
    expect(page1.first.piece.id, 'p699', reason: 'la dernière archivée est en tête');
    expect(page1.map((p) => p.piece.id), isNot(contains('p0')));

    // « Afficher plus » : la limite grandit, on finit par tout voir.
    final tout = await suivi.surveiller(etape: 'archive', inclureArchives: true, limite: 800, recentesDAbord: true).first;
    expect(tout, hasLength(700));
    expect(tout.last.piece.id, 'p0');

    // La recherche porte sur toute l'archive, même une pièce très ancienne hors de la 1ère page.
    final r = await suivi.surveiller(etape: 'archive', inclureArchives: true, limite: 200, recentesDAbord: true, filtre: 'bride').first;
    expect(r.map((p) => p.piece.id), ['p3']);
    // … et aussi par n° de commande.
    final parCmd = await suivi
        .surveiller(etape: 'archive', inclureArchives: true, limite: 200, recentesDAbord: true, filtre: 'cmd-2025-00010')
        .first;
    expect(parCmd.map((p) => p.piece.id), ['p10']);
  });
}
