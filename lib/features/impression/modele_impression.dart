import 'dart:convert';
import 'dart:typed_data';

import '../../data/repositories/parametres_repository.dart';

/// Documents imprimés dont la mise en page est réglable (Paramètres → Impression).
enum TypeDocument { facture, bonLivraison, devis, ficheSuiveuse, rapport }

enum PositionLogo { debut, centre, fin }

/// Facteur appliqué à toutes les tailles de texte du document.
enum TaillePolice {
  petite(0.9),
  normale(1.0),
  grande(1.15);

  const TaillePolice(this.facteur);
  final double facteur;
}

/// Langue du document : celle de l'utilisateur qui imprime, ou une langue fixe
/// (ex. factures toujours en français, quelle que soit la langue de l'écran).
enum LangueDocument { utilisateur, fr, ar, en }

enum FormatPapier { a4, a5 }

/// Une colonne du tableau principal : ordre = position dans la liste.
class ColonneModele {
  const ColonneModele(this.id, {this.visible = true, this.libelle});
  final String id;
  final bool visible;

  /// Titre imprimé à la place du titre standard (null ou vide = standard).
  final String? libelle;

  ColonneModele copie({bool? visible, String? libelle, bool effacerLibelle = false}) =>
      ColonneModele(id, visible: visible ?? this.visible, libelle: effacerLibelle ? null : (libelle ?? this.libelle));

  Map<String, Object?> toJson() => {'id': id, 'visible': visible, if (libelle != null && libelle!.trim().isNotEmpty) 'libelle': libelle};

  static ColonneModele fromJson(Map<String, Object?> j) =>
      ColonneModele(j['id']! as String, visible: j['visible'] as bool? ?? true, libelle: j['libelle'] as String?);
}

/// Réglages d'un document. Valeurs par défaut = mise en page d'origine d'UsiFlow.
class ModeleImpression {
  const ModeleImpression({
    required this.type,
    this.couleur = couleurParDefaut,
    this.taille = TaillePolice.normale,
    this.logo = true,
    this.positionLogo = PositionLogo.debut,
    this.hauteurLogo = 48,
    this.titre,
    this.texteEntete,
    this.piedPage,
    this.mentions,
    this.coordonnees = true,
    this.fiscal = true,
    this.rib = true,
    this.montantLettres = true,
    this.signatures = true,
    this.cachet = true,
    this.numeroPage = true,
    this.qr = true,
    this.legendeMotifs = true,
    this.lignesFiche = 6,
    this.format,
    this.margeMm,
    this.langue = LangueDocument.utilisateur,
    this.colonnes = const [],
  });

  /// Bleu nuit UsiFlow.
  static const couleurParDefaut = 0xFF0F2A44;

  /// Couleurs proposées (palette validée) ; toute couleur #RRGGBB est acceptée.
  static const couleursProposees = [
    0xFF0F2A44, 0xFF1F5F8B, 0xFF0F766E, 0xFF15803D, 0xFF854D0E, //
    0xFFC2410C, 0xFFBE185D, 0xFF7E3AF2, 0xFF4338CA, 0xFF334155, 0xFF000000,
  ];

  static const lignesFicheMin = 3;
  static const lignesFicheMax = 14;
  static const margeMinMm = 5.0;
  static const margeMaxMm = 30.0;
  static const hauteurLogoMin = 24.0;
  static const hauteurLogoMax = 96.0;

  final TypeDocument type;
  final int couleur;
  final TaillePolice taille;
  final bool logo;
  final PositionLogo positionLogo;

  /// Hauteur du logo en points PDF (1 pt = 1/72 pouce ≈ 0,353 mm).
  final double hauteurLogo;
  final String? titre;
  final String? texteEntete;
  final String? piedPage;
  final String? mentions;
  final bool coordonnees;
  final bool fiscal;
  final bool rib;
  final bool montantLettres;
  final bool signatures;
  final bool cachet;
  final bool numeroPage;
  final bool qr;
  final bool legendeMotifs;
  final int lignesFiche;

