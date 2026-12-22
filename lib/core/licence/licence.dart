import 'dart:convert';
import 'dart:io';
import 'dart:math' show Random;

import 'package:crypto/crypto.dart' show sha256;
import 'package:cryptography/cryptography.dart';

/// Licence UsiFlow (décision d'Adel, 2026-12-12) :
/// - le Serveur affiche un « code machine » ;
/// - l'éditeur signe (Ed25519) code machine + société + date de fin → clé de licence ;
/// - vérification hors ligne avec la clé publique intégrée ci-dessous ;
/// - 30 jours d'essai sans clé ; alerte 30 jours avant la fin ; 7 jours de grâce ;
///   ensuite lecture seule (plus de nouvelles commandes ni de devis).
abstract final class ReglesLicence {
  static const joursEssai = 30;
  static const joursAlerte = 30;
  static const joursGrace = 7;

  /// Clé publique de l'éditeur (Ed25519, base64url). La clé privée correspondante
  /// n'est JAMAIS dans le code : elle reste chez l'éditeur (fichier usiflow-editeur.key).
  static const clePublique = 'rUDa3Ns80RM0hYxvrpOGbLs2RFdjUplOR_n-l4HbFrk=';
  static const prefixe = 'USF1';
}

/// Contenu signé d'une licence.
class Licence {
  const Licence({required this.codeMachine, required this.societe, required this.fin, required this.emise});
  final String codeMachine;
  final String societe;

  /// Dernier jour inclus (date locale, sans heure).
  final DateTime fin;
  final DateTime emise;

  static String _jour(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, Object?> toJson() => {'v': 1, 'm': codeMachine, 's': societe, 'e': _jour(fin), 'i': _jour(emise)};

  static Licence fromJson(Map<String, Object?> j) => Licence(
    codeMachine: j['m']! as String,
    societe: j['s']! as String,
    fin: DateTime.parse(j['e']! as String),
    emise: DateTime.parse(j['i']! as String),
  );
}

enum ErreurLicence { format, signature, autreMachine }

class LicenceException implements Exception {
  const LicenceException(this.erreur);
  final ErreurLicence erreur;
  @override
  String toString() => 'LicenceException($erreur)';
}

/// Signature et vérification (sans état, testées).
abstract final class CodecLicence {
  static final _algo = Ed25519();

  /// Clé texte : `USF1.<contenu base64url>.<signature base64url>`
  static Future<String> signer(Licence l, List<int> clePrivee) async {
    final paire = await _algo.newKeyPairFromSeed(clePrivee);
    final contenu = utf8.encode(jsonEncode(l.toJson()));
    final sig = await _algo.sign(contenu, keyPair: paire);
    return '${ReglesLicence.prefixe}.${base64Url.encode(contenu)}.${base64Url.encode(sig.bytes)}';
  }

  /// Vérifie la signature et la machine ; renvoie la licence.
  /// [verifierMachine] = false : seule la signature compte (X1 : base déplacée sur un autre PC).
  static Future<Licence> verifier(
    String cle, {
    required String codeMachine,
    String clePublique = ReglesLicence.clePublique,
    bool verifierMachine = true,
  }) async {
    // Seuls les caractères d'une clé comptent : espaces, retours à la ligne, BOM d'un .lic
    // enregistré avec le Bloc-notes… sont ignorés.
    final morceaux = cle.replaceAll(RegExp(r'[^A-Za-z0-9_\-=.]'), '').split('.');
    if (morceaux.length != 3 || morceaux[0] != ReglesLicence.prefixe || morceaux[1].isEmpty || morceaux[2].isEmpty) {
      throw const LicenceException(ErreurLicence.format);
    }
    final List<int> contenu, sig;
    try {
      contenu = base64Url.decode(morceaux[1]);
      sig = base64Url.decode(morceaux[2]);
    } on FormatException {
      throw const LicenceException(ErreurLicence.format);
    }
    final pub = SimplePublicKey(base64Url.decode(clePublique), type: KeyPairType.ed25519);
    final ok = await _algo.verify(contenu, signature: Signature(sig, publicKey: pub));
    if (!ok) throw const LicenceException(ErreurLicence.signature);
    final Licence l;
    try {
      l = Licence.fromJson((jsonDecode(utf8.decode(contenu)) as Map).cast<String, Object?>());
    } on Object {
      throw const LicenceException(ErreurLicence.format);
    }
    if (verifierMachine && normaliserCode(l.codeMachine) != normaliserCode(codeMachine)) {
      throw const LicenceException(ErreurLicence.autreMachine);
    }
    return l;
  }

