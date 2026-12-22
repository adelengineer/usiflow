// UsiFlow — Générateur de licences (outil de l'ÉDITEUR, jamais donné à un client).
//
// Compilé par la CI Windows en « UsiFlow-Generateur-Licence.exe ». Il cherche la clé
// privée `usiflow-editeur.key` dans son propre dossier (ou le dossier courant).
//
//   UsiFlow-Generateur-Licence.exe                 menu interactif
//   UsiFlow-Generateur-Licence.exe --nouvelle-cle  crée une NOUVELLE paire de clés
//                                                   (à faire une seule fois ; il faut ensuite
//                                                   mettre la clé publique dans le programme)
//
// Pour l'essayer sans Windows :  dart run tool/generateur_licence.dart
import 'dart:convert';
import 'dart:io';

import 'package:usiflow/core/licence/editeur.dart';
import 'package:usiflow/core/licence/licence.dart';

late final Encoding _entree;

Future<void> main(List<String> args) async {
  _entree = await _consoleUtf8();
  final dossier = _dossierOutil();
  if (args.contains('--nouvelle-cle')) {
    await _nouvelleCle(dossier);
    return;
  }
  _titre();
  final graine = await _chargerCle(dossier);
  if (graine == null) {
    _pause();
    exitCode = 1;
    return;
  }
  while (true) {
    stdout.writeln();
    stdout.writeln('  1. Nouvelle licence (ou renouvellement)');
    stdout.writeln('  2. Transfert vers un nouveau PC (demande copiée par le client)');
    stdout.writeln('  3. Vérifier une clé de licence');
    stdout.writeln('  4. Quitter');
    final choix = _demander('Votre choix');
    try {
      switch (choix) {
        case '1':
          await _nouvelleLicence(dossier, graine);
        case '2':
          await _transfert(dossier, graine);
        case '3':
          await _verifier();
        case '4' || 'q' || 'Q' || '':
          return;
        default:
          stdout.writeln('Choix inconnu.');
      }
    } on _Annule {
      stdout.writeln('Annulé.');
    }
  }
}

// ------------------------------------------------------------------ Actions

Future<void> _nouvelleLicence(Directory dossier, List<int> graine) async {
  final code = _demanderCode('Code machine du client (Paramètres → Licence sur son PC Serveur)')!;
  final societe = _demanderTexte('Société (nom affiché dans le programme du client)');
  final aujourdhui = _aujourdhui();
  final defaut = OutilEditeur.finUnAn(aujourdhui);
  final fin = _demanderDate('Dernier jour de la licence (JJ/MM/AAAA)', defaut: defaut);
  if (!fin.isAfter(aujourdhui)) {
    stdout.writeln('Attention : cette date est déjà passée ; la licence serait expirée.');
    if (!_oui('Continuer quand même ?')) throw const _Annule();
  }
  stdout.writeln();
  stdout.writeln('  Société      : $societe');
  stdout.writeln('  Code machine : $code');
  stdout.writeln('  Valable jusqu\'au ${_jj(fin)} inclus');
  if (!_oui('Générer cette licence ?')) throw const _Annule();
  await _emettre(dossier, graine, code: code, societe: societe, fin: fin);
}

Future<void> _transfert(Directory dossier, List<int> graine) async {
  stdout.writeln('Collez le texte de la demande (5 lignes), puis une ligne vide :');
  final lignes = <String>[];
  while (true) {
    final l = stdin.readLineSync(encoding: _entree);
    if (l == null || l.trim().isEmpty) {
      if (lignes.isEmpty) continue;
      break;
    }
    lignes.add(l);
  }
  final d = OutilEditeur.lireDemandeTransfert(lignes.join('\n'));
  if (d == null) {
    stdout.writeln(
      'Texte non reconnu. Il doit contenir « Société », « Fin de la licence », « Ancien code machine » et « Nouveau code machine ».',
    );
    return;
  }
  stdout.writeln();
  stdout.writeln('  Société        : ${d.societe}');
  stdout.writeln('  Ancien code    : ${d.ancienCode}');
  stdout.writeln('  Nouveau code   : ${d.nouveauCode}');
  stdout.writeln('  Fin (inchangée): ${_jj(d.fin)}');
  stdout.writeln('Vérifiez dans le journal que l\'ancien code a bien une licence payée jusqu\'à cette date.');
  stdout.writeln(
    'L\'ancienne clé ne peut pas être annulée à distance (hors ligne) : n\'émettez un transfert que si l\'ancien PC est hors service ou remplacé.',
  );
  if (!_oui('Générer la licence pour le nouveau PC ?')) throw const _Annule();
  await _emettre(dossier, graine, code: d.nouveauCode, societe: d.societe, fin: d.fin, note: 'transfert depuis ${d.ancienCode}');
}

