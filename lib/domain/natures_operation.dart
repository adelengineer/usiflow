/// Types d'opération d'une gamme (§ « programme général ») : l'usinage, mais aussi
/// traitement thermique, traitement de surface (zingage, chromage, anodisation…),
/// rectification, soudure, peinture… Chaque type est fait DANS l'atelier (sur un
/// poste / une machine, comme l'usinage) ou CHEZ un sous-traitant (envoi + réception).
///
/// Paramètre `natures_operation` (JSON) : la liste de l'atelier. Les types de base ont
/// un code fixe (libellé traduit) ; l'atelier peut changer leur réglage « dehors par
/// défaut » et ajouter ses propres types (libellé libre).
class NatureOperation {
  const NatureOperation({required this.code, this.libelle, this.externe = false, this.fournisseur, this.actif = true});

  final String code;

  /// Libellé saisi (types ajoutés par l'atelier) ; null = libellé traduit du type de base.
  final String? libelle;

  /// Faite dehors par défaut (modifiable opération par opération).
  final bool externe;

  /// Sous-traitant habituel (proposé).
  final String? fournisseur;
  final bool actif;

  bool get deBase => NaturesOperation.codesDeBase.contains(code);

  NatureOperation copie({String? libelle, bool? externe, String? fournisseur, bool effacerFournisseur = false, bool? actif}) =>
      NatureOperation(
        code: code,
        libelle: libelle ?? this.libelle,
        externe: externe ?? this.externe,
        fournisseur: effacerFournisseur ? null : (fournisseur ?? this.fournisseur),
        actif: actif ?? this.actif,
      );

  Map<String, Object?> toJson() => {
        'code': code,
        if (libelle != null) 'libelle': libelle,
        'externe': externe,
        if (fournisseur != null) 'fournisseur': fournisseur,
        'actif': actif,
      };

  static NatureOperation? depuisJson(Object? j) {
    if (j is! Map || j['code'] is! String) return null;
    return NatureOperation(
      code: j['code'] as String,
      libelle: j['libelle'] as String?,
      externe: j['externe'] == true,
      fournisseur: j['fournisseur'] as String?,
      actif: j['actif'] != false,
    );
  }
}

abstract final class NaturesOperation {
  static const cle = 'natures_operation';
  static const usinage = 'usinage';

  /// Types de base, dans l'ordre d'affichage, avec leur réglage par défaut.
  static const deBase = [
    NatureOperation(code: usinage),
    NatureOperation(code: 'traitement_thermique', externe: true),
    NatureOperation(code: 'traitement_surface', externe: true),
    NatureOperation(code: 'rectification'),
    NatureOperation(code: 'soudure'),
    NatureOperation(code: 'peinture', externe: true),
    NatureOperation(code: 'montage'),
    NatureOperation(code: 'autre'),
  ];
  static final codesDeBase = {for (final n in deBase) n.code};

  /// Liste de l'atelier : types de base (avec ses réglages) puis ses propres types.
  static List<NatureOperation> depuisJson(Object? j) {
    final lues = j is List ? j.map(NatureOperation.depuisJson).whereType<NatureOperation>() : const <NatureOperation>[];
    final enregistres = <String, NatureOperation>{for (final n in lues) n.code: n};
    return [
      for (final b in deBase) enregistres[b.code] ?? b,
      for (final n in enregistres.values)
        if (!codesDeBase.contains(n.code)) n,
    ];
  }

  static List<Map<String, Object?>> versJson(List<NatureOperation> l) => [for (final n in l) n.toJson()];

  /// Code d'un nouveau type à partir de son libellé (unique dans [existants]).
  static String nouveauCode(String libelle, Iterable<String> existants) {
    final base = libelle
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[àâä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[îï]'), 'i')
        .replaceAll(RegExp(r'[ôö]'), 'o')
        .replaceAll(RegExp(r'[ùûü]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final racine = 'x_${base.isEmpty ? 'type' : base}';
    var code = racine;
    var i = 2;
    while (existants.contains(code)) {
      code = '${racine}_${i++}';
    }
    return code;
  }
}
