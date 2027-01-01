import 'dart:convert';

import 'etapes.dart';

/// Droits globaux d'un rôle (cases à cocher dans Paramètres → Rôles).
enum Droit {
  /// Responsable : tous les droits, y compris ceux ajoutés plus tard.
  admin,

  /// Voir les prix, taux horaires et montants.
  voirPrix,

  /// Voir le nom des sociétés clientes (un ouvrier ne les voit pas par défaut, § 7).
  voirClients,

  /// Affecter les pièces aux machines/ouvriers, traiter les rejets.
  affecter,

  /// Faire un Retour arrière sur une étape (§ 3).
  retourArriere,

  /// Accéder à Paramètres (utilisateurs, rôles, machines, listes…).
  parametres,

  /// v14 — L3 : faire un BL pour des pièces qui n'ont pas encore de prix (prix fixé plus tard).
  livrerSansPrix;

  static Droit? depuisCode(String code) {
    for (final d in values) {
      if (d.name == code) return d;
    }
    return null;
  }
}

/// Permissions d'un rôle : étapes visibles, étapes confirmables, droits globaux.
///
/// Stockées en JSON dans `role.permissions` pour rester extensibles sans
/// migration de schéma.
class Permissions {
  const Permissions({this.etapesVisibles = const {}, this.etapesConfirmables = const {}, this.droits = const {}});

  final Set<EtapeCode> etapesVisibles;
  final Set<EtapeCode> etapesConfirmables;
  final Set<Droit> droits;

  static const vide = Permissions();

  /// Tous les droits (rôle Responsable).
  static final tout = Permissions(
    etapesVisibles: EtapeCode.values.toSet(),
    etapesConfirmables: EtapeCode.values.toSet(),
    droits: Droit.values.toSet(),
  );

  bool get estAdmin => droits.contains(Droit.admin);

  bool a(Droit d) => estAdmin || droits.contains(d);
  bool voit(EtapeCode e) => estAdmin || etapesVisibles.contains(e) || etapesConfirmables.contains(e);
  bool confirme(EtapeCode e) => estAdmin || etapesConfirmables.contains(e);

  /// « Retour arrière » : avec ce droit, et seulement depuis ses propres étapes (celles qu'on
  /// confirme ; Fabrication pour qui affecte), pas depuis toutes celles qu'on voit.
  bool peutReculer(EtapeCode e) => a(Droit.retourArriere) && (confirme(e) || (e == EtapeCode.fabrication && a(Droit.affecter)));

  /// Union des permissions de plusieurs rôles (un utilisateur peut en cumuler).
  Permissions union(Permissions o) => Permissions(
    etapesVisibles: {...etapesVisibles, ...o.etapesVisibles},
    etapesConfirmables: {...etapesConfirmables, ...o.etapesConfirmables},
    droits: {...droits, ...o.droits},
  );

  static Permissions unionDe(Iterable<Permissions> ps) => ps.fold(vide, (a, b) => a.union(b));

  Permissions copyWith({Set<EtapeCode>? etapesVisibles, Set<EtapeCode>? etapesConfirmables, Set<Droit>? droits}) => Permissions(
    etapesVisibles: etapesVisibles ?? this.etapesVisibles,
    etapesConfirmables: etapesConfirmables ?? this.etapesConfirmables,
    droits: droits ?? this.droits,
  );

  String toJson() => jsonEncode({
    'voir': etapesVisibles.map((e) => e.name).toList()..sort(),
    'confirmer': etapesConfirmables.map((e) => e.name).toList()..sort(),
    'droits': droits.map((d) => d.name).toList()..sort(),
  });

  /// Lecture tolérante : un code inconnu (version plus récente) est ignoré.
  factory Permissions.fromJson(String? source) {
    if (source == null || source.isEmpty) return vide;
    final m = jsonDecode(source) as Map<String, dynamic>;
    Set<EtapeCode> etapes(String k) =>
        ((m[k] as List?) ?? const []).map((c) => EtapeCode.depuisCode(c as String)).whereType<EtapeCode>().toSet();
    return Permissions(
      etapesVisibles: etapes('voir'),
      etapesConfirmables: etapes('confirmer'),
      droits: ((m['droits'] as List?) ?? const []).map((c) => Droit.depuisCode(c as String)).whereType<Droit>().toSet(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Permissions &&
      _setEq(etapesVisibles, other.etapesVisibles) &&
      _setEq(etapesConfirmables, other.etapesConfirmables) &&
      _setEq(droits, other.droits);

  @override
  int get hashCode =>
      Object.hash(Object.hashAllUnordered(etapesVisibles), Object.hashAllUnordered(etapesConfirmables), Object.hashAllUnordered(droits));

  static bool _setEq<T>(Set<T> a, Set<T> b) => a.length == b.length && a.containsAll(b);
}

/// Les 7 rôles de base (§ 2). Ce sont des MODÈLES : l'atelier peut les
/// renommer, modifier leurs droits ou créer d'autres rôles à nom libre.
enum ModeleRole {
  responsable,
  ingenieur,
  achats,
  ouvrier,
  controle,
  facturation,
  livraison;

  Permissions get permissionsParDefaut => switch (this) {
    responsable => Permissions.tout,
    ingenieur => const Permissions(
      etapesVisibles: {EtapeCode.commande, EtapeCode.ingenieur, EtapeCode.achats, EtapeCode.fabrication},
      etapesConfirmables: {EtapeCode.ingenieur},
      droits: {Droit.voirClients, Droit.retourArriere},
    ),
    achats => const Permissions(
      etapesVisibles: {EtapeCode.achats},
      etapesConfirmables: {EtapeCode.achats},
      droits: {Droit.voirPrix, Droit.retourArriere},
    ),
    ouvrier => const Permissions(etapesVisibles: {EtapeCode.fabrication}, etapesConfirmables: {EtapeCode.fabrication}),
    controle => const Permissions(
      etapesVisibles: {EtapeCode.fabrication, EtapeCode.controle},
      etapesConfirmables: {EtapeCode.controle},
      droits: {Droit.retourArriere},
    ),
    facturation => const Permissions(
      etapesVisibles: {EtapeCode.controle, EtapeCode.tarification, EtapeCode.livraison, EtapeCode.paiement, EtapeCode.archive},
      etapesConfirmables: {EtapeCode.tarification, EtapeCode.paiement},
      droits: {Droit.voirPrix, Droit.voirClients, Droit.retourArriere},
    ),
    livraison => const Permissions(
      etapesVisibles: {EtapeCode.tarification, EtapeCode.livraison, EtapeCode.archive},
      etapesConfirmables: {EtapeCode.livraison},
      droits: {Droit.voirClients, Droit.retourArriere},
    ),
  };

  static ModeleRole? depuisCode(String? code) {
    if (code == null) return null;
    for (final m in values) {
      if (m.name == code) return m;
    }
    return null;
  }
}
