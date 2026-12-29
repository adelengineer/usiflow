import 'package:drift/drift.dart';

/// Mots d'une recherche (« flasque sonelgaz » : les deux mots, dans n'importe quel champ).
List<String> motsRecherche(String texte) => texte.trim().toLowerCase().split(RegExp(r'\s+')).where((m) => m.isNotEmpty).toList();

/// Condition SQL « chaque mot de [texte] est dans l'un des [champs] » + ses variables,
/// numérotées à partir de [premiere] (?n). Texte vide : toujours vraie.
({String sql, List<Variable<Object>> variables}) conditionRecherche(String texte, List<String> champs, {required int premiere}) {
  final mots = motsRecherche(texte);
  if (mots.isEmpty) return (sql: '1', variables: const []);
  final tout = champs.map((c) => "IFNULL($c, '')").join(" || ' ' || ");
  return (
    sql: [for (var i = 0; i < mots.length; i++) "lower($tout) LIKE ?${premiere + i} ESCAPE '\\'"].join(' AND '),
    variables: [for (final m in mots) Variable.withString('%${m.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%')],
  );
}