  static String normaliserCode(String c) => c.toUpperCase().replaceAll(RegExp(r'[^0-9A-Z]'), '');
}

enum StatutLicence { essai, active, alerte, grace, expiree }

class EtatLicence {
  const EtatLicence({required this.statut, required this.joursRestants, this.licence, this.horlogeReculee = false, this.transfertJours});
  final StatutLicence statut;

  /// Jours avant la fin (essai ou licence) ; négatif pendant la grâce.
  final int joursRestants;
  final Licence? licence;

  /// L'heure du PC est antérieure à la dernière date vue : la date vue est utilisée.
  final bool horlogeReculee;

  /// X1 — la licence installée est celle d'un AUTRE PC (base déplacée / restaurée) :
  /// elle reste valable encore ce nombre de jours, le temps de demander le transfert.
  final int? transfertJours;

  bool get lectureSeule => statut == StatutLicence.expiree;

  Map<String, Object?> toJson() => {
    'statut': statut.name,
    'jours': joursRestants,
    'societe': licence?.societe,
    'fin': licence == null ? null : Licence._jour(licence!.fin),
    'horloge_reculee': horlogeReculee,
    if (transfertJours != null) 'transfert': transfertJours,
  };

  /// Règles pures (testées). [maintenant] et [derniereDateVue] en heure locale.
  static EtatLicence calculer({
    required DateTime maintenant,
    required DateTime premierDemarrage,
    DateTime? derniereDateVue,
    Licence? licence,
  }) {
    final recul = derniereDateVue != null && maintenant.isBefore(derniereDateVue.subtract(const Duration(hours: 24)));
    final m = recul ? derniereDateVue : maintenant;
    final aujourdhui = DateTime(m.year, m.month, m.day);
    if (licence == null) {
      final debut = DateTime(premierDemarrage.year, premierDemarrage.month, premierDemarrage.day);
      final reste = ReglesLicence.joursEssai - aujourdhui.difference(debut).inDays;
      return EtatLicence(statut: reste > 0 ? StatutLicence.essai : StatutLicence.expiree, joursRestants: reste, horlogeReculee: recul);
    }
    final fin = DateTime(licence.fin.year, licence.fin.month, licence.fin.day);
    final reste = fin.difference(aujourdhui).inDays; // 0 = dernier jour
    final statut = reste > ReglesLicence.joursAlerte
        ? StatutLicence.active
        : reste >= 0
        ? StatutLicence.alerte
        : reste >= -ReglesLicence.joursGrace
        ? StatutLicence.grace
        : StatutLicence.expiree;
    return EtatLicence(statut: statut, joursRestants: reste, licence: licence, horlogeReculee: recul);
  }
}

/// Code machine du Serveur : empreinte de l'identifiant Windows (MachineGuid),
/// sinon d'un identifiant tiré au hasard et gardé dans le dossier des données.
abstract final class CodeMachine {
  static String depuisIdentifiant(String id) {
    final h = sha256.convert(utf8.encode('usiflow:${id.trim().toLowerCase()}')).toString().toUpperCase().substring(0, 16);
    return [for (var i = 0; i < 16; i += 4) h.substring(i, i + 4)].join('-');
  }

  static Future<String> lire(Directory dossierDonnees) async {
    String? id;
    if (Platform.isWindows) {
      try {
        final r = await Process.run('reg', ['query', r'HKLM\SOFTWARE\Microsoft\Cryptography', '/v', 'MachineGuid']);
        final m = RegExp(r'MachineGuid\s+REG_SZ\s+([0-9a-fA-F-]+)').firstMatch('${r.stdout}');
        id = m?.group(1);
      } on Object catch (_) {}
    }
    if (id == null) {
      final f = File('${dossierDonnees.path}${Platform.pathSeparator}identifiant-machine.txt');
      if (await f.exists()) {
        id = (await f.readAsString()).trim();
      } else {
        final r = Random.secure();
        final rnd = List<int>.generate(16, (_) => r.nextInt(256));
        id = base64Url.encode(rnd);
        await f.writeAsString(id, flush: true);
      }
    }
    return depuisIdentifiant(id);
  }
}