Future<void> _verifier() async {
  final cle = _demanderTexte('Collez la clé (USF1....)');
  final code = _demanderCode('Code machine attendu (Entrée = ne pas vérifier)', facultatif: true);
  try {
    final l = await CodecLicence.verifier(cle, codeMachine: code ?? '', verifierMachine: code != null);
    stdout.writeln('Clé VALIDE : ${l.societe}, code ${l.codeMachine}, émise le ${_jj(l.emise)}, jusqu\'au ${_jj(l.fin)} inclus.');
  } on LicenceException catch (e) {
    stdout.writeln(switch (e.erreur) {
      ErreurLicence.format => 'Clé INVALIDE : format incorrect (clé incomplète ?).',
      ErreurLicence.signature => 'Clé INVALIDE : signature fausse (clé modifiée, ou faite avec une autre clé éditeur).',
      ErreurLicence.autreMachine => 'Clé valable, mais pour un AUTRE code machine.',
    });
  }
}

Future<void> _emettre(
  Directory dossier,
  List<int> graine, {
  required String code,
  required String societe,
  required DateTime fin,
  String? note,
}) async {
  final aujourdhui = _aujourdhui();
  final cle = await OutilEditeur.generer(graine: graine, codeMachine: code, societe: societe, fin: fin, aujourdhui: aujourdhui);
  // Fichier .lic à envoyer au client (WhatsApp, e-mail, clé USB).
  final dossierLic = Directory('${dossier.path}${Platform.pathSeparator}Licences');
  await dossierLic.create(recursive: true);
  final lic = File('${dossierLic.path}${Platform.pathSeparator}${OutilEditeur.nomFichierLicence(societe, code, fin)}');
  await lic.writeAsString('$cle\r\n', flush: true);
  // Journal de toutes les licences émises (ouvrable dans Excel).
  final journal = File('${dossier.path}${Platform.pathSeparator}${OutilEditeur.fichierJournal}');
  final nouveau = !await journal.exists();
  final ligne = OutilEditeur.ligneJournal(
    emise: aujourdhui,
    societe: note == null ? societe : '$societe ($note)',
    code: code,
    fin: fin,
    cle: cle,
  );
  await journal.writeAsString(
    '${nouveau ? '\uFEFF${OutilEditeur.enteteJournal}\r\n' : ''}$ligne\r\n',
    mode: FileMode.append,
    encoding: utf8,
    flush: true,
  );
  final copiee = await _copierPressePapiers(cle);
  stdout.writeln();
  stdout.writeln('=================== CLÉ DE LICENCE ===================');
  stdout.writeln(cle);
  stdout.writeln('======================================================');
  stdout.writeln(copiee ? 'Clé copiée dans le presse-papiers (Ctrl+V pour la coller dans WhatsApp).' : '');
  stdout.writeln('Fichier à envoyer au client : ${lic.path}');
  stdout.writeln('Le client l\'installe dans Paramètres → Licence (« Coller la clé » ou « Ouvrir un fichier .lic »).');
  stdout.writeln('Journal : ${journal.path}');
}

Future<void> _nouvelleCle(Directory dossier) async {
  final f = File('${dossier.path}${Platform.pathSeparator}${OutilEditeur.fichierCle}');
  if (await f.exists()) {
    stdout.writeln('Une clé existe déjà : ${f.path}');
    stdout.writeln('Refusé : la remplacer rendrait impossible le renouvellement des licences déjà vendues.');
    stdout.writeln('(Si vous voulez vraiment changer de clé, déplacez d\'abord l\'ancienne ailleurs.)');
    exitCode = 1;
    return;
  }
  final p = await OutilEditeur.nouvellePaire();
  await f.writeAsString('${p.graine}\n', flush: true);
  stdout.writeln('Nouvelle clé privée : ${f.path}');
  stdout.writeln('Clé publique à mettre dans ReglesLicence.clePublique (lib/core/licence/licence.dart) :');
  stdout.writeln(p.clePublique);
}

