// Charge : Serveur rempli par la grande démo (2 mois, ~520 commandes, 40 ouvriers),
// puis un nouveau téléphone et un nouveau poste client se synchronisent.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/export/export_excel_service.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/appareils_repository.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';
import 'package:usiflow/domain/services/demo_service.dart';
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/serveur_local.dart';
import 'package:usiflow/network/synchronisation.dart';

import '../helpers.dart';

void main() {
  test('volume : synchro initiale d’un téléphone et d’un poste après 2 mois de travail', () async {
    final db = await baseDeTest();
    final dossier = await Directory.systemTemp.createTemp('usiflow-vol');
    final h = HorlogeFixe(DateTime(2026, 12, 15, 15).toUtc());
    final demo = DemoService(db, hachage: const Hachage.rapide(), horloge: h, dossierPlans: dossier);
    final c0 = Stopwatch()..start();
    await demo.chargerGrande(progression: (_, _) {});
    final out = StringBuffer('grande démo : ${c0.elapsed.inSeconds} s\n');
    Future<int> nb(AppDatabase d, String t) async => (await d.customSelect('SELECT COUNT(*) AS n FROM $t').getSingle()).read<int>('n');
    for (final t in ['commande', 'piece', 'affectation', 'pointage', 'historique', 'notification', 'paiement']) {
      out.writeln('Serveur $t = ${await nb(db, t)}');
    }
    final parametres = ParametresRepository(db, horloge: h);
    final appairage = GestionAppairage(horloge: const HorlogeSysteme());
    final hist = HistoriqueRepository(db, horloge: h);
    final http = ServeurLocal(
      db: db,
      appareils: AppareilsRepository(db, hist),
      parametres: parametres,
      appairage: appairage,
      appareilServeurId: 'srv',
      versionApp: '0.3.30',
    );
    await http.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4);

    for (final type in ['telephone', 'poste_client']) {
      final local = await baseDeTest(serveur: false);
      final client = ClientServeur(hote: '127.0.0.1', port: http.port!);
      final jeton = await client.appairer(
        code: appairage.generer().code,
        appareilId: 'x-$type',
        type: type,
        nom: type,
        versionSchema: local.schemaVersion,
        versionApp: '0.3.30',
      );
      final sync = ServiceSynchronisation(db: local, client: client, appareilId: 'x-$type', jeton: jeton, versionApp: '0.3.30');
      final c = Stopwatch()..start();
      final n = await sync.synchroniser();
      out.writeln(
        '$type : synchro initiale $n lignes en ${c.elapsedMilliseconds} ms ; pièces=${await nb(local, 'piece')} pointages=${await nb(local, 'pointage')}',
      );
      c.reset();
      final n2 = await sync.synchroniser();
      out.writeln('$type : synchro suivante (rien de neuf) $n2 lignes en ${c.elapsedMilliseconds} ms');
      if (type == 'telephone') {
        final ouvrier =
            (await local.customSelect("SELECT ouvrier_id AS o FROM affectation WHERE statut IN ('en_file','en_cours') LIMIT 1").getSingle())
                .read<String>('o');
        final hl = HistoriqueRepository(local);
        final at = AtelierRepository(local, hl, FluxRepository(local, hl));
        c.reset();
        final travaux = await at.surveillerTravauxOuvrier(ouvrier).first;
        out.writeln('téléphone : liste de travail (${travaux.length}) en ${c.elapsedMilliseconds} ms');
      } else {
        final hl = HistoriqueRepository(local);
        c.reset();
        final suivi = await SuiviRepository(local).surveiller().first;
        out.writeln('poste : Suivi (${suivi.length} pièces) en ${c.elapsedMilliseconds} ms');
        hl.hashCode;
      }
      await sync.arreter();
      await local.close();
    }
    final sortie = await Directory.systemTemp.createTemp('usiflow-xlsx');
    final c1 = Stopwatch()..start();
    await ExportExcelService(db, dossier: sortie, dossierPlans: dossier, horloge: h).exporter();
    final fichiers = await sortie.list(recursive: true).where((e) => e is File).length;
    var taille = 0;
    await for (final e in sortie.list(recursive: true)) {
      if (e is File) taille += await e.length();
    }
    out.writeln('Export Excel : ${c1.elapsedMilliseconds} ms, $fichiers fichiers, ${taille ~/ 1024} Ko');
    c1.reset();
    final copie = '${sortie.path}/copie.sqlite';
    await db.customStatement('VACUUM INTO ?', [copie]);
    out.writeln('Sauvegarde : ${c1.elapsedMilliseconds} ms, ${File(copie).lengthSync() ~/ 1024} Ko');
    await sortie.delete(recursive: true);
    // ignore: avoid_print
    print(out);
    await http.arreter();
    await db.close();
    await dossier.delete(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
