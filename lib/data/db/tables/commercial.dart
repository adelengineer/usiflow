import 'package:drift/drift.dart';

import 'commun.dart';
import 'production.dart';
import 'reference.dart';

// Tarification, livraison, facturation, paiement, retours client.

/// Calcul de prix : garde la version de méthode et les paramètres utilisés,
/// pour que les anciens prix ne changent jamais quand la méthode change.
class Tarifications extends Table with ColonnesSync {
  @override
  String get tableName => 'tarification';

  TextColumn get pieceId => text().references(Pieces, #id)();
  TextColumn get methodeId => text().nullable().references(MethodesTarification, #id)();
  IntColumn get methodeVersion => integer().nullable()();

  /// Détail du calcul (JSON : temps réel min, taux DA/h, coût matière DA, frais ext DA, marge %).
  TextColumn get detail => text()();

  /// Proposition calculée (DA).
  RealColumn get prixPropose => real().nullable()();

  /// Prix décidé par une personne (DA).
  RealColumn get prixFinal => real()();
  TextColumn get parId => text().references(Utilisateurs, #id)();
  DateTimeColumn get date => dateTime()();
}

@TableIndex(name: 'idx_livraison_client', columns: {#clientId, #date})
class Livraisons extends Table with ColonnesSync {
  @override
  String get tableName => 'livraison';

  /// BL-2026-00045 (jamais provisoire : pas de BL imprimé hors ligne).
  TextColumn get numeroBl => text().unique()();
  TextColumn get clientId => text().references(Clients, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get recuPar => text().nullable()();

  /// `valide` ou `annule` (un BL n'est jamais supprimé).
  TextColumn get statut => text().withDefault(const Constant('valide'))();
  TextColumn get motifAnnulation => text().nullable()();

  /// v14 — R1 : remise sur le BL (DA, HT) et sa raison.
  RealColumn get remise => real().nullable()();
  TextColumn get remiseMotif => text().nullable()();
}

@TableIndex(name: 'idx_livraison_ligne_l', columns: {#livraisonId})
@TableIndex(name: 'idx_livraison_ligne_p', columns: {#pieceId})
class LivraisonLignes extends Table with ColonnesSync {
  @override
  String get tableName => 'livraison_ligne';

  TextColumn get livraisonId => text().references(Livraisons, #id)();
  TextColumn get pieceId => text().references(Pieces, #id)();
  TextColumn get lotId => text().nullable().references(Lots, #id)();
  IntColumn get quantite => integer()();

  /// Prix unitaire appliqué sur ce BL (DA), figé au moment de la livraison.
  RealColumn get prixUnitaire => real().nullable()();
}

/// Facture (optionnelle : l'atelier choisit « BL seul » ou « BL + facture »).
class Factures extends Table with ColonnesSync {
  @override
  String get tableName => 'facture';

  TextColumn get numero => text().unique()();
  TextColumn get clientId => text().references(Clients, #id)();
  TextColumn get livraisonId => text().nullable().references(Livraisons, #id)();
  DateTimeColumn get date => dateTime()();

  /// Montants en DA. La TVA est optionnelle (champs officiels non imposés).
  RealColumn get montantHt => real()();
  RealColumn get tauxTvaPct => real().nullable()();
  RealColumn get montantTtc => real()();
  TextColumn get statut => text().withDefault(const Constant('valide'))();
}

@TableIndex(name: 'idx_paiement_client', columns: {#clientId, #date})
class Paiements extends Table with ColonnesSync {
  @override
  String get tableName => 'paiement';

  TextColumn get clientId => text().references(Clients, #id)();
  TextColumn get livraisonId => text().nullable().references(Livraisons, #id)();
  TextColumn get factureId => text().nullable().references(Factures, #id)();

  /// Montant en DA.
  RealColumn get montant => real()();
  DateTimeColumn get date => dateTime()();

  /// `especes`, `cheque`, `virement` (liste extensible).
  TextColumn get mode => text()();
  TextColumn get note => text().nullable()();
  TextColumn get statut => text().withDefault(const Constant('valide'))();

  /// v14 — Y2 : acompte reçu sur une commande (pas encore de BL).
  TextColumn get commandeId => text().nullable()();

  /// v14 — Y4 : chèque : date d'échéance et état `recu` → `encaisse` ou `rejete`.
  DateTimeColumn get echeance => dateTime().nullable()();
  TextColumn get chequeStatut => text().nullable()();

  /// v14 — Y3 : paiements d'un même encaissement réparti sur plusieurs BL.
  TextColumn get groupeId => text().nullable()();
}

/// Retour client lié au BL d'origine.
class RetoursClient extends Table with ColonnesSync {
  @override
  String get tableName => 'retour_client';

  TextColumn get livraisonId => text().references(Livraisons, #id)();
  TextColumn get pieceId => text().references(Pieces, #id)();
  IntColumn get quantite => integer()();
  TextColumn get motif => text()();

  /// `retouche`, `refabrication`, `avoir`.
  TextColumn get decision => text().nullable()();

  /// v14 — L2 : date du retour et montant de l'avoir (DA) s'il y en a un.
  DateTimeColumn get date => dateTime().nullable()();
  RealColumn get montantAvoir => real().nullable()();
}

/// Devis (v6) : prix proposé à un client AVANT la commande, à partir des temps
/// réels des pièces déjà faites. Numéro DEV-AAAA-NNNNN donné par le Serveur.
@DataClassName('DevisEntete')
@TableIndex(name: 'idx_devis_client', columns: {#clientId, #date})
class DevisEntetes extends Table with ColonnesSync {
  @override
  String get tableName => 'devis';

  /// Null tant que le devis a été fait hors ligne (numéro donné par le Serveur).
  TextColumn get numero => text().nullable().unique()();
  TextColumn get clientId => text().references(Clients, #id)();
  DateTimeColumn get date => dateTime()();
  IntColumn get validiteJours => integer().withDefault(const Constant(30))();

  /// `brouillon`, `envoye`, `accepte`, `refuse`.
  TextColumn get statut => text().withDefault(const Constant('brouillon'))();
  TextColumn get note => text().nullable()();

  /// Commande créée depuis ce devis accepté.
  TextColumn get commandeId => text().nullable().references(Commandes, #id)();

  /// v13 — D1 : version (DEV-…-v2) et devis remplacé ; l'ancien passe en `remplace`.
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get remplaceId => text().nullable()();

  /// v13 — D5 : pourquoi le client a refusé (code de la liste + texte libre).
  TextColumn get motifRefus => text().nullable()();
  TextColumn get motifRefusTexte => text().nullable()();

  /// v13 — D2 : dernière relance du client.
  DateTimeColumn get derniereRelance => dateTime().nullable()();
}

@DataClassName('DevisLigne')
@TableIndex(name: 'idx_devis_ligne', columns: {#devisId, #ordre})
class DevisLignes extends Table with ColonnesSync {
  @override
  String get tableName => 'devis_ligne';

  TextColumn get devisId => text().references(DevisEntetes, #id)();
  IntColumn get ordre => integer()();
  TextColumn get designation => text()();
  TextColumn get reference => text().nullable()();
  IntColumn get quantite => integer()();

  /// Base du calcul (par pièce) : minutes, coût du temps (DA), matière (DA), marge (%).
  RealColumn get minutesParPiece => real().nullable()();
  RealColumn get coutTempsParPiece => real().nullable()();
  RealColumn get matiereParPiece => real().nullable()();
  RealColumn get margePct => real().nullable()();

  /// Prix unitaire HT retenu (DA), modifiable.
  RealColumn get prixUnitaire => real()();
}
