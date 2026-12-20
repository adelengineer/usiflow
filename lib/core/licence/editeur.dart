import 'dart:convert';
import 'dart:math' show Random;

import 'package:cryptography/cryptography.dart';

import 'licence.dart';

/// Demande de transfert copiée par le client (Paramètres → Licence → « Copier la demande
/// de transfert ») quand sa base a été déplacée sur un nouveau PC.
class DemandeTransfert {
  const DemandeTransfert({required this.societe, required this.fin, required this.ancienCode, required this.nouveauCode});
  final String societe;
  final DateTime fin;
  final String ancienCode;
  final String nouveauCode;
}

/// Logique de l'outil éditeur (générateur de licences sur le PC d'Adel, jamais chez un client).
///
/// Fichier de clé privée `usiflow-editeur.key` : la graine Ed25519 (32 octets) en base64url,
/// sur une ligne. Qui a ce fichier peut fabriquer des licences : il ne quitte jamais le PC
/// de l'éditeur (+ une copie de secours sur clé USB).
abstract final class OutilEditeur {
  static const fichierCle = 'usiflow-editeur.key';
  static const fichierJournal = 'licences-emises.csv';
  static const enteteJournal = 'Émise le;Société;Code machine;Fin;Clé';

  /// Nouvelle paire de clés : (graine à garder secrète, clé publique à mettre dans
  /// [ReglesLicence.clePublique]).
  static Future<({String graine, String clePublique})> nouvellePaire() async {
    final r = Random.secure();
    final graine = List<int>.generate(32, (_) => r.nextInt(256));
    return (graine: base64Url.encode(graine), clePublique: await clePubliqueDe(graine));
  }

  static Future<String> clePubliqueDe(List<int> graine) async {
    final paire = await Ed25519().newKeyPairFromSeed(graine);
    return base64Url.encode((await paire.extractPublicKey()).bytes);
  }

  /// Lit le contenu du fichier de clé ; null s'il est abîmé.
  static List<int>? lireGraine(String contenu) {
    try {
      final g = base64Url.decode(contenu.trim());
      return g.length == 32 ? g : null;
    } on FormatException {
      return null;
    }
  }

  /// La clé privée correspond-elle à la clé publique intégrée dans UsiFlow ?
  /// Sinon les licences générées seraient refusées par le programme des clients.
  static Future<bool> correspondAuProgramme(List<int> graine, {String clePublique = ReglesLicence.clePublique}) async =>
      await clePubliqueDe(graine) == clePublique;

  /// Signe puis revérifie la licence avec la clé publique du programme (aucune clé
  /// inutilisable ne sort de l'outil).
  static Future<String> generer({
    required List<int> graine,
    required String codeMachine,
    required String societe,
    required DateTime fin,
    required DateTime aujourdhui,
    String clePublique = ReglesLicence.clePublique,
  }) async {
    final code = codeMachine.trim().toUpperCase();
    if (!codeValide(code)) throw const LicenceException(ErreurLicence.format);
    final cle = await CodecLicence.signer(
      Licence(
        codeMachine: code,
        societe: societe.trim(),
        fin: DateTime(fin.year, fin.month, fin.day),
        emise: DateTime(aujourdhui.year, aujourdhui.month, aujourdhui.day),
      ),
      graine,
    );
    await CodecLicence.verifier(cle, codeMachine: code, clePublique: clePublique);
    return cle;
  }

  /// Code machine affiché par UsiFlow : 16 caractères hexadécimaux (tirets facultatifs).
  static bool codeValide(String code) => RegExp(r'^[0-9A-F]{16}$').hasMatch(CodecLicence.normaliserCode(code));

  /// Remet le code sous la forme affichée par UsiFlow : XXXX-XXXX-XXXX-XXXX.
  static String formaterCode(String code) {
    final c = CodecLicence.normaliserCode(code);
    if (c.length != 16) return code.trim().toUpperCase();
    return [for (var i = 0; i < 16; i += 4) c.substring(i, i + 4)].join('-');
  }

  /// Date saisie : JJ/MM/AAAA, JJ-MM-AAAA ou AAAA-MM-JJ. null si invalide.
  static DateTime? lireDate(String texte) {
    final t = texte.trim();
    var m = RegExp(r'^(\d{1,2})[/.-](\d{1,2})[/.-](\d{4})$').firstMatch(t);
    int? j, mo, a;
    if (m != null) {
      j = int.parse(m[1]!);
      mo = int.parse(m[2]!);
      a = int.parse(m[3]!);
    } else {
      m = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(t);
      if (m == null) return null;
      a = int.parse(m[1]!);
      mo = int.parse(m[2]!);
      j = int.parse(m[3]!);
    }
    final d = DateTime(a, mo, j);
    // Refuse 31/02 (que DateTime transformerait en 3 mars).
    return d.year == a && d.month == mo && d.day == j ? d : null;
  }

  /// Fin par défaut d'un abonnement d'un an : la veille du même jour l'an prochain.
  static DateTime finUnAn(DateTime aujourdhui) => DateTime(aujourdhui.year + 1, aujourdhui.month, aujourdhui.day - 1);

  /// Lit le texte de demande de transfert (lignes « Clé : valeur », dans n'importe quel ordre).
  static DemandeTransfert? lireDemandeTransfert(String texte) {
    String? val(String debut) {
      for (final l in const LineSplitter().convert(texte)) {
        final i = l.indexOf(':');
        if (i > 0 && l.substring(0, i).trim().toLowerCase() == debut) return l.substring(i + 1).trim();
      }
      return null;
    }

    final societe = val('société');
    final fin = val('fin de la licence');
    final ancien = val('ancien code machine');
    final nouveau = val('nouveau code machine');
    final f = fin == null ? null : lireDate(fin);
    if (societe == null || f == null || ancien == null || nouveau == null || !codeValide(nouveau)) return null;
    return DemandeTransfert(societe: societe, fin: f, ancienCode: ancien, nouveauCode: formaterCode(nouveau));
  }

  /// Ligne du journal des licences émises (CSV « ; » pour Excel en français).
  static String ligneJournal({
    required DateTime emise,
    required String societe,
    required String code,
    required DateTime fin,
    required String cle,
  }) {
    String champ(String s) => '"${s.replaceAll('"', '""')}"';
    return [_jour(emise), champ(societe), code, _jour(fin), cle].join(';');
  }

  /// Nom de fichier .lic sûr sous Windows (le code machine le distingue d'un transfert).
  static String nomFichierLicence(String societe, String code, DateTime fin) {
    var s = societe.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s.isEmpty) s = 'Client';
    if (s.length > 60) s = s.substring(0, 60).trim();
    final c = CodecLicence.normaliserCode(code);
    return '$s - ${c.length >= 4 ? c.substring(c.length - 4) : c} - fin ${_jour(fin)}.lic';
  }

  static String _jour(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
