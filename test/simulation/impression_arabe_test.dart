// Jeu 2 : impression en arabe avec des textes longs (BL multi-pages, facture, fiche).
// Les PDF sont écrits dans /tmp/usiflow-ar/ pour être regardés (pdftoppm).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:pdf/widgets.dart' as pw;
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/features/impression/documents_pdf.dart';
import 'package:usiflow/l10n/app_localizations.dart';

import '../helpers.dart';

PolicesPdf _polices() {
  pw.Font f(String n) => pw.Font.ttf(File('assets/fonts/$n.ttf').readAsBytesSync().buffer.asByteData());
  return PolicesPdf(
    normal: f('IBMPlexSans-Regular'),
    gras: f('IBMPlexSans-Bold'),
    arabe: f('IBMPlexSansArabic-Regular'),
    arabeGras: f('IBMPlexSansArabic-Bold'),
  );
}

void main() {
  setUpAll(initializeDateFormatting);

  test('impression arabe : textes longs, 25 lignes', () async {
    final out = Directory('/tmp/usiflow-ar')..createSync(recursive: true);
    final c = await Contexte.creer();
    final flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    final atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
    final livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
    final resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    final karim = await c.creerOuvrier('عبد الرحمن بن عبد القادر بوعلام');
    final clientId = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(
      const SaisieClient(
        societe: 'الشركة الوطنية للأشغال الكبرى والبناء والتجهيزات الصناعية والميكانيكية – فرع البليدة الجنوبي',
        adresse: 'المنطقة الصناعية بن بولعيد، الطريق الوطني رقم 1، بلدية بوعرفة، ولاية البليدة 09000',
        nif: '000123456789012',
      ),
      acteur: resp,
    );
    final tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieMachine(nom: 'مخرطة رقمية DMG CTX 510 – الورشة 2', type: 'Tour CN', ouvrierIds: {karim}),
      acteur: resp,
    );
    final cmds = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    final cmd = await cmds.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        matiereClient: true,
        lignes: [
          for (var i = 1; i <= 25; i++)
            SaisieLigne(
              designation: 'محور ناقل الحركة Ø40 h7 × 320 mm مع مجرى خابور 12×8 وتسنين M24×1.5 – رقم $i',
              reference: 'AX-40-$i',
              quantite: 2,
            ),
        ],
      ),
      acteur: resp,
      surServeur: true,
    );
    final pieces = await cmds.pieces(cmd);
    for (final p in pieces) {
      await flux.avancer(p.id, acteur: resp);
      await flux.avancer(p.id, acteur: resp);
      final a = await atelier.affecter(pieceId: p.id, machineId: tour, ouvrierId: karim, acteur: resp);
      await atelier.debut(a, acteur: resp);
      await atelier.fin(a, quantite: 2, acteur: resp);
      await flux.enregistrerControle(p.id, quantiteControlee: 2, acteur: resp);
      await flux.fixerPrix(p.id, prixUnitaire: 123456.78, acteur: resp);
    }
    final travaux = <TravailEnFile>[];
    final a0 = await atelier.affecter(
      pieceId: (await cmds.creer(
        SaisieCommande(
          clientId: clientId,
          delai: DateTime.utc(2026, 12, 20),
          matiereClient: true,
          lignes: const [SaisieLigne(designation: 'غطاء محكم للمضخة الطاردة المركزية مع ثقوب تثبيت 6×M10 على قطر 150 mm', quantite: 1)],
        ),
        acteur: resp,
        surServeur: true,
      ).then((id) async {
        final p = (await cmds.pieces(id)).single.id;
        await flux.avancer(p, acteur: resp);
        await flux.avancer(p, acteur: resp);
        return p;
      })),
      machineId: tour,
      ouvrierId: karim,
      acteur: resp,
    );
    travaux.addAll((await atelier.surveillerFiles().first).expand((f) => f.travaux).where((t) => t.affectation.id == a0));
    await livraisons.creerBl(
      clientId: clientId,
      quantites: {for (final p in pieces) p.id: 2},
      recuPar: 'محمد الأمين بن عبد الله',
      surServeur: true,
      acteur: resp,
    );
    final bon = (await livraisons.surveillerBons().first).single;
    final client = await (c.db.select(c.db.clients)..where((x) => x.id.equals(clientId))).getSingle();
    final f = await EncaissementsRepository(c.db, c.historique, flux, horloge: c.horloge).facturer(bon.livraison.id, surServeur: true, acteur: resp);
    final d = DocumentsPdf(
      l: lookupAppLocalizations(const Locale('ar')),
      polices: _polices(),
      atelier: const InfosAtelier({
        'nom_atelier': 'ورشة الخراطة والتصنيع الميكانيكي الدقيق عادل',
        'adresse': 'حي 500 مسكن، عمارة ب، رقم 12، البليدة',
        'nif': '1',
        'rib': '00799999000123456789',
      }),
    );
    File('${out.path}/bl.pdf').writeAsBytesSync(await d.bonLivraison(bon, client: client, avecPrix: true));
    File('${out.path}/facture.pdf').writeAsBytesSync(
      await d.facture(f, bon, client: client, mentions: 'الدفع خلال 30 يومًا من تاريخ الفاتورة بواسطة صك أو تحويل بنكي.'),
    );
    File('${out.path}/fiche.pdf').writeAsBytesSync(await d.fichesSuiveuses(travaux, motifsPause: const [], libelleMotif: (m) => m.code ?? ''));
    // ignore: avoid_print
    print('montant BL = ${bon.montant} ; TTC = ${f.montantTtc}');
    await c.db.close();
  });
}
