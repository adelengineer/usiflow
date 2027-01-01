import 'package:drift/drift.dart';

import 'commun.dart';

// Tables de référence : tout ce que l'atelier paramètre (§ 4 Paramétrage).

/// Rôle (modèle de base ou personnalisé à nom libre).
@TableIndex(name: 'idx_role_rev', columns: {#rev})
class Roles extends Table with ColonnesSync {
  @override
  String get tableName => 'role';

  /// Nom libre ; null = nom traduit du modèle (ex. « Responsable » / « المسؤول »).
  TextColumn get nom => text().nullable()();

  /// Code du modèle de base (`ModeleRole`), null pour un rôle personnalisé.
  TextColumn get modele => text().nullable()();

  /// Permissions en JSON (voir `Permissions.toJson`).
  TextColumn get permissions => text().withDefault(const Constant('{}'))();

  /// Rôle système (Responsable) : ses droits ne peuvent pas être réduits.
  BoolColumn get systeme => boolean().withDefault(const Constant(false))();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

@TableIndex(name: 'idx_utilisateur_rev', columns: {#rev})
@TableIndex(name: 'idx_utilisateur_nom', columns: {#nom})
class Utilisateurs extends Table with ColonnesSync {
  @override
  String get tableName => 'utilisateur';

  TextColumn get nom => text().withLength(min: 1, max: 120)();

  /// Identifiant de connexion PC (unique, insensible à la casse : stocké en minuscules).
  TextColumn get identifiant => text().nullable().unique()();
  TextColumn get pinHash => text().nullable()();
  TextColumn get motDePasseHash => text().nullable()();

  /// Fonction affichée, texte libre (les droits viennent des rôles).
  TextColumn get fonction => text().nullable()();

  /// Langue de l'interface choisie par l'utilisateur : fr, ar ou en.
  TextColumn get langue => text().withDefault(const Constant('fr'))();
  TextColumn get photo => text().nullable()();

  /// Ouvre automatiquement l'impression de la fiche suiveuse à l'affectation.
  BoolColumn get fichePapierDefaut => boolean().withDefault(const Constant(false))();

  /// v17 — réglages propres à la personne (voir `AccesPersonne`), null = comme ses rôles.
  TextColumn get acces => text().nullable()();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
  IntColumn get echecsConnexion => integer().withDefault(const Constant(0))();
  DateTimeColumn get verrouilleJusqua => dateTime().nullable()();
  DateTimeColumn get derniereConnexion => dateTime().nullable()();
}

/// Un utilisateur peut cumuler plusieurs rôles (petit atelier : responsable = ingénieur = facturation).
@TableIndex(name: 'idx_utilisateur_role_u', columns: {#utilisateurId})
@TableIndex(name: 'idx_utilisateur_role_rev', columns: {#rev})
class UtilisateurRoles extends Table with ColonnesSync {
  @override
  String get tableName => 'utilisateur_role';

  TextColumn get utilisateurId => text().references(Utilisateurs, #id)();
  TextColumn get roleId => text().references(Roles, #id)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {utilisateurId, roleId},
  ];
}

@TableIndex(name: 'idx_machine_rev', columns: {#rev})
class Machines extends Table with ColonnesSync {
  @override
  String get tableName => 'machine';

  TextColumn get nom => text().withLength(min: 1, max: 120)();

  /// Type libre défini par l'atelier (tour, fraiseuse, …).
  TextColumn get type => text()();

  /// Commande numérique (Fanuc, …) ou null = conventionnelle.
  TextColumn get commandeNum => text().nullable()();

  /// Taux horaire en DA/h ; aucune valeur par défaut (saisi par l'atelier).
  RealColumn get tauxHoraire => real().nullable()();

  /// `active` ou `en_panne` (une machine en panne refuse les affectations).
  TextColumn get statut => text().withDefault(const Constant('active'))();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

@TableIndex(name: 'idx_utilisateur_machine_rev', columns: {#rev})
class UtilisateurMachines extends Table with ColonnesSync {
  @override
  String get tableName => 'utilisateur_machine';

  TextColumn get utilisateurId => text().references(Utilisateurs, #id)();
  TextColumn get machineId => text().references(Machines, #id)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {utilisateurId, machineId},
  ];
}

/// Société cliente. Les informations fiscales sont toutes optionnelles (§ 4 Facturation ouverte).
@TableIndex(name: 'idx_client_societe', columns: {#societeNormalisee})
@TableIndex(name: 'idx_client_rev', columns: {#rev})
class Clients extends Table with ColonnesSync {
  @override
  String get tableName => 'client';

  TextColumn get societe => text()();

  /// Nom en minuscules sans espaces superflus : recherche et détection de doublons.
  TextColumn get societeNormalisee => text()();
  TextColumn get telephone => text().nullable()();
  TextColumn get adresse => text().nullable()();
  TextColumn get nif => text().nullable()();
  TextColumn get rc => text().nullable()();
  TextColumn get nis => text().nullable()();
  TextColumn get articleImposition => text().nullable()();

  /// Marge spécifique à ce client (%), sinon celle de la méthode de tarification.
  RealColumn get margePct => real().nullable()();

  /// Si le client a été fusionné dans un autre (Fusion de clients), id du client conservé.
  TextColumn get fusionneDans => text().nullable()();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

/// Personne de contact chez une société (une société peut en avoir plusieurs).
@TableIndex(name: 'idx_client_contact_client', columns: {#clientId})
class ClientContacts extends Table with ColonnesSync {
  @override
  String get tableName => 'client_contact';

  TextColumn get clientId => text().references(Clients, #id)();
  TextColumn get nom => text()();
  TextColumn get telephone => text().nullable()();
  TextColumn get email => text().nullable()();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

/// Matière (nuance telle que l'atelier la nomme ; aucune liste imposée).
class Matieres extends Table with ColonnesSync {
  @override
  String get tableName => 'matiere';

  TextColumn get nom => text()();

  /// rond, plat, tube, … (texte libre).
  TextColumn get forme => text().nullable()();

  /// Dernier prix connu, en DA par `unite`.
  RealColumn get prixUnitaire => real().nullable()();

  /// Unité du prix : `kg` ou `m`.
  TextColumn get unite => text().withDefault(const Constant('kg'))();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

/// Étape du flux. Code stable (`EtapeCode`), nom/ordre/visibilité modifiables.
class Etapes extends Table with ColonnesSync {
  @override
  String get tableName => 'etape';

  TextColumn get code => text().unique()();

  /// Nom personnalisé ; null = nom traduit par défaut.
  TextColumn get nom => text().nullable()();
  IntColumn get ordre => integer()();

  /// Rôle responsable par défaut de l'étape (optionnel).
  TextColumn get roleResponsableId => text().nullable().references(Roles, #id)();
  BoolColumn get obligatoire => boolean().withDefault(const Constant(true))();
  BoolColumn get visible => boolean().withDefault(const Constant(true))();
}

/// Listes modifiables : motifs de pause, de rejet, de retour arrière, d'annulation.
@TableIndex(name: 'idx_motif_type', columns: {#type, #ordre})
class Motifs extends Table with ColonnesSync {
  @override
  String get tableName => 'motif';

  /// `pause`, `rejet`, `retour`, `annulation`.
  TextColumn get type => text()();

  /// Code d'un motif fourni d'origine (traduit), null pour un motif créé par l'atelier.
  TextColumn get code => text().nullable()();

  /// Libellé saisi par l'atelier ; null = libellé traduit du code.
  TextColumn get libelle => text().nullable()();
  IntColumn get ordre => integer().withDefault(const Constant(0))();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

/// Niveaux de priorité (Urgente, Normale, Basse ; modifiables).
class NiveauxPriorite extends Table with ColonnesSync {
  @override
  String get tableName => 'niveau_priorite';

  TextColumn get code => text().unique()();
  TextColumn get libelle => text().nullable()();

  /// Plus petit = plus prioritaire.
  IntColumn get rang => integer()();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

/// Paramètres de l'atelier (clé → valeur JSON) : entreprise, horaires, préfixes…
class Parametres extends Table with ColonnesSync {
  @override
  String get tableName => 'parametre';

  TextColumn get cle => text().unique()();
  TextColumn get valeur => text()();
}

/// Préférences par utilisateur (vue Kanban/Tableau, filtres…), synchronisées.
class PreferencesUtilisateur extends Table with ColonnesSync {
  @override
  String get tableName => 'preference_utilisateur';

  TextColumn get utilisateurId => text().references(Utilisateurs, #id)();
  TextColumn get cle => text()();
  TextColumn get valeur => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {utilisateurId, cle},
  ];
}

/// Appareil connu du Serveur (téléphone, poste client, poste admin, serveur).
class Appareils extends Table with ColonnesSync {
  @override
  String get tableName => 'appareil';

  /// `telephone`, `poste_client`, `poste_admin`, `serveur`.
  TextColumn get type => text()();
  TextColumn get nom => text()();
  TextColumn get utilisateurId => text().nullable().references(Utilisateurs, #id)();

  /// Hash du jeton d'accès remis à l'appairage (jamais le jeton en clair).
  TextColumn get jetonHash => text().nullable()();
  TextColumn get versionApp => text().nullable()();
  DateTimeColumn get derniereSynchro => dateTime().nullable()();

  /// Désactivé = l'appareil ne peut plus synchroniser (téléphone perdu).
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

/// Dernier numéro émis par série et par année (CMD, BL, FAC).
/// Copié aussi hors base pour protéger la numérotation après restauration (§ 5).
class Sequences extends Table with ColonnesSync {
  @override
  String get tableName => 'sequence';

  TextColumn get serie => text()();
  IntColumn get annee => integer()();
  IntColumn get dernierNumero => integer().withDefault(const Constant(0))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {serie, annee},
  ];
}

/// Méthode de tarification versionnée : chaque prix garde la version utilisée.
class MethodesTarification extends Table with ColonnesSync {
  @override
  String get tableName => 'methode_tarification';

  IntColumn get version => integer()();

  /// Éléments activés et coefficients (JSON). Aucune valeur par défaut de taux ni de marge.
  TextColumn get definition => text()();
  BoolColumn get active => boolean().withDefault(const Constant(false))();
}
