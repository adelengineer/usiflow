import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Cellule : texte, nombre, date (jour) ou lien vers un fichier.
sealed class CelluleXlsx {
  const CelluleXlsx();
}

class Texte extends CelluleXlsx {
  const Texte(this.valeur);
  final String valeur;
}

class Nombre extends CelluleXlsx {
  const Nombre(this.valeur, {this.decimales = false});
  final num valeur;
  final bool decimales;
}

class Jour extends CelluleXlsx {
  const Jour(this.valeur);
  final DateTime valeur;
}

/// Lien cliquable (chemin relatif au fichier Excel, ex. `Fichiers/plan.pdf`).
class Lien extends CelluleXlsx {
  const Lien(this.texte, this.cible);
  final String texte;
  final String cible;
}

class FeuilleXlsx {
  FeuilleXlsx(this.nom, this.entetes, {this.largeurs});
  final String nom;
  final List<String> entetes;
  final List<double>? largeurs;
  final List<List<CelluleXlsx?>> lignes = [];
}

/// Écrit un classeur .xlsx (Office Open XML) sans dépendance lourde :
/// en-tête en gras sur fond bleu nuit, volet figé, filtre automatique,
/// dates au format jj/mm/aaaa, liens hypertextes vers les fichiers joints.
abstract final class Xlsx {
  static Uint8List ecrire(List<FeuilleXlsx> feuilles) {
    final a = Archive();
    void ajouter(String nom, String contenu) {
      final o = utf8.encode(contenu);
      a.addFile(ArchiveFile(nom, o.length, o));
    }

    ajouter(
      '[Content_Types].xml',
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
          '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
          '<Default Extension="xml" ContentType="application/xml"/>'
          '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
          '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
          '${[for (var i = 1; i <= feuilles.length; i++) '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'].join()}'
          '</Types>',
    );
    ajouter(
      '_rels/.rels',
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
          '</Relationships>',
    );
    ajouter(
      'xl/workbook.xml',
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
          '<sheets>${[for (var i = 0; i < feuilles.length; i++) '<sheet name="${_xml(_nomFeuille(feuilles[i].nom))}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}</sheets>'
          '<definedNames>${[for (var i = 0; i < feuilles.length; i++)
            if (feuilles[i].lignes.isNotEmpty) '<definedName name="_xlnm._FilterDatabase" localSheetId="$i" hidden="1">\'${_xml(_nomFeuille(feuilles[i].nom))}\'!\$A\$1:\$${_colonne(feuilles[i].entetes.length - 1)}\$${feuilles[i].lignes.length + 1}</definedName>'].join()}</definedNames>'
          '</workbook>',
    );
    ajouter(
      'xl/_rels/workbook.xml.rels',
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '${[for (var i = 1; i <= feuilles.length; i++) '<Relationship Id="rId$i" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet$i.xml"/>'].join()}'
          '<Relationship Id="rId${feuilles.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
          '</Relationships>',
    );
    // Styles : 0 normal, 1 en-tête, 2 date, 3 lien, 4 nombre décimal.
    ajouter(
      'xl/styles.xml',
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
          '<numFmts count="2"><numFmt numFmtId="164" formatCode="dd/mm/yyyy"/><numFmt numFmtId="165" formatCode="#,##0.00"/></numFmts>'
          '<fonts count="3"><font><sz val="11"/><name val="Calibri"/></font>'
          '<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>'
          '<font><u/><sz val="11"/><color rgb="FF1F5F8B"/><name val="Calibri"/></font></fonts>'
          '<fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>'
          '<fill><patternFill patternType="solid"><fgColor rgb="FF0F2A44"/><bgColor indexed="64"/></patternFill></fill></fills>'
          '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
          '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
          '<cellXfs count="5"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
          '<xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>'
          '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
          '<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
          '<xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/></cellXfs>'
          '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
          '</styleSheet>',
    );

    for (var i = 0; i < feuilles.length; i++) {
      final f = feuilles[i];
      final liens = <(String, String)>[]; // (référence, cible)
      final sb = StringBuffer()
        ..write(
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
          '<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>'
          '<cols>',
        );
      for (var c = 0; c < f.entetes.length; c++) {
        final w = f.largeurs != null && c < f.largeurs!.length ? f.largeurs![c] : 16.0;
        sb.write('<col min="${c + 1}" max="${c + 1}" width="$w" customWidth="1"/>');
      }
      sb.write('</cols><sheetData><row r="1">');
      for (var c = 0; c < f.entetes.length; c++) {
        sb.write('<c r="${_colonne(c)}1" t="inlineStr" s="1"><is><t>${_xml(f.entetes[c])}</t></is></c>');
      }
      sb.write('</row>');
      for (var r = 0; r < f.lignes.length; r++) {
        final n = r + 2;
        sb.write('<row r="$n">');
        final ligne = f.lignes[r];
        for (var c = 0; c < ligne.length; c++) {
          final cel = ligne[c];
          if (cel == null) continue;
          final ref = '${_colonne(c)}$n';
          switch (cel) {
            case Texte(:final valeur):
              sb.write('<c r="$ref" t="inlineStr"><is><t xml:space="preserve">${_xml(valeur)}</t></is></c>');
            case Nombre(:final valeur, :final decimales):
              sb.write('<c r="$ref"${decimales ? ' s="4"' : ''}><v>$valeur</v></c>');
            case Jour(:final valeur):
              sb.write('<c r="$ref" s="2"><v>${_serieExcel(valeur)}</v></c>');
            case Lien(:final texte, :final cible):
              liens.add((ref, cible));
              sb.write('<c r="$ref" t="inlineStr" s="3"><is><t xml:space="preserve">${_xml(texte)}</t></is></c>');
          }
        }
        sb.write('</row>');
      }
      sb.write('</sheetData>');
      if (f.lignes.isNotEmpty) sb.write('<autoFilter ref="A1:${_colonne(f.entetes.length - 1)}${f.lignes.length + 1}"/>');
      if (liens.isNotEmpty) {
        sb.write('<hyperlinks>');
        for (var k = 0; k < liens.length; k++) {
          sb.write('<hyperlink ref="${liens[k].$1}" r:id="rId${k + 1}"/>');
        }
        sb.write('</hyperlinks>');
        ajouter(
          'xl/worksheets/_rels/sheet${i + 1}.xml.rels',
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
              '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
              '${[for (var k = 0; k < liens.length; k++) '<Relationship Id="rId${k + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" Target="${_xml(_cibleUri(liens[k].$2))}" TargetMode="External"/>'].join()}'
              '</Relationships>',
        );
      }
      sb.write('</worksheet>');
      ajouter('xl/worksheets/sheet${i + 1}.xml', sb.toString());
    }
    return Uint8List.fromList(ZipEncoder().encode(a));
  }

  /// A, B, …, Z, AA, AB…
  static String _colonne(int i) {
    var n = i + 1;
    final sb = StringBuffer();
    while (n > 0) {
      final r = (n - 1) % 26;
      sb.write(String.fromCharCode(65 + r));
      n = (n - 1) ~/ 26;
    }
    return sb.toString().split('').reversed.join();
  }

  /// Numéro de série Excel d'un jour (1900, sans heure).
  static int _serieExcel(DateTime d) => DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(1899, 12, 30)).inDays;

  static String _nomFeuille(String n) {
    final s = n.replaceAll(RegExp(r'[\\/?*\[\]:]'), ' ').trim();
    return s.length > 31 ? s.substring(0, 31) : (s.isEmpty ? 'Feuille' : s);
  }

  /// Chemin relatif encodé (espaces, accents, arabe) ; séparateurs « / ».
  static String _cibleUri(String chemin) => chemin.replaceAll(r'\', '/').split('/').map(Uri.encodeComponent).join('/');

  static String _xml(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');
}
