import 'dart:convert';

import 'etapes.dart';
import 'permissions.dart';

/// Ce qu'une personne peut faire d'un écran : rien, regarder, ou agir.
enum Niveau {
  cache,
  voir,
  modifier;

  static Niveau? depuisCode(Object? c) {
    for (final n in values) {
      if (n.name == c) return n;
    }
    return null;
  }
}

/// Écrans du bureau sur téléphone : presque tout le PC (demande d'Adel, 01/01/2027).
/// Les prix ne sont montrés que sur les écrans [avecPrix], fermés pour tout le monde tant que
/// le responsable ne les ouvre pas à une personne.
enum EcranTelephone {
  suivi,
  affectation,
  commandes,
  clients,
  preparation,
  achats,
  stock,
  sousTraitance,
  controle,
  livraison,
  tarification,
  paiement,
  devis,
  journee,
  archive,
  utilisateurs;

  static EcranTelephone? depuisCode(Object? c) {
    for (final e in values) {
      if (e.name == c) return e;
    }
    return null;
  }

  /// Un écran qui ne sert qu'à regarder.
  bool get lectureSeule => this == suivi || this == journee || this == archive;

  /// Montre des prix : jamais ouvert d'office, même au responsable.
  bool get avecPrix => this == tarification || this == paiement || this == devis;

  /// Régler les accès des autres : le responsable seulement, rien ne peut l'ouvrir à un autre.
  bool get responsableSeul => this == utilisateurs;
}

/// Réglages d'une PERSONNE, en plus de ses rôles (remarque d'Adel : personne n'a d'office tout
/// ce que son rôle permet). Vide = ce que donnent les rôles sur PC, et son propre travail sur téléphone.
class AccesPersonne {
  const AccesPersonne({this.pc = const {}, this.droits = const {}, this.telephone = const {}});
  static const vide = AccesPersonne();

  /// Étape → niveau sur PC (absente : comme le rôle).
  final Map<EtapeCode, Niveau> pc;

  /// Droit général donné ou retiré (absent : comme le rôle).
  final Map<Droit, bool> droits;

  /// Écran → niveau sur téléphone (absent : [parDefaut]).
  final Map<EcranTelephone, Niveau> telephone;

  bool get estVide => pc.isEmpty && droits.isEmpty && telephone.isEmpty;

  /// Droits réels sur PC. Le responsable (tous les droits) n'est jamais réduit : l'atelier
  /// ne peut pas se retrouver sans personne pour régler les comptes.
  Permissions appliquer(Permissions role) {
    if (role.estAdmin) return role;
    final voir = {...role.etapesVisibles}, modifier = {...role.etapesConfirmables}, d = {...role.droits};
    for (final MapEntry(key: e, value: n) in pc.entries) {
      n == Niveau.cache ? voir.remove(e) : voir.add(e);
      n == Niveau.modifier ? modifier.add(e) : modifier.remove(e);
    }
    for (final MapEntry(key: x, value: oui) in droits.entries) {
      if (x == Droit.admin) continue; // le rôle Responsable seulement
      oui ? d.add(x) : d.remove(x);
    }
    return Permissions(etapesVisibles: voir, etapesConfirmables: modifier, droits: d);
  }

  Niveau niveauTelephone(EcranTelephone e, Permissions role) =>
      e.responsableSeul && !role.estAdmin ? Niveau.cache : telephone[e] ?? parDefaut(e, role);

  Map<EcranTelephone, Niveau> ecransTelephone(Permissions role) => {
    for (final e in EcranTelephone.values)
      if (niveauTelephone(e, role) != Niveau.cache) e: niveauTelephone(e, role),
  };

  /// Départ : faire tout son propre travail depuis le téléphone (demande d'Adel, 01/01/2027) ;
  /// les écrans des autres restent cachés. Le responsable réduit ou ouvre par personne.
  static Niveau parDefaut(EcranTelephone e, Permissions role) {
    final sien = switch (e) {
      EcranTelephone.suivi ||
      EcranTelephone.affectation ||
      EcranTelephone.sousTraitance ||
      EcranTelephone.journee => role.a(Droit.affecter),
      EcranTelephone.commandes || EcranTelephone.clients => role.confirme(EtapeCode.commande),
      EcranTelephone.preparation => role.confirme(EtapeCode.ingenieur),
      EcranTelephone.achats || EcranTelephone.stock => role.confirme(EtapeCode.achats),
      EcranTelephone.controle => role.confirme(EtapeCode.controle),
      EcranTelephone.livraison => role.confirme(EtapeCode.livraison),
      EcranTelephone.archive => role.voit(EtapeCode.archive),
      EcranTelephone.tarification || EcranTelephone.paiement || EcranTelephone.devis => false,
      EcranTelephone.utilisateurs => role.estAdmin,
    };
    if (!sien) return Niveau.cache;
    return e.lectureSeule ? Niveau.voir : Niveau.modifier;
  }

  String? toJson() => estVide
      ? null
      : jsonEncode({
          if (pc.isNotEmpty) 'pc': {for (final e in pc.entries) e.key.name: e.value.name},
          if (droits.isNotEmpty) 'droits': {for (final e in droits.entries) e.key.name: e.value},
          if (telephone.isNotEmpty) 'telephone': {for (final e in telephone.entries) e.key.name: e.value.name},
        });

  /// Lecture tolérante : un code inconnu (version plus récente) est ignoré.
  factory AccesPersonne.fromJson(String? json) {
    if (json == null || json.isEmpty) return vide;
    final Object? m;
    try {
      m = jsonDecode(json);
    } on FormatException {
      return vide;
    }
    if (m is! Map) return vide;
    final source = m;
    Map<Object?, Object?> partie(String k) => source[k] is Map ? source[k]! as Map : const {};
    return AccesPersonne(
      pc: {
        for (final e in partie('pc').entries)
          if ((EtapeCode.depuisCode('${e.key}'), Niveau.depuisCode(e.value)) case (final EtapeCode c, final Niveau n)) c: n,
      },
      droits: {
        for (final e in partie('droits').entries)
          if ((Droit.depuisCode('${e.key}'), e.value) case (final Droit d, final bool b)) d: b,
      },
      telephone: {
        for (final e in partie('telephone').entries)
          if ((EcranTelephone.depuisCode(e.key), Niveau.depuisCode(e.value)) case (final EcranTelephone c, final Niveau n)) c: n,
      },
    );
  }
}
