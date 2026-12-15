import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:pdf/widgets.dart' as pw;
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/devis_repository.dart';
import 'package:usiflow/data/repositories/encaissements_repository.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/livraisons_repository.dart';
import 'package:usiflow/data/repositories/machines_repository.dart';
import 'package:usiflow/data/repositories/rapport_repository.dart';
import 'package:usiflow/data/repositories/tableau_de_bord_repository.dart';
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
  late Contexte c;
  late FluxRepository flux;
  late AtelierRepository atelier;
  late Acteur resp;
  late String karim;
  late String piece;
  late String tour;
  late String clientId;

  setUpAll(initializeDateFormatting);

  setUp(() async {
    c = await Contexte.creer();
    flux = FluxRepository(c.db, c.historique, horloge: c.horloge);
    atelier = AtelierRepository(c.db, c.historique, flux, horloge: c.horloge);
    resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    karim = await c.creerOuvrier('Karim');
    clientId = await ClientsRepository(c.db, c.historique, horloge: c.horloge).creer(
      const SaisieClient(societe: 'Sonelgaz', nif: '000123456789012'),
      acteur: resp,
    );
    tour = await MachinesRepository(c.db, c.historique, horloge: c.horloge).creer(
      SaisieMachine(nom: 'Tour CN 1', type: 'Tour CN', ouvrierIds: {karim}),
      acteur: resp,
    );
    final cmds = CommandesRepository(c.db, c.historique, horloge: c.horloge);
    final cmd = await cmds.creer(
      SaisieCommande(
        clientId: clientId,
        delai: DateTime.utc(2026, 12, 20),
        matiereClient: true,
        lignes: const [SaisieLigne(designation: 'Axe Ø40', quantite: 4)],
      ),
      acteur: resp,
      surServeur: true,
    );
    piece = (await cmds.pieces(cmd)).single.id;
    await flux.avancer(piece, acteur: resp); // → ingénieur
    await flux.avancer(piece, acteur: resp); // → fabrication (matière client)
  });
  tearDown(() => c.db.close());

  Future<int> fichesNonRendues() async =>
      (await TableauDeBordRepository(c.db, horloge: c.horloge).surveillerCompteurs().first).fichesNonRendues;

  test('fiche suiveuse : PDF A5 avec QR, en FR et en AR', () async {
    await atelier.affecter(pieceId: piece, machineId: tour, ouvrierId: karim, acteur: resp);
    final travaux = (await atelier.surveillerFiles().first).single.travaux;
    for (final langue in ['fr', 'ar']) {
      final docs = DocumentsPdf(
        l: lookupAppLocalizations(Locale(langue)),
        polices: _polices(),
        atelier: const InfosAtelier({'nom_atelier': 'Atelier Blida'}),
      );
      final octets = await docs.fichesSuiveuses(travaux, motifsPause: const [], libelleMotif: (m) => m.code ?? '');
      expect(String.fromCharCodes(octets.take(5)), '%PDF-');
      expect(octets.length, greaterThan(2000));
      if (Platform.environment['USIFLOW_PDF'] != null) File('/tmp/fiche_$langue.pdf').writeAsBytesSync(octets);
    }
    expect(contenuQrFiche(travaux.single.affectation), startsWith('USIFLOW:AFF:'));
  });

  test('fiche papier : non rendue → saisie ; réimpression non comptée deux fois ; téléphone la remplace', () async {
    final a1 = await atelier.affecter(pieceId: piece, machineId: tour, ouvrierId: karim, quantite: 2, acteur: resp);
    var t = (await atelier.surveillerFiles().first).single.travaux;
    await atelier.enregistrerImpressions(t, acteur: resp);
    await atelier.enregistrerImpressions(t, acteur: resp);
    expect(await fichesNonRendues(), 1);
    final d = DateTime.utc(2026, 12, 11, 8);
    await atelier.saisirFiche(a1, debut: d, fin: d.add(const Duration(minutes: 30)), quantite: 2, acteur: resp);
    expect(await fichesNonRendues(), 0);

    final a2 = await atelier.affecter(pieceId: piece, machineId: tour, ouvrierId: karim, quantite: 2, acteur: resp);
    t = (await atelier.surveillerFiles().first).single.travaux;
    await atelier.enregistrerImpressions(t, acteur: resp);
    expect(await fichesNonRendues(), 1);
    final k = Acteur(utilisateurId: karim, appareilId: 'tel');
    await atelier.debut(a2, acteur: k);
    await atelier.fin(a2, quantite: 2, acteur: k);
    expect(await fichesNonRendues(), 0, reason: 'pointé sur téléphone : pas de double saisie');
    final statuts = [for (final f in await c.db.select(c.db.fichesImprimees).get()) f.statut]..sort();
    expect(statuts, ['ignoree', 'remplacee_par_telephone', 'saisie']);
  });

  test('passer sans temps : la fiche non rendue est ignorée', () async {
    await atelier.affecter(pieceId: piece, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.enregistrerImpressions((await atelier.surveillerFiles().first).single.travaux, acteur: resp);
    await flux.avancer(piece, sansTemps: true, acteur: resp);
    expect(await fichesNonRendues(), 0);
  });

  test('bon de livraison : PDF A4 avec prix', () async {
    final livraisons = LivraisonsRepository(c.db, c.historique, flux, horloge: c.horloge);
    final aff = await atelier.affecter(pieceId: piece, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(aff, acteur: resp);
    await atelier.fin(aff, quantite: 4, acteur: resp);
    await flux.enregistrerControle(piece, quantiteControlee: 4, acteur: resp);
    await flux.fixerPrix(piece, prixUnitaire: 1500, acteur: resp);
    await livraisons.creerBl(clientId: clientId, quantites: {piece: 4}, surServeur: true, acteur: resp);
    final bon = (await livraisons.surveillerBons().first).single;
    expect(bon.montant, 6000);
    final client = await (c.db.select(c.db.clients)..where((x) => x.id.equals(clientId))).getSingle();
    final docs = DocumentsPdf(
      l: lookupAppLocalizations(const Locale('fr')),
      polices: _polices(),
      atelier: const InfosAtelier({'nif': '1'}),
    );
    final octets = await docs.bonLivraison(bon, client: client, avecPrix: true);
    expect(String.fromCharCodes(octets.take(5)), '%PDF-');
    if (Platform.environment['USIFLOW_PDF'] != null) File('/tmp/bl.pdf').writeAsBytesSync(octets);

    // Facture du même BL (TVA 19 %), en FR et en AR.
    await c.db.into(c.db.parametres).insert(ParametresCompanion.insert(cle: EncaissementsRepository.cleTva, valeur: '19'));
    final f = await EncaissementsRepository(
      c.db,
      c.historique,
      flux,
      horloge: c.horloge,
    ).facturer(bon.livraison.id, surServeur: true, acteur: resp);
    expect(f.montantTtc, 7140);
    for (final langue in ['fr', 'ar']) {
      final d = DocumentsPdf(
        l: lookupAppLocalizations(Locale(langue)),
        polices: _polices(),
        atelier: const InfosAtelier({'nom_atelier': 'Atelier Adel', 'nif': '1', 'rib': '00799999000123456789'}),
      );
      final pdf = await d.facture(f, bon, client: client, mentions: 'Paiement à 30 jours.');
      expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
      if (Platform.environment['USIFLOW_PDF'] != null) File('/tmp/facture-$langue.pdf').writeAsBytesSync(pdf);
    }
  });

  test('rapport de la semaine + devis : chiffres et PDF en FR et en AR', () async {
    final af = await atelier.affecter(pieceId: piece, machineId: tour, ouvrierId: karim, acteur: resp);
    await atelier.debut(
      af,
      acteur: Acteur(utilisateurId: karim, appareilId: 'tel'),
    );
    c.horloge.avancer(const Duration(minutes: 30));
    await atelier.fin(
      af,
      quantite: 4,
      acteur: Acteur(utilisateurId: karim, appareilId: 'tel'),
    );
    await flux.enregistrerControle(piece, quantiteControlee: 4, quantiteRejetee: 1, motifTexte: 'cote', acteur: resp);

    final r = await RapportRepository(c.db, horloge: c.horloge).semaine(c.horloge.maintenant());
    expect(RapportRepository.lundi(DateTime(2026, 12, 11)), DateTime(2026, 12, 7)); // vendredi → lundi
    expect(r.commandesRecues, 1);
    expect(r.piecesCommandees, 1);
    expect(r.piecesControlees, 4);
    expect(r.piecesRejetees, 1);
    expect(r.trs.where((t) => t.marche > Duration.zero), hasLength(1));

    final devis = DevisRepository(c.db, c.historique, horloge: c.horloge);
    final id = await devis.creer(
      clientId: clientId,
      lignes: const [SaisieLigneDevis(designation: 'Axe Ø40', quantite: 4, prixUnitaire: 950)],
      surServeur: true,
      acteur: resp,
    );
    final d = await devis.detail(id);
    final client = await (c.db.select(c.db.clients)..where((x) => x.id.equals(clientId))).getSingle();
    for (final langue in ['fr', 'ar']) {
      final docs = DocumentsPdf(
        l: lookupAppLocalizations(Locale(langue)),
        polices: _polices(),
        atelier: const InfosAtelier({'nom_atelier': 'Atelier Blida'}),
      );
      final rapport = await docs.rapportSemaine(r, libelleMotif: (m) => m?.code ?? '?');
      final pdfDevis = await docs.devis(d, client: client);
      for (final o in [rapport, pdfDevis]) {
        expect(String.fromCharCodes(o.take(5)), '%PDF-');
      }
      if (Platform.environment['USIFLOW_PDF'] != null) {
        File('/tmp/rapport_$langue.pdf').writeAsBytesSync(rapport);
        File('/tmp/devis_$langue.pdf').writeAsBytesSync(pdfDevis);
      }
    }
  });
}
