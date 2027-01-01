import 'dart:typed_data';

import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/util/montant_lettres.dart';
import '../../data/db/database.dart';
import '../../data/repositories/achats_repository.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/devis_repository.dart';
import '../../data/repositories/encaissements_repository.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../data/repositories/parametres_repository.dart';
import '../../data/repositories/rapport_repository.dart';
import '../../l10n/app_localizations.dart';
import 'modele_impression.dart';

/// Coordonnées de l'atelier (Paramètres → Entreprise), pour l'en-tête des documents.
class InfosAtelier {
  const InfosAtelier(this.valeurs);
  final Map<String, String> valeurs;

  static const cles = [
    'nom_atelier',
    'adresse_atelier',
    'telephone_atelier',
    'email_atelier',
    'nif',
    'nis',
    'rc',
    'article_imposition',
    'rib',
  ];

  static Future<InfosAtelier> charger(ParametresRepository repo) async {
    final v = <String, String>{};
    for (final k in cles) {
      final x = await repo.lire<Object>(k);
      if (x is String && x.trim().isNotEmpty) v[k] = x.trim();
    }
    return InfosAtelier(v);
  }

  String get nom => valeurs['nom_atelier'] ?? 'UsiFlow';
}

/// Polices intégrées (aucun accès internet) : Plex Sans + Plex Sans Arabic en secours.
class PolicesPdf {
  const PolicesPdf({required this.normal, required this.gras, required this.arabe, required this.arabeGras});
  final pw.Font normal;
  final pw.Font gras;
  final pw.Font arabe;
  final pw.Font arabeGras;

  /// En arabe, la police arabe est la police principale : c'est elle qui permet la liaison
  /// des lettres (la police de secours n'est pas mise en forme).
  pw.ThemeData theme({bool arabePrincipal = false}) => arabePrincipal
      ? pw.ThemeData.withFont(base: arabe, bold: arabeGras, fontFallback: [normal, gras])
      : pw.ThemeData.withFont(base: normal, bold: gras, fontFallback: [arabe, arabeGras]);
}

/// Code QR imprimé sur la fiche suiveuse : identifie l'affectation sans ambiguïté.
String contenuQrFiche(Affectation a) => 'USIFLOW:AFF:${a.id}';

// Gris assez foncé pour rester lisible à l'écran et à l'impression (le « i » ne disparaît pas).
const _gris = PdfColor.fromInt(0xFF475569);
const _bordure = PdfColor.fromInt(0xFFCBD5E1);

/// Image PNG/JPEG utilisable dans un PDF, ou null si illisible.
pw.MemoryImage? imagePdf(Uint8List? octets) {
  if (octets == null || octets.isEmpty) return null;
  try {
    return pw.MemoryImage(octets);
  } on Object catch (_) {
    return null;
  }
}

/// Style d'un document selon son modèle (couleur, tailles de texte, papier, marges).
class _Style {
  _Style(this.m);
  final ModeleImpression m;
  PdfColor get couleur => PdfColor.fromInt(m.couleur);
  double fs(double t) => t * m.taille.facteur;
  PdfPageFormat get format => m.formatEffectif == FormatPapier.a5 ? PdfPageFormat.a5 : PdfPageFormat.a4;
  pw.EdgeInsets get marges => pw.EdgeInsets.all(m.margeEffectiveMm * PdfPageFormat.mm);
}

/// Documents PDF (fiche suiveuse, BL, facture, devis, rapport). Fonctions pures :
/// testées sans écran. La mise en page suit les [reglages] (Paramètres → Impression).
class DocumentsPdf {
  DocumentsPdf({required this.l, required this.polices, required this.atelier, this.reglages = ReglagesImpression.parDefaut});
  final AppLocalizations l;
  final PolicesPdf polices;
  final InfosAtelier atelier;
  final ReglagesImpression reglages;

  pw.TextDirection get _sens => l.localeName == 'ar' ? pw.TextDirection.rtl : pw.TextDirection.ltr;

  static final _lettreArabe = RegExp(r'[\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF]');

  /// Texte du document. Dans un document en français, un nom écrit en arabe (client, pièce,
  /// ouvrier…) est mis de droite à gauche avec la police arabe : sinon ses lettres sont
  /// détachées et à l'envers.
  pw.Text _texte(String texte, {pw.TextStyle? style, pw.TextAlign? textAlign, pw.TextDirection? textDirection, int? maxLines}) {
    if (textDirection != null || l.localeName == 'ar' || !_lettreArabe.hasMatch(texte)) {
      return pw.Text(texte, style: style, textAlign: textAlign, textDirection: textDirection, maxLines: maxLines);
    }
    return pw.Text(
      texte,
      style: (style ?? const pw.TextStyle()).copyWith(
        fontNormal: polices.arabe,
        fontBold: polices.arabeGras,
        fontFallback: [polices.normal, polices.gras],
      ),
      textAlign: textAlign ?? pw.TextAlign.left,
      textDirection: pw.TextDirection.rtl,
      maxLines: maxLines,
    );
  }

