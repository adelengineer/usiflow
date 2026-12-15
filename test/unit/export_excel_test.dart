import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/export/export_excel_service.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/plans_repository.dart';

import '../helpers.dart';

void main() {
  late Contexte c;
  late Directory tmp;

  setUp(() async {
    c = await Contexte.creer();
    tmp = await Directory.systemTemp.createTemp('usiflow-export');
  });
  tearDown(() async {
    await c.db.close();
    await tmp.delete(recursive: true);
  });

  String feuille(File xlsx, int n) {
    final a = ZipDecoder().decodeBytes(xlsx.readAsBytesSync());
    return utf8.decode(a.findFile('xl/worksheets/sheet$n.xml')!.content as List<int>);
  }

  String? liens(File xlsx, int n) {
    final f = ZipDecoder().decodeBytes(xlsx.readAsBytesSync()).findFile('xl/worksheets/_rels/sheet$n.xml.rels');
    return f == null ? null : utf8.decode(f.content as List<int>);
  }

  test('un dossier par société : Excel complet + plans et CAO copiés et liés + fichier global', () async {
    final resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    final clients = ClientsRepository(c.db, c.historique, horloge: c.horloge);
    final sonelgaz = await clients.creer(const SaisieClient(societe: 'Sonelgaz / Blida'), acteur: resp);
    final cosider = await clients.creer(const SaisieClient(societe: 'Cosider'), acteur: resp);
    final commandes = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    Future<String> piece(String client, String nom) async {
      final id = await commandes.creer(
        SaisieCommande(
          clientId: client,
          delai: DateTime.utc(2026, 12, 20),
          lignes: [SaisieLigne(designation: nom, quantite: 10)],
        ),
        acteur: resp,
        surServeur: true,
      );
      return (await commandes.pieces(id)).single.id;
    }

    final axe = await piece(sonelgaz, 'Axe Ø40');
    await piece(cosider, 'Bride');
    final dossierPlans = Directory('${tmp.path}/Plans');
    final plans = PlansRepository(c.db, c.historique, dossier: dossierPlans, horloge: c.horloge);
    await plans.ajouter(pieceId: axe, nomFichier: 'axe.pdf', contenu: Uint8List.fromList(utf8.encode('%PDF plan')), acteur: resp);
    await plans.ajouter(pieceId: axe, nomFichier: 'Axe 3D.step', contenu: Uint8List.fromList(utf8.encode('ISO-10303')), acteur: resp);

    // Prix, BL et paiement.
    await (c.db.update(
      c.db.pieces,
    )..where((p) => p.id.equals(axe))).write(const PiecesCompanion(prixFinal: Value(1800), quantiteLivree: Value(10)));
    final bl = await c.db
        .into(c.db.livraisons)
        .insertReturning(LivraisonsCompanion.insert(numeroBl: 'BL-2026-00001', clientId: sonelgaz, date: DateTime.utc(2026, 12, 15)));
    await c.db
        .into(c.db.livraisonLignes)
        .insert(LivraisonLignesCompanion.insert(livraisonId: bl.id, pieceId: axe, quantite: 10, prixUnitaire: const Value(1800)));
    await c.db
        .into(c.db.paiements)
        .insert(
          PaiementsCompanion.insert(
            clientId: sonelgaz,
            livraisonId: Value(bl.id),
            montant: 18000,
            date: DateTime.utc(2026, 12, 18),
            mode: 'CCP',
          ),
        );

    final sortie = Directory('${tmp.path}/Export');
    final r = await ExportExcelService(c.db, dossier: sortie, dossierPlans: dossierPlans, horloge: c.horloge).exporter();
    expect(r.classeurs, 3);
    expect(r.fichiersCopies, 2);
    expect(r.verrouilles, isEmpty);

    final xlsx = File('${sortie.path}/Sonelgaz Blida/Sonelgaz Blida - Commandes.xlsx');
    expect(xlsx.existsSync(), isTrue);
    final cmd = feuille(xlsx, 1);
    expect(cmd, contains('Axe Ø40'));
    expect(cmd, contains('BL-2026-00001'));
    expect(cmd, contains('<v>18000.0</v>'));
    expect(cmd, contains('<v>46374</v>'), reason: 'payé le 18/12/2026 (série Excel)');
    expect(cmd, contains('Plan indice A'));
    expect(liens(xlsx, 1), contains('Target="Fichiers/'));
    expect(
      Directory('${sortie.path}/Sonelgaz Blida/Fichiers').listSync().map((f) => f.path.split('/').last),
      containsAll([startsWith('CMD-2026-00001-01 - Axe Ø40 - Plan indice A'), contains('Axe 3D.step')]),
    );
    expect(feuille(xlsx, 3), contains('CCP'));
    expect(File('${sortie.path}/Cosider/Cosider - Commandes.xlsx').existsSync(), isTrue);

    final global = File('${sortie.path}/${ExportExcelService.nomGlobal}');
    expect(feuille(global, 1), allOf(contains('Sonelgaz / Blida'), contains('Cosider'), contains('Bride')));
    expect(liens(global, 1), contains('Sonelgaz%20Blida/Fichiers/'));

    // Deuxième export : rien à recopier.
    final r2 = await ExportExcelService(c.db, dossier: sortie, dossierPlans: dossierPlans, horloge: c.horloge).exporter();
    expect(r2.fichiersCopies, 0);
  });

  test('noms de dossier Windows sûrs', () {
    expect(ExportExcelService.nomSur('A/B:C*?'), 'A B C');
    expect(ExportExcelService.nomSur('CON'), '_CON');
    expect(ExportExcelService.nomSur('  Société.  '), 'Société');
    expect(ExportExcelService.nomSur('مؤسسة النور'), 'مؤسسة النور');
  });
}
