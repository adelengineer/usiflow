import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:pdf/widgets.dart' as pw;
import 'package:usiflow/data/repositories/parametres_repository.dart';
import 'package:usiflow/features/impression/documents_pdf.dart';
import 'package:usiflow/features/impression/exemples_impression.dart';
import 'package:usiflow/features/impression/impression.dart';
import 'package:usiflow/features/impression/modele_impression.dart';
import 'package:usiflow/l10n/app_localizations.dart';

import '../helpers.dart';

/// PNG 4×4 bleu acier.
final _png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAIAAAAmkwkpAAAAEElEQVR4nGOQj++GIwbiOACoIxCRPhvKYgAAAABJRU5ErkJggg==');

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

  test('modèle : JSON aller-retour, valeurs illisibles → défaut, bornes', () {
    final m = ModeleImpression.parDefaut(TypeDocument.facture).copie(
      couleur: 0xFF15803D,
      taille: TaillePolice.grande,
      positionLogo: PositionLogo.centre,
      titre: '  FACTURE PROFORMA ',
      piedPage: 'SARL Exemple — capital 100 000 DA',
      format: FormatPapier.a5,
      margeMm: 15,
      langue: LangueDocument.fr,
      montantLettres: false,
      colonnes: const [
        ColonneModele('montant'),
        ColonneModele('designation', libelle: 'Article'),
        ColonneModele('numero', visible: false),
      ],
    );
    final relu = ModeleImpression.fromJson(TypeDocument.facture, jsonDecode(jsonEncode(m.toJson())) as Map<String, Object?>);
    expect(relu.couleur, 0xFF15803D);
    expect(relu.taille, TaillePolice.grande);
    expect(relu.positionLogo, PositionLogo.centre);
    expect(relu.titreEffectif, 'FACTURE PROFORMA');
    expect(relu.formatEffectif, FormatPapier.a5);
    expect(relu.margeEffectiveMm, 15);
    expect(relu.langue, LangueDocument.fr);
    expect(relu.montantLettres, isFalse);
    // Ordre choisi, puis colonnes manquantes ajoutées ; « numero » masquée.
    expect([for (final c in relu.colonnesVisibles) c.id], ['montant', 'designation', 'quantite', 'prixUnitaire']);
    expect(relu.colonnesVisibles[1].libelle, 'Article');

    final abime = ModeleImpression.fromJson(TypeDocument.ficheSuiveuse, {
      'taille': 'énorme',
      'couleur': 'rouge',
      'lignesFiche': 99,
      'margeMm': 1,
      'colonnes': 'x',
      'hauteurLogo': 500,
    });
    expect(abime.taille, TaillePolice.normale);
    expect(abime.couleur, ModeleImpression.couleurParDefaut);
    expect(abime.lignesFiche, ModeleImpression.lignesFicheMax);
    expect(abime.margeEffectiveMm, ModeleImpression.margeMinMm);
    expect(abime.hauteurLogo, ModeleImpression.hauteurLogoMax);
    expect(abime.formatEffectif, FormatPapier.a5, reason: 'fiche suiveuse en A5 par défaut');
  });

  test('colonnes obligatoires toujours imprimées', () {
    final m = ModeleImpression.parDefaut(TypeDocument.facture).copie(
      colonnes: const [
        ColonneModele('designation', visible: false),
        ColonneModele('montant', visible: false),
        ColonneModele('prixUnitaire', visible: false),
      ],
    );
    expect([for (final c in m.colonnesVisibles) c.id], ['designation', 'montant', 'numero', 'quantite']);
  });

  test('repository : enregistrement, ancienne mention de facture reprise, image limitée, retour à l\'origine', () async {
    final c = await Contexte.creer();
    addTearDown(c.db.close);
    final parametres = ParametresRepository(c.db, horloge: c.horloge);
    final repo = ModelesImpressionRepository(parametres);
    await parametres.ecrire(ModelesImpressionRepository.cleMentionsFactureAncienne, 'Paiement à 30 jours.');
    expect((await repo.lire(TypeDocument.facture)).mentionsEffectives, 'Paiement à 30 jours.');
    expect((await repo.lire(TypeDocument.devis)).mentionsEffectives, isNull);

    await repo.ecrire(ModeleImpression.parDefaut(TypeDocument.devis).copie(titre: 'OFFRE DE PRIX', couleur: 0xFF000000));
    final devis = await repo.lire(TypeDocument.devis);
    expect(devis.titreEffectif, 'OFFRE DE PRIX');
    expect(devis.couleur, 0xFF000000);

    await repo.ecrireImage(ModelesImpressionRepository.cleLogo, _png);
    expect((await repo.charger()).logo, _png);
    expect(
      () => repo.ecrireImage(ModelesImpressionRepository.cleCachet, Uint8List(ModelesImpressionRepository.tailleMaxImage + 1)),
      throwsArgumentError,
    );
    await repo.ecrireImage(ModelesImpressionRepository.cleLogo, null);
    expect((await repo.charger()).logo, isNull);

    await repo.reinitialiser(TypeDocument.facture);
    expect((await repo.lire(TypeDocument.facture)).mentionsEffectives, isNull);
    await parametres.ecrire(ModelesImpressionRepository.cle(TypeDocument.bonLivraison), '{pas du json');
    expect((await repo.lire(TypeDocument.bonLivraison)).couleur, ModeleImpression.couleurParDefaut);
  });

  test('les 5 documents se génèrent avec un modèle personnalisé (logo, cachet, A5, colonnes), en FR et en AR', () async {
    final reglages = ReglagesImpression(
      logo: _png,
      cachet: _png,
      modeles: {
        for (final t in TypeDocument.values)
          t: ModeleImpression.parDefaut(t).copie(
            couleur: 0xFFBE185D,
            taille: TaillePolice.petite,
            positionLogo: PositionLogo.values[t.index % 3],
            texteEntete: 'Tournage · Fraisage CN',
            piedPage: 'Merci de votre confiance',
            mentions: 'Garantie 3 mois.',
            format: t == TypeDocument.ficheSuiveuse ? FormatPapier.a4 : FormatPapier.a5,
            lignesFiche: 10,
            colonnes: [
              for (final id in ModeleImpression.colonnesDisponibles(t).reversed)
                ColonneModele(id, libelle: id == 'quantite' ? 'Qté' : null),
            ],
          ),
      },
    );
    for (final langue in ['fr', 'ar']) {
      final docs = DocumentsPdf(
        l: lookupAppLocalizations(Locale(langue)),
        polices: _polices(),
        atelier: const InfosAtelier({'nom_atelier': 'Atelier Blida', 'nif': '1', 'rib': '00799999000123456789'}),
        reglages: reglages,
      );
      for (final t in TypeDocument.values) {
        final octets = await ExemplesImpression(DateTime.utc(2026, 12, 13, 9)).pdf(docs, t, tvaPct: 19);
        expect(String.fromCharCodes(octets.take(5)), '%PDF-', reason: '$t $langue');
        if (Platform.environment['USIFLOW_PDF'] != null) File('/tmp/modele-${t.name}-$langue.pdf').writeAsBytesSync(octets);
      }
    }
  });

  test('image illisible ignorée ; langue fixe du document', () async {
    expect(imagePdf(Uint8List.fromList([1, 2, 3])), isNull);
    expect(imagePdf(_png), isNotNull);
    final docs = DocumentsPdf(
      l: lookupAppLocalizations(const Locale('fr')),
      polices: _polices(),
      atelier: const InfosAtelier({}),
      reglages: ReglagesImpression(logo: Uint8List.fromList([9, 9, 9])),
    );
    final octets = await ExemplesImpression(DateTime.utc(2026, 12, 13)).pdf(docs, TypeDocument.bonLivraison);
    expect(String.fromCharCodes(octets.take(5)), '%PDF-');

    final ar = lookupAppLocalizations(const Locale('ar'));
    final fixe = ModeleImpression.parDefaut(TypeDocument.facture).copie(langue: LangueDocument.fr);
    expect(localisationDocument(ar, fixe).localeName, 'fr');
    expect(localisationDocument(ar, ModeleImpression.parDefaut(TypeDocument.facture)).localeName, 'ar');
  });
}