  /// Ligne de tableau : même règle que [_texte] pour les cases écrites en arabe.
  List<dynamic> _cellules(List<String> ligne, pw.TextStyle style) => [
    for (final x in ligne)
      if (l.localeName != 'ar' && _lettreArabe.hasMatch(x)) _texte(x, style: style) else x,
  ];

  /// Les tableaux du package pdf ne se retournent pas seuls en arabe.
  List<String> _ordre(List<String> colonnes) => l.localeName == 'ar' ? colonnes.reversed.toList() : colonnes;

  String _date(DateTime d) => DateFormat.yMMMd(l.localeName).format(d.toLocal());

  pw.Document _document(String titre) => pw.Document(
    theme: polices.theme(arabePrincipal: l.localeName == 'ar'),
    title: titre,
    creator: 'UsiFlow',
  );

  List<String> get _fiscal => [
    for (final k in ['nif', 'nis', 'rc', 'article_imposition'])
      if (atelier.valeurs[k] != null) '${k == 'article_imposition' ? 'AI' : k.toUpperCase()} : ${atelier.valeurs[k]}',
  ];

  /// Titre standard d'une colonne du tableau principal.
  String titreColonne(String id) => switch (id) {
    'numero' => l.numero,
    'designation' => l.designation,
    'reference' => l.reference,
    'quantite' => l.quantite,
    'prixUnitaire' => l.prixUnitaire,
    'montant' => l.montant,
    'date' => l.date,
    'debut' => l.debut,
    'fin' => l.fin,
    'pause' => l.typeMotifPause,
    'motif' => l.motifCode,
    'quantiteOk' => l.quantiteOk,
    'signature' => l.signature,
    _ => id,
  };