// ------------------------------------------------------------------ Clé éditeur

Future<List<int>?> _chargerCle(Directory dossier) async {
  final candidats = {
    File('${dossier.path}${Platform.pathSeparator}${OutilEditeur.fichierCle}').absolute.path,
    File('${Directory.current.path}${Platform.pathSeparator}${OutilEditeur.fichierCle}').absolute.path,
  };
  for (final c in candidats) {
    final f = File(c);
    if (!await f.exists()) continue;
    final graine = OutilEditeur.lireGraine(await f.readAsString());
    if (graine == null) {
      stdout.writeln('Le fichier ${f.path} est abîmé (ce n\'est pas une clé éditeur UsiFlow).');
      return null;
    }
    if (!await OutilEditeur.correspondAuProgramme(graine)) {
      stdout.writeln('ATTENTION : la clé ${f.path} ne correspond PAS à cette version d\'UsiFlow.');
      stdout.writeln('Les licences générées seraient refusées par le programme des clients.');
      return null;
    }
    stdout.writeln('Clé éditeur : ${f.path}  (correspond à UsiFlow)');
    return graine;
  }
  stdout.writeln('Clé éditeur introuvable. Mettez le fichier « ${OutilEditeur.fichierCle} » dans le même dossier que ce programme :');
  stdout.writeln('  ${dossier.path}');
  return null;
}

// ------------------------------------------------------------------ Console

void _titre() {
  stdout.writeln('==========================================================');
  stdout.writeln('  UsiFlow — Générateur de licences (réservé à l\'éditeur)');
  stdout.writeln('  Ne jamais donner ce programme ni la clé à un client.');
  stdout.writeln('==========================================================');
}

/// Dossier de l'exécutable compilé (ou dossier courant avec `dart run`).
Directory _dossierOutil() {
  final exe = File(Platform.resolvedExecutable);
  final nom = exe.uri.pathSegments.last.toLowerCase();
  return nom.startsWith('dart') ? Directory.current : exe.parent;
}

/// Console Windows en UTF-8 (accents, noms en arabe) ; ailleurs déjà UTF-8.
Future<Encoding> _consoleUtf8() async {
  if (!Platform.isWindows) return utf8;
  try {
    await Process.run('chcp', ['65001'], runInShell: true);
    return utf8;
  } on Object {
    return systemEncoding;
  }
}

String _demander(String question, {String? defaut}) {
  stdout.write(defaut == null ? '$question : ' : '$question [$defaut] : ');
  final r = stdin.readLineSync(encoding: _entree);
  if (r == null) throw const _Annule();
  final t = r.trim();
  return t.isEmpty && defaut != null ? defaut : t;
}

String _demanderTexte(String question) {
  while (true) {
    final t = _demander(question);
    if (t.isNotEmpty) return t;
  }
}

String? _demanderCode(String question, {bool facultatif = false}) {
  while (true) {
    final t = _demander(question);
    if (t.isEmpty && facultatif) return null;
    if (OutilEditeur.codeValide(t)) return OutilEditeur.formaterCode(t);
    stdout.writeln('Code invalide : 16 caractères 0-9 et A-F, par ex. 3F2A-91C0-7B44-E0D1.');
  }
}

DateTime _demanderDate(String question, {required DateTime defaut}) {
  while (true) {
    final d = OutilEditeur.lireDate(_demander(question, defaut: _jj(defaut)));
    if (d != null) return d;
    stdout.writeln('Date invalide. Exemple : 31/12/2027');
  }
}

bool _oui(String question) {
  final r = _demander('$question (o/n)', defaut: 'o').toLowerCase();
  return r == 'o' || r == 'oui' || r == 'y' || r == 'yes';
}

void _pause() {
  if (!Platform.isWindows) return;
  stdout.write('Appuyez sur Entrée pour fermer…');
  stdin.readLineSync();
}

Future<bool> _copierPressePapiers(String texte) async {
  if (!Platform.isWindows) return false;
  try {
    final p = await Process.start('clip', const [], runInShell: true);
    p.stdin.write(texte);
    await p.stdin.close();
    return await p.exitCode == 0;
  } on Object {
    return false;
  }
}

DateTime _aujourdhui() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

String _jj(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

class _Annule implements Exception {
  const _Annule();
}
