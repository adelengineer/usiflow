import 'dart:typed_data';

import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/util/montant_lettres.dart';
import '../../data/db/database.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/devis_repository.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../data/repositories/parametres_repository.dart';
import '../../data/repositories/rapport_repository.dart';
import '../../l10n/app_localizations.dart';

/// Coordonnées de l'atelier (Paramètres → Entreprise), pour l'en-tête des documents.
class InfosAtelier {
  const InfosAtelier(this.valeurs);
  final Map<String, String> valeurs;

  static const cles = ['nom_atelier', 'adresse_atelier', 'telephone_atelier', 'email_atelier', 'nif', 'nis', 'rc', 'article_imposition', 'rib'];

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

const _bleuNuit = PdfColor.fromInt(0xFF0F2A44);
const _gris = PdfColor.fromInt(0xFF64748B);
const _bordure = PdfColor.fromInt(0xFFCBD5E1);

/// Documents PDF (fiche suiveuse, bon de livraison). Fonctions pures : testées sans écran.
class DocumentsPdf {
  DocumentsPdf({required this.l, required this.polices, required this.atelier});
  final AppLocalizations l;
  final PolicesPdf polices;
  final InfosAtelier atelier;

  pw.TextDirection get _sens => l.localeName == 'ar' ? pw.TextDirection.rtl : pw.TextDirection.ltr;
  /// Les tableaux du package pdf ne se retournent pas seuls en arabe.
  List<String> _ordre(List<String> colonnes) => l.localeName == 'ar' ? colonnes.reversed.toList() : colonnes;

  String _date(DateTime d) => DateFormat.yMMMd(l.localeName).format(d.toLocal());