  /// null = format d'origine du document (A5 pour la fiche suiveuse, A4 sinon).
  final FormatPapier? format;

  /// null = marge d'origine du document.
  final double? margeMm;
  final LangueDocument langue;
  final List<ColonneModele> colonnes;

  /// Colonnes du tableau principal, dans l'ordre d'origine.
  static List<String> colonnesDisponibles(TypeDocument t) => switch (t) {
        TypeDocument.facture || TypeDocument.bonLivraison => const ['numero', 'designation', 'quantite', 'prixUnitaire', 'montant'],
        TypeDocument.devis => const ['designation', 'reference', 'quantite', 'prixUnitaire', 'montant'],
        TypeDocument.ficheSuiveuse => const ['date', 'debut', 'fin', 'pause', 'motif', 'quantiteOk', 'signature'],
        TypeDocument.rapport => const [],
      };

  /// Colonnes obligatoires (sans elles le document n'a plus de sens).
  static Set<String> colonnesObligatoires(TypeDocument t) => switch (t) {
        TypeDocument.facture => const {'designation', 'quantite', 'montant'},
        TypeDocument.bonLivraison || TypeDocument.devis => const {'designation', 'quantite'},
        _ => const {},
      };

  FormatPapier get formatEffectif => format ?? (type == TypeDocument.ficheSuiveuse ? FormatPapier.a5 : FormatPapier.a4);

  double get margeEffectiveMm => margeMm ?? switch (type) { TypeDocument.ficheSuiveuse => 7.8, TypeDocument.rapport => 9.9, _ => 11.3 };

  /// Colonnes dans l'ordre choisi, complétées par celles ajoutées depuis (nouvelle version).
  List<ColonneModele> get colonnesCompletes {
    final dispo = colonnesDisponibles(type);
    final r = [for (final c in colonnes) if (dispo.contains(c.id)) c];
    for (final id in dispo) {
      if (!r.any((c) => c.id == id)) r.add(ColonneModele(id));
    }
    final obligatoires = colonnesObligatoires(type);
    return [for (final c in r) obligatoires.contains(c.id) && !c.visible ? c.copie(visible: true) : c];
  }

  /// Colonnes imprimées (visibles), dans l'ordre choisi.
  List<ColonneModele> get colonnesVisibles => [for (final c in colonnesCompletes) if (c.visible) c];

  static ModeleImpression parDefaut(TypeDocument t) => ModeleImpression(type: t);

  ModeleImpression copie({
    int? couleur,
    TaillePolice? taille,
    bool? logo,
    PositionLogo? positionLogo,
    double? hauteurLogo,
    String? titre,
    String? texteEntete,
    String? piedPage,
    String? mentions,
    bool? coordonnees,
    bool? fiscal,
    bool? rib,
    bool? montantLettres,
    bool? signatures,
    bool? cachet,
    bool? numeroPage,
    bool? qr,
    bool? legendeMotifs,
    int? lignesFiche,
    FormatPapier? format,
    double? margeMm,
    LangueDocument? langue,
    List<ColonneModele>? colonnes,
  }) =>
      ModeleImpression(
        type: type,
        couleur: couleur ?? this.couleur,
        taille: taille ?? this.taille,
        logo: logo ?? this.logo,
        positionLogo: positionLogo ?? this.positionLogo,
        hauteurLogo: hauteurLogo ?? this.hauteurLogo,
        titre: titre ?? this.titre,
        texteEntete: texteEntete ?? this.texteEntete,
        piedPage: piedPage ?? this.piedPage,
        mentions: mentions ?? this.mentions,
        coordonnees: coordonnees ?? this.coordonnees,
        fiscal: fiscal ?? this.fiscal,
        rib: rib ?? this.rib,
        montantLettres: montantLettres ?? this.montantLettres,
        signatures: signatures ?? this.signatures,
        cachet: cachet ?? this.cachet,
        numeroPage: numeroPage ?? this.numeroPage,
        qr: qr ?? this.qr,
        legendeMotifs: legendeMotifs ?? this.legendeMotifs,
        lignesFiche: lignesFiche ?? this.lignesFiche,
        format: format ?? this.format,
        margeMm: margeMm ?? this.margeMm,
        langue: langue ?? this.langue,
        colonnes: colonnes ?? this.colonnes,
      );

