/// Forme d'une matière en magasin, avec les cotes qui la définissent (en mm).
enum FormeMatiere {
  /// Ø
  rond(1),

  /// Côté
  carre(1),

  /// Entre plats
  hexagone(1),

  /// Largeur × épaisseur
  plat(2),

  /// Ø extérieur × épaisseur de paroi
  tube(2),

  /// Épaisseur
  tole(1),

  /// Texte libre (cornière, brut de fonderie…)
  autre(0);

  const FormeMatiere(this.nombreCotes);
  final int nombreCotes;
}

/// Dimension d'un article du magasin : la forme, puis ses cotes.
///
/// Gardée en base sous forme de texte (« Ø50 », « Plat 40×10 », « Tube 60×5 ») : les anciens
/// articles et les appareils pas encore mis à jour continuent de la lire.
class DimensionMatiere {
  const DimensionMatiere(this.forme, {this.cotes = const [], this.texte = ''});
  final FormeMatiere forme;
  final List<double> cotes;

  /// Texte libre quand la forme est [FormeMatiere.autre].
  final String texte;

  static const _n = r'(\d+(?:[.,]\d+)?)';
  static const _x = r'\s*[x×*]\s*';
  static final _modeles = <(FormeMatiere, RegExp)>[
    (FormeMatiere.rond, RegExp('^(?:rond(?:e)?|barre)?\\s*[øØ⌀∅]\\s*$_n(?:\\s*mm)?\$', caseSensitive: false)),
    (FormeMatiere.rond, RegExp('^rond\\s+$_n(?:\\s*mm)?\$', caseSensitive: false)),
    (FormeMatiere.tube, RegExp('^tube\\s*[øØ⌀∅]?\\s*$_n$_x$_n(?:\\s*mm)?\$', caseSensitive: false)),
    (FormeMatiere.plat, RegExp('^plat\\s*$_n$_x$_n(?:\\s*mm)?\$', caseSensitive: false)),
    (FormeMatiere.carre, RegExp('^carr[ée]\\s*$_n(?:\\s*mm)?\$', caseSensitive: false)),
    (FormeMatiere.hexagone, RegExp('^(?:hexagone|hexa|hex|6 pans)\\s*$_n(?:\\s*mm)?\$', caseSensitive: false)),
    (FormeMatiere.tole, RegExp('^(?:t[ôo]le|plaque)\\s*(?:[ée]p\\.?|e\\s*=)?\\s*$_n(?:\\s*mm)?\$', caseSensitive: false)),
  ];

  /// Relit un texte déjà enregistré ; ce qui n'est pas reconnu reste du texte libre.
  factory DimensionMatiere.lire(String source) {
    final t = source.trim().replaceAll(RegExp(r'\s+'), ' ');
    for (final (f, r) in _modeles) {
      final m = r.firstMatch(t);
      if (m != null) {
        return DimensionMatiere(f, cotes: [for (var i = 1; i <= m.groupCount; i++) double.parse(m.group(i)!.replaceAll(',', '.'))]);
      }
    }
    return DimensionMatiere(FormeMatiere.autre, texte: t);
  }

  /// Section de la barre à prendre pour un brut de pièce (« Ø45 × 320 » → Ø45,
  /// « Plat 50 × 25 × 300 » → Plat 50×25). null si le brut ne la donne pas sans ambiguïté.
  static DimensionMatiere? duBrut(String? brut) {
    if (brut == null || brut.trim().isEmpty) return null;
    final t = brut.trim().replaceAll(RegExp(r'\s+'), ' ');
    final direct = DimensionMatiere.lire(t);
    var d = direct;
    if (direct.forme == FormeMatiere.autre) {
      // Le dernier nombre est la longueur : on relit sans lui.
      final m = RegExp('^(.*\\d)$_x$_n(?: ?mm)?\$', caseSensitive: false).firstMatch(t);
      if (m == null) return null;
      d = DimensionMatiere.lire(m.group(1)!);
    }
    if (d.forme == FormeMatiere.autre || !d.complete) return null;
    if (d.forme == FormeMatiere.tube && d.cotes[1] * 2 >= d.cotes[0]) return null; // Ø ext. × Ø int. : paroi inconnue
    return d;
  }

  static String cote(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v'.replaceAll('.', ',');

  bool get complete =>
      forme == FormeMatiere.autre ? texte.trim().isNotEmpty : cotes.length == forme.nombreCotes && cotes.every((c) => c > 0 && c.isFinite);

  /// Texte enregistré et affiché.
  String get libelle {
    final c = cotes.map(cote).join('×');
    return switch (forme) {
      FormeMatiere.rond => 'Ø$c',
      FormeMatiere.carre => 'Carré $c',
      FormeMatiere.hexagone => 'Hexagone $c',
      FormeMatiere.plat => 'Plat $c',
      FormeMatiere.tube => 'Tube $c',
      FormeMatiere.tole => 'Tôle ép. $c',
      FormeMatiere.autre => texte.trim(),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is DimensionMatiere && other.forme == forme && other.libelle.toLowerCase() == libelle.toLowerCase();

  @override
  int get hashCode => Object.hash(forme, libelle.toLowerCase());

  /// Par forme, puis du plus petit au plus grand (Ø8, Ø20, Ø100 et non Ø100, Ø20, Ø8).
  int compareTo(DimensionMatiere o) {
    if (forme != o.forme) return forme.index - o.forme.index;
    for (var i = 0; i < cotes.length && i < o.cotes.length; i++) {
      final c = cotes[i].compareTo(o.cotes[i]);
      if (c != 0) return c;
    }
    return texte.toLowerCase().compareTo(o.texte.toLowerCase());
  }
}