  /// En-tête : logo (début, centre ou fin), atelier, texte libre, identifiants fiscaux, titre + numéro.
  pw.Widget _entete(_Style s, String titre, String numero, {bool fiscal = false}) {
    final logo = s.m.logo ? imagePdf(reglages.logo) : null;
    final imageLogo = logo == null ? null : pw.Image(logo, height: s.m.hauteurLogo, fit: pw.BoxFit.contain);
    final infos = pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _texte(
          atelier.nom,
          style: pw.TextStyle(fontSize: s.fs(14), fontWeight: pw.FontWeight.bold, color: s.couleur),
        ),
        if (s.m.coordonnees)
          for (final k in ['adresse_atelier', 'telephone_atelier', 'email_atelier'])
            if (atelier.valeurs[k] != null)
              _texte(
                atelier.valeurs[k]!,
                style: pw.TextStyle(fontSize: s.fs(8), color: _gris),
              ),
        if (s.m.enteteEffectif != null)
          _texte(
            s.m.enteteEffectif!,
            style: pw.TextStyle(fontSize: s.fs(8), color: _gris),
          ),
        if (fiscal && s.m.fiscal && _fiscal.isNotEmpty)
          _texte(
            _fiscal.join('   '),
            style: pw.TextStyle(fontSize: s.fs(8), color: _gris),
          ),
      ],
    );
    final blocTitre = pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        _texte(
          titre,
          style: pw.TextStyle(fontSize: s.fs(16), fontWeight: pw.FontWeight.bold, color: s.couleur),
        ),
        _texte(
          numero,
          style: pw.TextStyle(fontSize: s.fs(12), fontWeight: pw.FontWeight.bold),
        ),
      ],
    );
    final pos = s.m.positionLogo;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        if (imageLogo != null && pos == PositionLogo.centre) ...[pw.Center(child: imageLogo), pw.SizedBox(height: 6)],
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            if (imageLogo != null && pos == PositionLogo.debut) ...[imageLogo, pw.SizedBox(width: 10)],
            pw.Expanded(child: infos),
            blocTitre,
            if (imageLogo != null && pos == PositionLogo.fin) ...[pw.SizedBox(width: 10), imageLogo],
          ],
        ),
        pw.Container(margin: const pw.EdgeInsets.only(top: 4), height: 1.2, color: s.couleur),
      ],
    );
  }

  /// Pied de page : texte libre + numéro de page.
  pw.Widget _pied(_Style s, pw.Context ctx) {
    final texte = s.m.piedEffectif;
    if (texte == null && !s.m.numeroPage) return pw.SizedBox();
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 8),
      padding: const pw.EdgeInsets.only(top: 4),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _bordure, width: 0.6)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: texte == null
                ? pw.SizedBox()
                : _texte(
                    texte,
                    style: pw.TextStyle(fontSize: s.fs(7), color: _gris),
                  ),
          ),
          if (s.m.numeroPage)
            _texte(
              '${ctx.pageNumber} / ${ctx.pagesCount}',
              style: pw.TextStyle(fontSize: s.fs(7), color: _gris),
            ),
        ],
      ),
    );
  }

  pw.Widget _info(_Style s, String libelle, String valeur) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 3),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 70,
          child: _texte(
            libelle,
            style: pw.TextStyle(fontSize: s.fs(8), color: _gris),
          ),
        ),
        pw.Expanded(
          child: _texte(
            valeur,
            style: pw.TextStyle(fontSize: s.fs(10), fontWeight: pw.FontWeight.bold),
          ),
        ),
      ],
    ),
  );

  /// Tableau principal selon les colonnes du modèle (ordre, titres, affichage).
  pw.Widget _tableau(
    _Style s,
    List<Map<String, String>> lignes, {
    Set<String> exclues = const {},
    double? hauteurCellule,
    double taille = 9,
  }) {
    final cols = [
      for (final c in s.m.colonnesVisibles)
        if (!exclues.contains(c.id)) c,
    ];
    // Nombres alignés à droite (quantités, prix, montants), le reste au début de la ligne.
    final ordreIds = _ordre([for (final c in cols) c.id]);
    const numeriques = {'quantite', 'prixUnitaire', 'montant', 'quantiteOk'};
    // R6 : les colonnes courtes (numéro, quantité, prix, montant…) prennent la largeur de leur
    // contenu le plus long (titre compris) et ne passent jamais à la ligne ; la désignation
    // (ou, sans elle, les colonnes de texte) prend le reste de la largeur.
    final flexibles = ordreIds.contains('designation')
        ? const {'designation'}
        : {
            for (final id in ordreIds)
              if (!numeriques.contains(id) && id != 'numero') id,
          };
    return pw.TableHelper.fromTextArray(
      columnWidths: {
        for (final (i, id) in ordreIds.indexed) i: flexibles.contains(id) ? const pw.FlexColumnWidth() : const pw.IntrinsicColumnWidth(),
      },
      cellAlignments: {
        for (final (i, id) in ordreIds.indexed)
          i: numeriques.contains(id)
              ? pw.Alignment.centerRight
              : (l.localeName == 'ar' ? pw.Alignment.centerRight : pw.Alignment.centerLeft),
      },
      headers: _cellules(
        _ordre([for (final c in cols) (c.libelle?.trim().isNotEmpty ?? false) ? c.libelle!.trim() : titreColonne(c.id)]),
        pw.TextStyle(fontSize: s.fs(taille), fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      ),
      data: [
        for (final x in lignes) _cellules(_ordre([for (final c in cols) x[c.id] ?? '']), pw.TextStyle(fontSize: s.fs(taille))),
      ],
      headerStyle: pw.TextStyle(fontSize: s.fs(taille), fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: pw.BoxDecoration(color: s.couleur),
      cellStyle: pw.TextStyle(fontSize: s.fs(taille)),
      cellHeight: hauteurCellule ?? 0,
      border: pw.TableBorder.all(color: _bordure, width: 0.6),
    );
  }

  pw.Widget _blocClient(_Style s, Client client, {required List<(String, String?)> identifiants}) => pw.Container(
    padding: const pw.EdgeInsets.all(10),
    decoration: pw.BoxDecoration(border: pw.Border.all(color: _bordure)),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _texte(
          l.client,
          style: pw.TextStyle(fontSize: s.fs(8), color: _gris),
        ),
        _texte(
          client.societe,
          style: pw.TextStyle(fontSize: s.fs(12), fontWeight: pw.FontWeight.bold),
        ),
        if (client.adresse != null) _texte(client.adresse!, style: pw.TextStyle(fontSize: s.fs(9))),
        for (final (k, v) in identifiants)
          if (v != null && v.isNotEmpty) _texte('$k : $v', style: pw.TextStyle(fontSize: s.fs(8))),
      ],
    ),
  );

  /// Zone des signatures ; le cachet (image) s'imprime sous la signature de l'atelier.
  pw.Widget _signatures(_Style s, {String? droite}) {
    if (!s.m.signatures) return pw.SizedBox();
    final cachet = s.m.cachet ? imagePdf(reglages.cachet) : null;
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 36),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _texte(l.signatureAtelier, style: pw.TextStyle(fontSize: s.fs(9))),
                if (cachet != null)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 4),
                    child: pw.Image(cachet, height: 72, fit: pw.BoxFit.contain),
                  ),
              ],
            ),
          ),
          pw.Expanded(
            child: droite == null ? pw.SizedBox() : _texte(droite, style: pw.TextStyle(fontSize: s.fs(9))),
          ),
        ],
      ),
    );
  }

  List<pw.Widget> _mentions(_Style s, String? texte) => [
    if (texte != null && texte.trim().isNotEmpty) ...[
      pw.SizedBox(height: 10),
      _texte(
        texte.trim(),
        style: pw.TextStyle(fontSize: s.fs(8), color: _gris),
      ),
    ],
  ];

  pw.Widget _total(_Style s, String texte) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 8),
    child: pw.Align(
      alignment: pw.Alignment.centerRight,
      child: _texte(
        texte,
        style: pw.TextStyle(fontSize: s.fs(11), fontWeight: pw.FontWeight.bold),
      ),
    ),
  );

  // ------------------------------------------------------------------ Fiche suiveuse
  /// Une page (A5 par défaut) par travail : QR, pièce, opération, machine, ouvrier, et un
  /// tableau à remplir à la main (colonnes et nombre de lignes réglables).
  Future<Uint8List> fichesSuiveuses(
    List<TravailEnFile> travaux, {
    required List<Motif> motifsPause,
    required String Function(Motif) libelleMotif,
  }) {
    final s = _Style(reglages.modele(TypeDocument.ficheSuiveuse));
    final titre = s.m.titreEffectif ?? l.ficheSuiveuse;
    final doc = _document(titre);
    final nbCols = s.m.colonnesVisibles.length;
    for (final t in travaux) {
      doc.addPage(
        pw.Page(
          pageFormat: s.format,
          margin: s.marges,
          textDirection: _sens,
          build: (ctx) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _entete(s, titre, t.numero),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _info(s, l.designation, t.designation),
                        _info(
                          s,
                          l.operations,
                          t.operation.isEmpty || t.operation == AtelierRepository.operationParDefaut ? l.operationParDefaut : t.operation,
                        ),
                        _info(s, l.machine, t.machineNom),
                        _info(s, l.ouvrier, t.ouvrierNom ?? ''),
                        _info(s, l.quantite, '${t.affectation.quantite}'),
                        if (t.brut != null) _info(s, l.brut, t.brut!),
                        _info(s, l.delai, _date(t.delai)),
                        if (t.affectation.retouche) _info(s, '', l.retouche),
                      ],
                    ),
                  ),
                  if (s.m.qr) ...[
                    pw.SizedBox(width: 10),
                    pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: contenuQrFiche(t.affectation), width: 78, height: 78),
                  ],
                ],
              ),
              pw.SizedBox(height: 12),
              if (nbCols > 0) _tableau(s, List.generate(s.m.lignesFiche, (_) => const <String, String>{}), hauteurCellule: 22, taille: 8),
              pw.SizedBox(height: 8),
              if (s.m.legendeMotifs && motifsPause.isNotEmpty)
                _texte(
                  '${l.motifCode} : ${[for (var i = 0; i < motifsPause.length; i++) '${i + 1} = ${libelleMotif(motifsPause[i])}'].join('   ')}',
                  style: pw.TextStyle(fontSize: s.fs(8), color: _gris),
                ),
              ..._mentions(s, s.m.mentionsEffectives),
              pw.Spacer(),
              _texte(
                l.ficheAideImpression,
                style: pw.TextStyle(fontSize: s.fs(7), color: _gris),
              ),
              _pied(s, ctx),
            ],
          ),
        ),
      );
    }
    return doc.save();
  }

  /// Prix par pièce : 2 décimales, jusqu'à 4 s'il vient d'un prix total (25 000 pour 14 =
  /// 1 785,7143), pour que prix × quantité retombe sur le montant imprimé.
  NumberFormat get _prixUnitaire => NumberFormat.decimalPattern(l.localeName)
    ..minimumFractionDigits = 2
    ..maximumFractionDigits = 4;

  // ------------------------------------------------------------------ Bon de livraison
  Future<Uint8List> bonLivraison(BonLivraison b, {required Client client, required bool avecPrix}) {
    final s = _Style(reglages.modele(TypeDocument.bonLivraison));
    final doc = _document(b.livraison.numeroBl);
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    final prixUnitaire = _prixUnitaire;
    doc.addPage(
      pw.MultiPage(
        pageFormat: s.format,
        margin: s.marges,
        textDirection: _sens,
        footer: (ctx) => _pied(s, ctx),
        build: (_) => [
          _entete(s, s.m.titreEffectif ?? l.bonLivraison, b.livraison.numeroBl, fiscal: true),
          pw.SizedBox(height: 18),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: _blocClient(s, client, identifiants: [('NIF', client.nif), ('RC', client.rc), ('NIS', client.nis)])),
              pw.SizedBox(width: 16),
              pw.SizedBox(
                width: 200,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _info(s, l.date, _date(b.livraison.date)),
                    if (b.annule) _info(s, l.blAnnule, b.livraison.motifAnnulation ?? ''),
                    if (b.livraison.recuPar != null && b.livraison.recuPar!.isNotEmpty) _info(s, l.recuPar, b.livraison.recuPar!),
                    if (b.bcClients.isNotEmpty) _info(s, l.bcClient, b.bcClients.join(', ')),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          _tableau(s, [
            for (final x in b.lignes)
              {
                'numero': x.numero,
                'designation': [
                  x.designation,
                  if (b.derogations[x.numero] case final d?) l.sousDerogation(d.n, d.qui),
                  if (b.tracabilite[x.numero] case final t?)
                    [
                      if (t.coulees != null) '${l.numeroCoulee} : ${t.coulees}',
                      if (t.certificats != null) '${l.numeroCertificat} : ${t.certificats}',
                    ].join(' · '),
                ].join('\n'),
                'quantite': '${x.quantite}',
                'prixUnitaire': x.prixUnitaire == null ? '' : prixUnitaire.format(x.prixUnitaire),
                'montant': x.prixUnitaire == null ? '' : montant.format(x.prixUnitaire! * x.quantite),
              },
          ], exclues: avecPrix ? const {} : const {'prixUnitaire', 'montant'}),
          if (avecPrix && (b.livraison.remise ?? 0) > 0) ...[
            _total(s, '${l.totalBrut} : ${montant.format(b.brut)} DA'),
            _total(
              s,
              '${l.remise}${b.livraison.remiseMotif == null ? '' : ' (${b.livraison.remiseMotif})'} : − ${montant.format(b.livraison.remise)} DA',
            ),
          ],
          if (avecPrix && b.montant > 0) _total(s, '${l.totalHt} : ${montant.format(b.montant)} DA'),
          ..._mentions(s, s.m.mentionsEffectives),
          _signatures(s, droite: l.signatureClient),
        ],
      ),
    );
    return doc.save();
  }

  // ------------------------------------------------------------------ Facture
  /// Facture depuis un BL : coordonnées fiscales des deux parties, lignes du BL,
  /// total HT, TVA (si un taux est réglé), TTC, montant en lettres, RIB, mentions.
  /// [mentions] : texte de secours si le modèle n'en a pas.
  Future<Uint8List> facture(Facture f, BonLivraison b, {required Client client, String? mentions, double? timbre}) {
    final s = _Style(reglages.modele(TypeDocument.facture));
    final doc = _document(f.numero);
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    final prixUnitaire = _prixUnitaire;
    final tva = f.tauxTvaPct;
    pw.Widget ligneTotal(String libelle, double v, {bool gras = false}) => pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        pw.SizedBox(
          width: 120,
          child: _texte(
            libelle,
            style: pw.TextStyle(fontSize: s.fs(10), fontWeight: gras ? pw.FontWeight.bold : null),
          ),
        ),
        pw.SizedBox(
          width: 110,
          child: _texte(
            '${montant.format(v)} DA',
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(fontSize: s.fs(gras ? 12 : 10), fontWeight: gras ? pw.FontWeight.bold : null),
          ),
        ),
      ],
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: s.format,
        margin: s.marges,
        textDirection: _sens,
        footer: (ctx) => _pied(s, ctx),
        build: (_) => [
          _entete(s, s.m.titreEffectif ?? l.factureTitre, f.numero, fiscal: true),
          pw.SizedBox(height: 18),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: _blocClient(
                  s,
                  client,
                  identifiants: [('NIF', client.nif), ('NIS', client.nis), ('RC', client.rc), ('AI', client.articleImposition)],
                ),
              ),
              pw.SizedBox(width: 16),
              pw.SizedBox(
                width: 200,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _info(s, l.date, _date(f.date)),
                    _info(s, l.bonLivraison, b.livraison.numeroBl),
                    _info(s, l.dateLivraison, _date(b.livraison.date)),
                    if (b.bcClients.isNotEmpty) _info(s, l.bcClient, b.bcClients.join(', ')),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          _tableau(s, [
            for (final x in b.lignes)
              {
                'numero': x.numero,
                'designation': x.designation,
                'quantite': '${x.quantite}',
                'prixUnitaire': prixUnitaire.format(x.prixUnitaire ?? 0),
                'montant': montant.format((x.prixUnitaire ?? 0) * x.quantite),
              },
          ]),
          pw.SizedBox(height: 10),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                if ((b.livraison.remise ?? 0) > 0) ...[ligneTotal(l.totalBrut, b.brut), ligneTotal(l.remise, -b.livraison.remise!)],
                ligneTotal(l.totalHt, f.montantHt),
                if (tva != null) ligneTotal('${l.tva} ${montant.format(tva)} %', f.montantTtc - f.montantHt),
                ligneTotal(tva != null ? l.totalTtc : l.netAPayer, f.montantTtc, gras: timbre == null),
                if (timbre != null) ...[
                  ligneTotal(l.droitTimbre, timbre),
                  ligneTotal(l.totalAvecTimbre, f.montantTtc + timbre, gras: true),
                ],
              ],
            ),
          ),
          if (s.m.montantLettres) ...[
            pw.SizedBox(height: 14),
            // R10 : en arabe sur une facture arabe, en français sinon.
            if (l.localeName == 'ar')
              _texte(
                'أوقفت هذه الفاتورة على مبلغ: ${MontantLettres.dinarsAr(f.montantTtc + (timbre ?? 0))}.',
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(fontSize: s.fs(10)),
              )
            else
              _texte(
                'Arrêtée la présente facture à la somme de : ${MontantLettres.dinars(f.montantTtc + (timbre ?? 0))}.',
                textDirection: pw.TextDirection.ltr,
                style: pw.TextStyle(fontSize: s.fs(10)),
              ),
          ],
          if (s.m.rib && atelier.valeurs['rib'] != null) ...[
            pw.SizedBox(height: 10),
            _texte('RIB : ${atelier.valeurs['rib']}', style: pw.TextStyle(fontSize: s.fs(9))),
          ],
          ..._mentions(s, s.m.mentionsEffectives ?? mentions),
          _signatures(s),
        ],
      ),
    );
    return doc.save();
  }

  // ------------------------------------------------------------------ Relevé de compte client (Y6)
  /// Relevé : solde au début, BL / factures (débit), paiements (crédit), solde après chaque ligne.
  /// Mise en page du modèle « Facture ».
  Future<Uint8List> releveClient(ReleveClient r, {required Client client, required String Function(String) libelleMode}) {
    final s = _Style(reglages.modele(TypeDocument.facture));
    final titre = l.releveCompte;
    final doc = _document('$titre ${client.societe}');
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    var solde = r.soldeInitial;
    final lignes = <List<String>>[
      [_date(r.du), l.soldeInitial, '', '', '', montant.format(r.soldeInitial)],
      for (final x in r.lignes)
        () {
          solde += x.debit - x.credit;
          return [
            _date(x.date),
            x.debit > 0 ? x.libelle : libelleMode(x.libelle),
            x.reference,
            x.debit > 0 ? montant.format(x.debit) : '',
            x.credit > 0 ? montant.format(x.credit) : '',
            montant.format(solde),
          ];
        }(),
    ];
    doc.addPage(
      pw.MultiPage(
        pageFormat: s.format,
        margin: s.marges,
        textDirection: _sens,
        footer: (ctx) => _pied(s, ctx),
        build: (_) => [
          _entete(s, titre, '${_date(r.du)} → ${_date(r.au)}', fiscal: true),
          pw.SizedBox(height: 18),
          _blocClient(s, client, identifiants: [('NIF', client.nif), ('RC', client.rc)]),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: _ordre([l.date, l.libelle, l.reference, l.debit, l.credit, l.solde]),
            data: [for (final x in lignes) _cellules(_ordre(x), pw.TextStyle(fontSize: s.fs(9)))],
            cellAlignments: {
              for (final (i, id) in _ordre(['d', 'l', 'r', 'n', 'n', 'n']).indexed)
                i: id == 'n' ? pw.Alignment.centerRight : (l.localeName == 'ar' ? pw.Alignment.centerRight : pw.Alignment.centerLeft),
            },
            headerStyle: pw.TextStyle(fontSize: s.fs(9), fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: pw.BoxDecoration(color: s.couleur),
            cellStyle: pw.TextStyle(fontSize: s.fs(9)),
            border: pw.TableBorder.all(color: _bordure, width: 0.6),
          ),
          _total(s, '${l.soldeDu} : ${montant.format(r.solde)} DA'),
          _signatures(s),
        ],
      ),
    );
    return doc.save();
  }

  // ------------------------------------------------------------------ Bon de commande fournisseur
  /// BCF (A7) : fournisseur, lignes (désignation, quantité + unité, date souhaitée,
  /// prix si saisi). Mise en page du modèle « Devis » (logo, couleur, marges).
  Future<Uint8List> bonCommandeFournisseur(
    CommandeFournisseur bc,
    List<AchatEnCours> lignes, {
    required String Function(AchatEnCours) designation,
  }) {
    final s = _Style(reglages.modele(TypeDocument.devis));
    final doc = _document(bc.numero);
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    final avecPrix = lignes.any((x) => x.achat.prix != null);
    final total = lignes.fold<double>(0, (t, x) => t + (x.achat.prix ?? 0));
    final colonnes = [l.designation, l.quantite, l.dateLivraisonPrevue, if (avecPrix) l.montant];
    doc.addPage(
      pw.MultiPage(
        pageFormat: s.format,
        margin: s.marges,
        textDirection: _sens,
        footer: (ctx) => _pied(s, ctx),
        build: (_) => [
          _entete(s, l.bonCommandeFournisseur, bc.numero, fiscal: true),
          pw.SizedBox(height: 18),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: _bordure)),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      _texte(
                        l.fournisseur,
                        style: pw.TextStyle(fontSize: s.fs(8), color: _gris),
                      ),
                      _texte(
                        bc.fournisseur,
                        style: pw.TextStyle(fontSize: s.fs(12), fontWeight: pw.FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 16),
              pw.SizedBox(width: 200, child: _info(s, l.date, _date(bc.date))),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: _ordre(colonnes),
            data: [
              for (final x in lignes)
                _cellules(
                  _ordre([
                    designation(x),
                    '${formaterQuantitePdf(x.achat.quantite)} ${x.achat.unite}',
                    x.achat.dateLivraisonPrevue == null ? '' : _date(x.achat.dateLivraisonPrevue!),
                    if (avecPrix) x.achat.prix == null ? '' : montant.format(x.achat.prix),
                  ]),
                  pw.TextStyle(fontSize: s.fs(9)),
                ),
            ],
            headerStyle: pw.TextStyle(fontSize: s.fs(9), fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: pw.BoxDecoration(color: s.couleur),
            cellStyle: pw.TextStyle(fontSize: s.fs(9)),
            border: pw.TableBorder.all(color: _bordure, width: 0.6),
          ),
          if (avecPrix && total > 0) _total(s, '${l.totalHt} : ${montant.format(total)} DA'),
          if (bc.note != null) ...[pw.SizedBox(height: 14), _texte(bc.note!, style: pw.TextStyle(fontSize: s.fs(9)))],
          _signatures(s),
        ],
      ),
    );
    return doc.save();
  }

  // ------------------------------------------------------------------ Devis
  /// Devis : lignes, prix unitaire HT, total HT, validité. Les temps et coûts
  /// internes (base du calcul) ne sont JAMAIS imprimés.
  Future<Uint8List> devis(DevisDetail d, {required Client client}) {
    final s = _Style(reglages.modele(TypeDocument.devis));
    final numero = d.devis.numero ?? l.devisProvisoire;
    final doc = _document(numero);
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    final prixUnitaire = _prixUnitaire;
    doc.addPage(
      pw.MultiPage(
        pageFormat: s.format,
        margin: s.marges,
        textDirection: _sens,
        footer: (ctx) => _pied(s, ctx),
        build: (_) => [
          _entete(s, s.m.titreEffectif ?? l.devisTitre, numero, fiscal: true),
          pw.SizedBox(height: 18),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: _blocClient(s, client, identifiants: const [])),
              pw.SizedBox(width: 16),
              pw.SizedBox(
                width: 200,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [_info(s, l.date, _date(d.devis.date)), _info(s, l.devisValidite, l.devisValiditeJours(d.devis.validiteJours))],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          _tableau(s, [
            for (final x in d.lignes)
              {
                'designation': x.designation,
                'reference': x.reference ?? '',
                'quantite': '${x.quantite}',
                'prixUnitaire': prixUnitaire.format(x.prixUnitaire),
                'montant': montant.format(x.prixUnitaire * x.quantite),
              },
          ]),
          _total(s, '${l.totalHt} : ${montant.format(d.totalHt)} DA'),
          if (d.devis.note != null) ...[pw.SizedBox(height: 14), _texte(d.devis.note!, style: pw.TextStyle(fontSize: s.fs(9)))],
          if (s.m.rib && atelier.valeurs['rib'] != null) ...[
            pw.SizedBox(height: 10),
            _texte('RIB : ${atelier.valeurs['rib']}', style: pw.TextStyle(fontSize: s.fs(9))),
          ],
          ..._mentions(s, s.m.mentionsEffectives),
          _signatures(s, droite: l.devisBonPourAccord),
        ],
      ),
    );
    return doc.save();
  }

  // ------------------------------------------------------------------ Rapport hebdomadaire
  /// Rapport du patron : chiffres de la semaine, pièces en retard, arrêts par motif, TRS.
  Future<Uint8List> rapportSemaine(RapportSemaine r, {required String Function(Motif?) libelleMotif}) {
    final s = _Style(reglages.modele(TypeDocument.rapport));
    final titre = s.m.titreEffectif ?? l.rapportSemaineTitre;
    final periode = '${_date(r.debut)} → ${_date(r.fin.subtract(const Duration(days: 1)))}';
    final doc = _document('$titre $periode');
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    String duree(Duration d) => '${d.inHours} h ${(d.inMinutes % 60).toString().padLeft(2, '0')}';
    String pct(double? v) => v == null ? '—' : '${(v * 100).toStringAsFixed(0)} %';
    pw.Widget chiffre(String libelle, String valeur) => pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.all(3),
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _bordure),
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _texte(
              valeur,
              style: pw.TextStyle(fontSize: s.fs(14), fontWeight: pw.FontWeight.bold, color: s.couleur),
            ),
            _texte(
              libelle,
              style: pw.TextStyle(fontSize: s.fs(8), color: _gris),
            ),
          ],
        ),
      ),
    );
    pw.Widget section(String t) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
      child: _texte(
        t,
        style: pw.TextStyle(fontSize: s.fs(12), fontWeight: pw.FontWeight.bold, color: s.couleur),
      ),
    );
    pw.Widget tableau(List<String> entetes, List<List<String>> lignes) => pw.TableHelper.fromTextArray(
      headers: _ordre(entetes),
      data: [for (final x in lignes) _cellules(_ordre(x), pw.TextStyle(fontSize: s.fs(8)))],
      headerStyle: pw.TextStyle(fontSize: s.fs(8), fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: pw.BoxDecoration(color: s.couleur),
      cellStyle: pw.TextStyle(fontSize: s.fs(8)),
      border: pw.TableBorder.all(color: _bordure, width: 0.6),
    );
    final petit = pw.TextStyle(fontSize: s.fs(9));
    final qualite = r.piecesControlees == 0 ? null : (r.piecesControlees - r.piecesRejetees) / r.piecesControlees;
    final trsActifs = r.trs.where((t) => t.marche + t.arret > Duration.zero).toList();
    doc.addPage(
      pw.MultiPage(
        pageFormat: s.format,
        margin: s.marges,
        textDirection: _sens,
        footer: (ctx) => _pied(s, ctx),
        build: (_) => [
          _entete(s, titre, periode),
          pw.SizedBox(height: 12),
          pw.Row(
            children: [
              chiffre(l.rapportCommandesRecues, '${r.commandesRecues} (${r.piecesCommandees} ${l.rapportPieces})'),
              chiffre(l.rapportPiecesLivrees, '${r.piecesLivrees} · ${r.blEmis} BL'),
              chiffre(l.rapportMontantLivre, '${montant.format(r.montantLivreHt)} DA'),
            ],
          ),
          pw.Row(
            children: [
              chiffre(l.rapportEncaisse, '${montant.format(r.encaisse)} DA'),
              chiffre(l.trsQualite, '${pct(qualite)} (${r.piecesRejetees} / ${r.piecesControlees})'),
              chiffre(l.rapportTempsArret, duree(r.arrets.total)),
            ],
          ),
          section('${l.tuileEnRetard} (${r.enRetard.length})'),
          if (r.enRetard.isEmpty)
            _texte(l.aucuneAlerteDelai, style: petit)
          else
            tableau(
              [l.numero, l.designation, l.client, l.delai],
              [
                for (final p in r.enRetard.take(40)) [p.numero, p.piece.designation, p.societe, _date(p.delai)],
              ],
            ),
          section(l.rapportArretsParMotif),
          if (r.arrets.parMotif.isEmpty)
            _texte(l.aucunArret, style: petit)
          else
            tableau(
              [l.rapportMotif, l.rapportNombre, l.rapportDuree],
              [
                for (final t in r.arrets.parMotif) [libelleMotif(t.motif), '${t.nombre}', duree(t.duree)],
              ],
            ),
          section(l.trsTitre),
          if (trsActifs.isEmpty)
            _texte(l.trsAucuneDonnee, style: petit)
          else
            tableau(
              [l.machine, l.enMarche, l.arrets, l.trsDisponibilite, l.trsPerformance, l.trsQualite, 'TRS'],
              [
                for (final t in trsActifs)
                  [t.machine.nom, duree(t.marche), duree(t.arret), pct(t.disponibilite), pct(t.performance), pct(t.qualite), pct(t.trs)],
              ],
            ),
          pw.SizedBox(height: 6),
          _texte(
            l.trsFormules,
            style: pw.TextStyle(fontSize: s.fs(7), color: _gris),
          ),
          ..._mentions(s, s.m.mentionsEffectives),
        ],
      ),
    );
    return doc.save();
  }
}

/// 0,6 → « 0,6 » ; 18 → « 18 ».
String formaterQuantitePdf(double v) => v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '').replaceAll('.', ',');
