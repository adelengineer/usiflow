import 'dart:convert';
import 'dart:io';

/// Retire d'un texte technique ce qui peut identifier un client ou une personne, ou servir de
/// clé : valeurs envoyées à SQLite, chemins de fichiers (l'export Excel a un dossier par
/// société), emails, téléphones, jetons, clés de licence.
String masquer(String texte) {
  // SQLite : « …, parameters: SARL Atlas, 0550… » — tout ce qui suit est de la donnée.
  final p = texte.indexOf(RegExp(r'\bparameters\s*:', caseSensitive: false));
  var t = p < 0 ? texte : '${texte.substring(0, p)}parameters: <masqué>';
  // Valeurs écrites en dur dans la requête.
  final c = t.indexOf('Causing statement');
  if (c >= 0) t = t.substring(0, c) + t.substring(c).replaceAll(RegExp(r"'(?:[^']|'')*'"), "'…'");
  return t
      // Chemin entre apostrophes : jusqu'à la DERNIÈRE de la ligne (un nom peut en contenir une).
      .replaceAll(RegExp(r"""(['"])(?:[A-Za-z]:[\\/]|\\\\|/).*\1"""), "'<chemin>'")
      .replaceAll(RegExp(r'(?<![A-Za-z])[A-Za-z]:\\[^\r\n]*'), '<chemin>')
      .replaceAll(RegExp(r'\\\\[^\s\\][^\r\n]*'), '<chemin>')
      .replaceAll(RegExp(r'(?:file://)?(?<![\w:/.])/(?:home|root|data|storage|sdcard|mnt|media|tmp|var|Users)/[^\r\n]*'), '<chemin>')
      .replaceAll(RegExp(r'[\w.+-]+@[\w-]+(?:\.[\w-]+)+'), '<email>')
      .replaceAll(RegExp(r'(?<![\w.:-])(?:\+|00)?\d(?:[ .]?\d){8,13}(?![\w.:-])'), '<numéro>')
      // Jetons d'appairage, clés de licence, empreintes (mais pas les noms de classes).
      .replaceAll(RegExp(r'(?<![\w/+=.-])(?=[\w/+=.-]*\d)[A-Za-z0-9_/+=.-]{32,}'), '<clé>');
}

/// Une erreur notée sur l'appareil.
class ErreurNotee {
  const ErreurNotee({required this.date, required this.source, required this.erreur, this.pile = const [], this.fois = 1});
  final DateTime date;

  /// Où : `ecran`, `application`, `synchro`, `serveur`, `sauvegarde`, `sante`…
  final String source;
  final String erreur;
  final List<String> pile;

  /// Nombre de fois depuis le démarrage, au moment où la ligne est écrite.
  final int fois;

  Map<String, Object?> toJson() => {'t': date.toUtc().toIso8601String(), 's': source, 'e': erreur, 'p': pile, 'n': fois};

  static ErreurNotee? depuisLigne(String ligne) {
    try {
      final j = jsonDecode(ligne) as Map<String, dynamic>;
      return ErreurNotee(
        date: DateTime.parse(j['t'] as String),
        source: j['s'] as String,
        erreur: j['e'] as String,
        pile: [for (final x in j['p'] as List) '$x'],
        fois: j['n'] as int? ?? 1,
      );
    } on Object {
      return null; // Ligne coupée (coupure de courant pendant l'écriture).
    }
  }
}

/// Journal local des erreurs techniques, joint au rapport d'erreur. Il reste sur l'appareil :
/// rien n'est envoyé sans une action de l'utilisateur. Déjà masqué ([masquer]) à l'écriture.
class JournalErreurs {
  File? _fichier;
  final _memoire = <ErreurNotee>[];
  final _compte = <String, int>{};

  static const nomFichier = 'erreurs.log';

  /// Au-delà, le fichier devient `erreurs.log.1` (l'ancien `.1` est remplacé).
  static const tailleMax = 512 * 1024;
  static const _memoireMax = 50;

  void ouvrir(Directory donnees) {
    _fichier = File('${donnees.path}${Platform.pathSeparator}$nomFichier');
    // Erreurs d'avant l'ouverture : écrites maintenant.
    final attente = [..._memoire];
    _memoire.clear();
    attente.forEach(_ecrire);
  }

  /// Ne lève jamais : noter une erreur ne doit pas en créer une autre.
  void noter(String source, Object erreur, [StackTrace? pile]) {
    try {
      // FormatException recopie le texte fautif sur les lignes suivantes.
      final brut = erreur is FormatException ? 'FormatException: ${erreur.message}' : '${erreur.runtimeType} — $erreur';
      var texte = masquer(brut).split('\n').take(4).join('\n');
      if (texte.length > 700) texte = '${texte.substring(0, 700)}…';
      final lignes = [
        for (final x in (pile?.toString() ?? '').split('\n'))
          if (x.trim().isNotEmpty) masquer(x.trim()),
      ];
      final cle = '$source|$texte|${lignes.firstOrNull}';
      if (_compte.length > 500) _compte.clear();
      final n = _compte[cle] = (_compte[cle] ?? 0) + 1;
      // Une erreur en boucle ne remplit pas le journal : 1re, 10e, 100e fois…
      if (!RegExp(r'^10*$').hasMatch('$n')) return;
      _ecrire(ErreurNotee(date: DateTime.now(), source: source, erreur: texte, pile: lignes.take(12).toList(), fois: n));
    } on Object {
      // Volontairement vide.
    }
  }

  void _ecrire(ErreurNotee e) {
    final f = _fichier;
    if (f != null) {
      try {
        if (f.existsSync() && f.lengthSync() > tailleMax) f.renameSync('${f.path}.1');
        f.writeAsStringSync('${jsonEncode(e.toJson())}\n', mode: FileMode.append, flush: true);
        return;
      } on FileSystemException {
        // Disque plein ou fichier verrouillé : gardée en mémoire jusqu'à la fermeture.
      }
    }
    _memoire.add(e);
    if (_memoire.length > _memoireMax) _memoire.removeAt(0);
  }

  /// Les [max] dernières erreurs, la plus récente d'abord.
  List<ErreurNotee> dernieres({int max = 100}) {
    final toutes = [..._memoire];
    final f = _fichier;
    if (f != null) {
      for (final x in [File('${f.path}.1'), f]) {
        try {
          if (!x.existsSync()) continue;
          final lignes = const LineSplitter().convert(utf8.decode(x.readAsBytesSync(), allowMalformed: true));
          toutes.addAll(lignes.map(ErreurNotee.depuisLigne).nonNulls);
        } on FileSystemException {
          // Illisible : le rapport part avec le reste.
        }
      }
    }
    toutes.sort((a, b) => b.date.compareTo(a.date));
    return toutes.take(max).toList();
  }
}

/// Journal de cet appareil (ouvert par `main()` ; en mémoire seulement dans les tests).
final journalErreurs = JournalErreurs();