  static String? _texte(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

  /// Texte réglé, ou null s'il est vide.
  String? get titreEffectif => _texte(titre);
  String? get enteteEffectif => _texte(texteEntete);
  String? get piedEffectif => _texte(piedPage);
  String? get mentionsEffectives => _texte(mentions);

  Map<String, Object?> toJson() => {
        'couleur': couleur,
        'taille': taille.name,
        'logo': logo,
        'positionLogo': positionLogo.name,
        'hauteurLogo': hauteurLogo,
        if (_texte(titre) != null) 'titre': titre!.trim(),
        if (_texte(texteEntete) != null) 'texteEntete': texteEntete!.trim(),
        if (_texte(piedPage) != null) 'piedPage': piedPage!.trim(),
        if (_texte(mentions) != null) 'mentions': mentions!.trim(),
        'coordonnees': coordonnees,
        'fiscal': fiscal,
        'rib': rib,
        'montantLettres': montantLettres,
        'signatures': signatures,
        'cachet': cachet,
        'numeroPage': numeroPage,
        'qr': qr,
        'legendeMotifs': legendeMotifs,
        'lignesFiche': lignesFiche,
        if (format != null) 'format': format!.name,
        if (margeMm != null) 'margeMm': margeMm,
        'langue': langue.name,
        'colonnes': [for (final c in colonnes) c.toJson()],
      };

  static T _enum<T extends Enum>(List<T> valeurs, Object? nom, T defaut) {
    for (final v in valeurs) {
      if (v.name == nom) return v;
    }
    return defaut;
  }

  /// Lecture tolérante : une valeur illisible reprend sa valeur par défaut.
  static ModeleImpression fromJson(TypeDocument type, Map<String, Object?> j) {
    final d = parDefaut(type);
    bool b(String k, bool def) => j[k] is bool ? j[k]! as bool : def;
    double? n(String k) => j[k] is num ? (j[k]! as num).toDouble() : null;
    return ModeleImpression(
      type: type,
      couleur: j['couleur'] is int ? j['couleur']! as int : d.couleur,
      taille: _enum(TaillePolice.values, j['taille'], d.taille),
      logo: b('logo', d.logo),
      positionLogo: _enum(PositionLogo.values, j['positionLogo'], d.positionLogo),
      hauteurLogo: (n('hauteurLogo') ?? d.hauteurLogo).clamp(hauteurLogoMin, hauteurLogoMax),
      titre: j['titre'] as String?,
      texteEntete: j['texteEntete'] as String?,
      piedPage: j['piedPage'] as String?,
      mentions: j['mentions'] as String?,
      coordonnees: b('coordonnees', d.coordonnees),
      fiscal: b('fiscal', d.fiscal),
      rib: b('rib', d.rib),
      montantLettres: b('montantLettres', d.montantLettres),
      signatures: b('signatures', d.signatures),
      cachet: b('cachet', d.cachet),
      numeroPage: b('numeroPage', d.numeroPage),
      qr: b('qr', d.qr),
      legendeMotifs: b('legendeMotifs', d.legendeMotifs),
      lignesFiche: (j['lignesFiche'] is int ? j['lignesFiche']! as int : d.lignesFiche).clamp(lignesFicheMin, lignesFicheMax),
      format: j['format'] == null ? null : _enum(FormatPapier.values, j['format'], FormatPapier.a4),
      margeMm: n('margeMm')?.clamp(margeMinMm, margeMaxMm),
      langue: _enum(LangueDocument.values, j['langue'], d.langue),
      colonnes: [
        if (j['colonnes'] is List)
          for (final c in j['colonnes']! as List)
            if (c is Map && c['id'] is String) ColonneModele.fromJson(c.cast<String, Object?>()),
      ],
    );
  }
}

/// Réglages d'impression de l'atelier : un modèle par document + logo et cachet communs.
/// Enregistrés dans `parametre` (synchronisés : tous les PC impriment pareil).
class ReglagesImpression {
  const ReglagesImpression({this.modeles = const {}, this.logo, this.cachet});
  final Map<TypeDocument, ModeleImpression> modeles;