  pw.Widget _entete(String titre, String numero) => pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(atelier.nom, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: _bleuNuit)),
            for (final k in ['adresse_atelier', 'telephone_atelier', 'email_atelier'])
              if (atelier.valeurs[k] != null) pw.Text(atelier.valeurs[k]!, style: const pw.TextStyle(fontSize: 8, color: _gris)),
          ]),
        ),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          pw.Text(titre, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _bleuNuit)),
          pw.Text(numero, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        ]),
      ]);

  pw.Widget _info(String libelle, String valeur) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 3),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.SizedBox(width: 70, child: pw.Text(libelle, style: const pw.TextStyle(fontSize: 8, color: _gris))),
          pw.Expanded(child: pw.Text(valeur, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))),
        ]),
      );

  // ------------------------------------------------------------------ Fiche suiveuse
  /// Une page A5 par travail : QR, pièce, opération, machine, ouvrier, et un tableau
  /// à remplir à la main (Date, Début, Fin, Pause, Motif, Qté OK, Signature).
  Future<Uint8List> fichesSuiveuses(List<TravailEnFile> travaux, {required List<Motif> motifsPause, required String Function(Motif) libelleMotif}) {
    final doc = pw.Document(theme: polices.theme(arabePrincipal: l.localeName == 'ar'), title: l.ficheSuiveuse, creator: 'UsiFlow');
    for (final t in travaux) {
      doc.addPage(pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(22),
        textDirection: _sens,
        build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          _entete(l.ficheSuiveuse, t.numero),
          pw.SizedBox(height: 10),
          pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Expanded(
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                _info(l.designation, t.designation),
                _info(l.operations, t.operation),
                _info(l.machine, t.machineNom),
                _info(l.ouvrier, t.ouvrierNom ?? ''),
                _info(l.quantite, '${t.affectation.quantite}'),
                if (t.brut != null) _info(l.brut, t.brut!),
                _info(l.delai, _date(t.delai)),
                if (t.affectation.retouche) _info('', l.retouche),
              ]),
            ),
            pw.SizedBox(width: 10),
            pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: contenuQrFiche(t.affectation), width: 78, height: 78),
          ]),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: _ordre([l.date, l.debut, l.fin, l.typeMotifPause, l.motifCode, l.quantiteOk, l.signature]),
            data: List.generate(6, (_) => List.filled(7, '')),
            headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: _bleuNuit),
            cellHeight: 22,
            border: pw.TableBorder.all(color: _bordure, width: 0.6),
          ),
          pw.SizedBox(height: 8),
          if (motifsPause.isNotEmpty)
            pw.Text(
              '${l.motifCode} : ${[for (var i = 0; i < motifsPause.length; i++) '${i + 1} = ${libelleMotif(motifsPause[i])}'].join('   ')}',
              style: const pw.TextStyle(fontSize: 8, color: _gris),
            ),
          pw.Spacer(),
          pw.Text(l.ficheAideImpression, style: const pw.TextStyle(fontSize: 7, color: _gris)),
        ]),
      ));
    }
    return doc.save();
  }

  // ------------------------------------------------------------------ Bon de livraison
  Future<Uint8List> bonLivraison(BonLivraison b, {required Client client, required bool avecPrix}) {
    final doc = pw.Document(theme: polices.theme(arabePrincipal: l.localeName == 'ar'), title: b.livraison.numeroBl, creator: 'UsiFlow');
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    final fiscal = [
      for (final k in ['nif', 'nis', 'rc', 'article_imposition'])
        if (atelier.valeurs[k] != null) '${k == 'article_imposition' ? 'AI' : k.toUpperCase()} : ${atelier.valeurs[k]}',
    ];
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      textDirection: _sens,
      build: (_) => [
        _entete(l.bonLivraison, b.livraison.numeroBl),
        if (fiscal.isNotEmpty) pw.Text(fiscal.join('   '), style: const pw.TextStyle(fontSize: 8, color: _gris)),
        pw.SizedBox(height: 18),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: _bordure)),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text(l.client, style: const pw.TextStyle(fontSize: 8, color: _gris)),
                pw.Text(client.societe, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                if (client.adresse != null) pw.Text(client.adresse!, style: const pw.TextStyle(fontSize: 9)),
                for (final (k, v) in [('NIF', client.nif), ('RC', client.rc), ('NIS', client.nis)])
                  if (v != null && v.isNotEmpty) pw.Text('$k : $v', style: const pw.TextStyle(fontSize: 8)),
              ]),
            ),
          ),
          pw.SizedBox(width: 16),
          pw.SizedBox(
            width: 200,
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              _info(l.date, _date(b.livraison.date)),
              if (b.livraison.recuPar != null && b.livraison.recuPar!.isNotEmpty) _info(l.recuPar, b.livraison.recuPar!),
            ]),
          ),
        ]),
        pw.SizedBox(height: 18),
        pw.TableHelper.fromTextArray(
          headers: _ordre([l.numero, l.designation, l.quantite, if (avecPrix) l.prixUnitaire, if (avecPrix) l.montant]),
          data: [
            for (final x in b.lignes)
              _ordre([
                x.numero,
                x.designation,
                '${x.quantite}',
                if (avecPrix) x.prixUnitaire == null ? '' : montant.format(x.prixUnitaire),
                if (avecPrix) x.prixUnitaire == null ? '' : montant.format(x.prixUnitaire! * x.quantite),
              ]),
          ],
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: _bleuNuit),
          cellStyle: const pw.TextStyle(fontSize: 9),
          border: pw.TableBorder.all(color: _bordure, width: 0.6),
        ),
        if (avecPrix && b.montant > 0)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 8),
            child: pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text('${l.totalHt} : ${montant.format(b.montant)} DA', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
            ),
          ),
        pw.SizedBox(height: 40),
        pw.Row(children: [
          pw.Expanded(child: pw.Text(l.signatureAtelier, style: const pw.TextStyle(fontSize: 9))),
          pw.Expanded(child: pw.Text(l.signatureClient, style: const pw.TextStyle(fontSize: 9))),
        ]),
      ],
    ));
    return doc.save();
  }

  // ------------------------------------------------------------------ Facture
  /// Facture A4 depuis un BL : coordonnées fiscales des deux parties, lignes du BL,
  /// total HT, TVA (si un taux est réglé), TTC, montant en lettres, RIB, mentions.
  Future<Uint8List> facture(Facture f, BonLivraison b, {required Client client, String? mentions}) {
    final doc = pw.Document(theme: polices.theme(arabePrincipal: l.localeName == 'ar'), title: f.numero, creator: 'UsiFlow');
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    final fiscal = [
      for (final k in ['nif', 'nis', 'rc', 'article_imposition'])
        if (atelier.valeurs[k] != null) '${k == 'article_imposition' ? 'AI' : k.toUpperCase()} : ${atelier.valeurs[k]}',
    ];
    final tva = f.tauxTvaPct;
    pw.Widget ligneTotal(String libelle, double v, {bool gras = false}) => pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
          pw.SizedBox(width: 120, child: pw.Text(libelle, style: pw.TextStyle(fontSize: 10, fontWeight: gras ? pw.FontWeight.bold : null))),
          pw.SizedBox(
            width: 110,
            child: pw.Text('${montant.format(v)} DA',
                textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: gras ? 12 : 10, fontWeight: gras ? pw.FontWeight.bold : null)),
          ),
        ]);
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      textDirection: _sens,
      build: (_) => [
        _entete(l.factureTitre, f.numero),
        if (fiscal.isNotEmpty) pw.Text(fiscal.join('   '), style: const pw.TextStyle(fontSize: 8, color: _gris)),
        pw.SizedBox(height: 18),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: _bordure)),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text(l.client, style: const pw.TextStyle(fontSize: 8, color: _gris)),
                pw.Text(client.societe, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                if (client.adresse != null) pw.Text(client.adresse!, style: const pw.TextStyle(fontSize: 9)),
                for (final (k, v) in [('NIF', client.nif), ('NIS', client.nis), ('RC', client.rc), ('AI', client.articleImposition)])
                  if (v != null && v.isNotEmpty) pw.Text('$k : $v', style: const pw.TextStyle(fontSize: 8)),
              ]),
            ),
          ),
          pw.SizedBox(width: 16),
          pw.SizedBox(
            width: 200,
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              _info(l.date, _date(f.date)),
              _info(l.bonLivraison, b.livraison.numeroBl),
              _info(l.dateLivraison, _date(b.livraison.date)),
            ]),
          ),
        ]),
        pw.SizedBox(height: 18),
        pw.TableHelper.fromTextArray(
          headers: _ordre([l.numero, l.designation, l.quantite, l.prixUnitaire, l.montant]),
          data: [
            for (final x in b.lignes)
              _ordre([
                x.numero,
                x.designation,
                '${x.quantite}',
                montant.format(x.prixUnitaire ?? 0),
                montant.format((x.prixUnitaire ?? 0) * x.quantite),
              ]),
          ],
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: _bleuNuit),
          cellStyle: const pw.TextStyle(fontSize: 9),
          border: pw.TableBorder.all(color: _bordure, width: 0.6),
        ),
        pw.SizedBox(height: 10),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            ligneTotal(l.totalHt, f.montantHt),
            if (tva != null) ligneTotal('${l.tva} ${montant.format(tva)} %', f.montantTtc - f.montantHt),
            ligneTotal(tva != null ? l.totalTtc : l.netAPayer, f.montantTtc, gras: true),
          ]),
        ),
        pw.SizedBox(height: 14),
        pw.Text('Arrêtée la présente facture à la somme de : ${MontantLettres.dinars(f.montantTtc)}.',
            textDirection: pw.TextDirection.ltr, style: const pw.TextStyle(fontSize: 10)),
        if (atelier.valeurs['rib'] != null) ...[
          pw.SizedBox(height: 10),
          pw.Text('RIB : ${atelier.valeurs['rib']}', style: const pw.TextStyle(fontSize: 9)),
        ],
        if (mentions != null && mentions.trim().isNotEmpty) ...[
          pw.SizedBox(height: 10),
          pw.Text(mentions.trim(), style: const pw.TextStyle(fontSize: 8, color: _gris)),
        ],
        pw.SizedBox(height: 36),
        pw.Row(children: [
          pw.Expanded(child: pw.Text(l.signatureAtelier, style: const pw.TextStyle(fontSize: 9))),
        ]),
      ],
    ));
    return doc.save();
  }

  // ------------------------------------------------------------------ Devis
  /// Devis A4 : lignes, prix unitaire HT, total HT, validité. Les temps et coûts
  /// internes (base du calcul) ne sont JAMAIS imprimés.
  Future<Uint8List> devis(DevisDetail d, {required Client client}) {
    final numero = d.devis.numero ?? l.devisProvisoire;
    final doc = pw.Document(theme: polices.theme(arabePrincipal: l.localeName == 'ar'), title: numero, creator: 'UsiFlow');
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    final fiscal = [
      for (final k in ['nif', 'nis', 'rc', 'article_imposition'])
        if (atelier.valeurs[k] != null) '${k == 'article_imposition' ? 'AI' : k.toUpperCase()} : ${atelier.valeurs[k]}',
    ];
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      textDirection: _sens,
      build: (_) => [
        _entete(l.devisTitre, numero),
        if (fiscal.isNotEmpty) pw.Text(fiscal.join('   '), style: const pw.TextStyle(fontSize: 8, color: _gris)),
        pw.SizedBox(height: 18),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: _bordure)),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text(l.client, style: const pw.TextStyle(fontSize: 8, color: _gris)),
                pw.Text(client.societe, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                if (client.adresse != null) pw.Text(client.adresse!, style: const pw.TextStyle(fontSize: 9)),
              ]),
            ),
          ),
          pw.SizedBox(width: 16),
          pw.SizedBox(
            width: 200,
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              _info(l.date, _date(d.devis.date)),
              _info(l.devisValidite, l.devisValiditeJours(d.devis.validiteJours)),
            ]),
          ),
        ]),
        pw.SizedBox(height: 18),
        pw.TableHelper.fromTextArray(
          headers: _ordre([l.designation, l.reference, l.quantite, l.prixUnitaire, l.montant]),
          data: [
            for (final x in d.lignes)
              _ordre([
                x.designation,
                x.reference ?? '',
                '${x.quantite}',
                montant.format(x.prixUnitaire),
                montant.format(x.prixUnitaire * x.quantite),
              ]),
          ],
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: _bleuNuit),
          cellStyle: const pw.TextStyle(fontSize: 9),
          border: pw.TableBorder.all(color: _bordure, width: 0.6),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8),
          child: pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text('${l.totalHt} : ${montant.format(d.totalHt)} DA', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          ),
        ),
        if (d.devis.note != null) ...[
          pw.SizedBox(height: 14),
          pw.Text(d.devis.note!, style: const pw.TextStyle(fontSize: 9)),
        ],
        pw.SizedBox(height: 40),
        pw.Row(children: [
          pw.Expanded(child: pw.Text(l.signatureAtelier, style: const pw.TextStyle(fontSize: 9))),
          pw.Expanded(child: pw.Text(l.devisBonPourAccord, style: const pw.TextStyle(fontSize: 9))),
        ]),
      ],
    ));
    return doc.save();
  }

  // ------------------------------------------------------------------ Rapport hebdomadaire
  /// Rapport du patron, A4 : chiffres de la semaine, pièces en retard, arrêts par motif, TRS.
  Future<Uint8List> rapportSemaine(RapportSemaine r, {required String Function(Motif?) libelleMotif}) {
    final titre = l.rapportSemaineTitre;
    final periode = '${_date(r.debut)} → ${_date(r.fin.subtract(const Duration(days: 1)))}';
    final doc = pw.Document(theme: polices.theme(arabePrincipal: l.localeName == 'ar'), title: '$titre $periode', creator: 'UsiFlow');
    final montant = NumberFormat.decimalPatternDigits(locale: l.localeName, decimalDigits: 2);
    String duree(Duration d) => '${d.inHours} h ${(d.inMinutes % 60).toString().padLeft(2, '0')}';
    String pct(double? v) => v == null ? '—' : '${(v * 100).toStringAsFixed(0)} %';
    pw.Widget chiffre(String libelle, String valeur) => pw.Expanded(
          child: pw.Container(
            margin: const pw.EdgeInsets.all(3),
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: _bordure), borderRadius: pw.BorderRadius.circular(4)),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(valeur, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: _bleuNuit)),
              pw.Text(libelle, style: const pw.TextStyle(fontSize: 8, color: _gris)),
            ]),
          ),
        );
    pw.Widget section(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
          child: pw.Text(t, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: _bleuNuit)),
        );
    pw.Widget tableau(List<String> entetes, List<List<String>> lignes) => pw.TableHelper.fromTextArray(
          headers: _ordre(entetes),
          data: [for (final x in lignes) _ordre(x)],
          headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: _bleuNuit),
          cellStyle: const pw.TextStyle(fontSize: 8),
          border: pw.TableBorder.all(color: _bordure, width: 0.6),
        );
    final qualite = r.piecesControlees == 0 ? null : (r.piecesControlees - r.piecesRejetees) / r.piecesControlees;
    final trsActifs = r.trs.where((t) => t.marche + t.arret > Duration.zero).toList();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      textDirection: _sens,
      build: (_) => [
        _entete(titre, periode),
        pw.SizedBox(height: 12),
        pw.Row(children: [
          chiffre(l.rapportCommandesRecues, '${r.commandesRecues} (${r.piecesCommandees} ${l.rapportPieces})'),
          chiffre(l.rapportPiecesLivrees, '${r.piecesLivrees} · ${r.blEmis} BL'),
          chiffre(l.rapportMontantLivre, '${montant.format(r.montantLivreHt)} DA'),
        ]),
        pw.Row(children: [
          chiffre(l.rapportEncaisse, '${montant.format(r.encaisse)} DA'),
          chiffre(l.trsQualite, '${pct(qualite)} (${r.piecesRejetees} / ${r.piecesControlees})'),
          chiffre(l.rapportTempsArret, duree(r.arrets.total)),
        ]),
        section('${l.tuileEnRetard} (${r.enRetard.length})'),
        if (r.enRetard.isEmpty)
          pw.Text(l.aucuneAlerteDelai, style: const pw.TextStyle(fontSize: 9))
        else
          tableau([l.numero, l.designation, l.client, l.delai], [
            for (final p in r.enRetard.take(40)) [p.numero, p.piece.designation, p.societe, _date(p.delai)],
          ]),
        section(l.rapportArretsParMotif),
        if (r.arrets.parMotif.isEmpty)
          pw.Text(l.aucunArret, style: const pw.TextStyle(fontSize: 9))
        else
          tableau([l.rapportMotif, l.rapportNombre, l.rapportDuree], [
            for (final t in r.arrets.parMotif) [libelleMotif(t.motif), '${t.nombre}', duree(t.duree)],
          ]),
        section(l.trsTitre),
        if (trsActifs.isEmpty)
          pw.Text(l.trsAucuneDonnee, style: const pw.TextStyle(fontSize: 9))
        else
          tableau([l.machine, l.enMarche, l.arrets, l.trsDisponibilite, l.trsPerformance, l.trsQualite, 'TRS'], [
            for (final t in trsActifs)
              [t.machine.nom, duree(t.marche), duree(t.arret), pct(t.disponibilite), pct(t.performance), pct(t.qualite), pct(t.trs)],
          ]),
        pw.SizedBox(height: 6),
        pw.Text(l.trsFormules, style: const pw.TextStyle(fontSize: 7, color: _gris)),
      ],
    ));
    return doc.save();
  }
}
