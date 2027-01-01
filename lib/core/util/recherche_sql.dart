import 'package:drift/drift.dart';

import 'texte.dart';

/// Mots d'une recherche (« flasque sonelgaz » : les deux mots, dans n'importe quel champ),
/// sans accents ni majuscules : « ecrou », « écrou » et « Écrou » trouvent la même pièce.
List<String> motsRecherche(String texte) => normaliser(texte).split(RegExp(r'\s+')).where((m) => m.isNotEmpty).toList();

/// Condition SQL « chaque mot de [texte] est dans l'un des [champs] » + ses variables,
/// numérotées à partir de [premiere] (?n). Texte vide : toujours vraie.
({String sql, List<Variable<Object>> variables}) conditionRecherche(String texte, List<String> champs, {required int premiere}) {
  final mots = motsRecherche(texte);
  if (mots.isEmpty) return (sql: '1', variables: const []);
  final tout = champs.map((c) => "IFNULL($c, '')").join(" || ' ' || ");
  return (
    sql: [for (final (i, m) in mots.indexed) "${_sansAccents('lower($tout)', m)} LIKE ?${premiere + i} ESCAPE '\\'"].join(' AND '),
    variables: [for (final m in mots) Variable.withString('%${m.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%')],
  );
}

/// `lower` de SQLite ne connaît que A-Z : « Ø20 » ou « Écrou » n'étaient jamais trouvés.
/// Seules les lettres du [mot] cherché sont remplacées (requête plus légère).
String _sansAccents(String sql, String mot) {
  var s = sql;
  for (final e in lettresAccentuees.entries) {
    if (!mot.contains(e.key)) continue;
    for (final v in {...e.value.split(''), ...e.value.toUpperCase().split('')}) {
      s = "replace($s, '$v', '${e.key}')";
    }
  }
  return s;
}