  /// Image PNG/JPEG du logo, ou null.
  final Uint8List? logo;

  /// Image PNG/JPEG du cachet / signature scannée, ou null.
  final Uint8List? cachet;

  ModeleImpression modele(TypeDocument t) => modeles[t] ?? ModeleImpression.parDefaut(t);

  static const parDefaut = ReglagesImpression();
}

/// Lecture / écriture des réglages d'impression.
class ModelesImpressionRepository {
  ModelesImpressionRepository(this.parametres);
  final ParametresRepository parametres;

  static String cle(TypeDocument t) => 'modele_impression_${t.name}';
  static const cleLogo = 'impression_logo';
  static const cleCachet = 'impression_cachet';

  /// Taille maximale d'une image (logo, cachet) : 400 Ko, pour garder la synchronisation légère.
  static const tailleMaxImage = 400 * 1024;

  /// Ancien réglage « Mentions » de la facture (v0.3.18), repris tant que le modèle n'en a pas.
  static const cleMentionsFactureAncienne = 'facture_mentions';

  Future<ModeleImpression> lire(TypeDocument t) async {
    final v = await parametres.lire<Object>(cle(t));
    var m = ModeleImpression.parDefaut(t);
    if (v is String) {
      try {
        final j = jsonDecode(v);
        if (j is Map) m = ModeleImpression.fromJson(t, j.cast<String, Object?>());
      } on FormatException {
        // Réglage illisible : modèle d'origine.
      }
    }
    if (t == TypeDocument.facture && m.mentionsEffectives == null) {
      final ancien = await parametres.lire<Object>(cleMentionsFactureAncienne);
      if (ancien is String && ancien.trim().isNotEmpty) m = m.copie(mentions: ancien);
    }
    return m;
  }

  Future<void> ecrire(ModeleImpression m, {String? appareilId}) =>
      parametres.ecrire(cle(m.type), jsonEncode(m.toJson()), appareilId: appareilId);

  /// Retour à la mise en page d'origine pour ce document.
  Future<void> reinitialiser(TypeDocument t, {String? appareilId}) async {
    await parametres.ecrire(cle(t), jsonEncode(ModeleImpression.parDefaut(t).toJson()), appareilId: appareilId);
    if (t == TypeDocument.facture) await parametres.ecrire(cleMentionsFactureAncienne, '', appareilId: appareilId);
  }

  Future<Uint8List?> image(String cle) async {
    final v = await parametres.lire<Object>(cle);
    if (v is! String || v.isEmpty) return null;
    try {
      return base64Decode(v);
    } on FormatException {
      return null;
    }
  }

  /// Enregistre une image (null = retirer). Refuse au-delà de [tailleMaxImage].
  Future<void> ecrireImage(String cle, Uint8List? octets, {String? appareilId}) async {
    if (octets != null && octets.length > tailleMaxImage) throw ArgumentError.value(octets.length, 'octets', 'image trop lourde');
    await parametres.ecrire(cle, octets == null ? '' : base64Encode(octets), appareilId: appareilId);
  }

  Future<ReglagesImpression> charger() async => ReglagesImpression(
        modeles: {for (final t in TypeDocument.values) t: await lire(t)},
        logo: await image(cleLogo),
        cachet: await image(cleCachet),
      );
}
