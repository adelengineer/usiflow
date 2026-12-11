# Architecture d'UsiFlow

Ce document explique **comment** UsiFlow est construit et **pourquoi**. Chaque décision renvoie au
cahier des charges (§ = section du cahier). Il est mis à jour à chaque phase.

## 1. Vue d'ensemble

```
            Wi-Fi / câble de l'atelier (pas d'internet)
  ┌──────────────────────┐      HTTP :8742       ┌───────────────────────┐
  │  PC Serveur          │◀──────────────────────│ Téléphones (Android)  │
  │  SQLite de référence │                       │ SQLite locale (cache) │
  │  + serveur HTTP      │◀──────────────────────│ Postes clients (PC)   │
  │  + licence (plus tard)│                      │ SQLite locale (cache) │
  └──────────────────────┘                       └───────────────────────┘
```

- **Un seul code Flutter** pour Windows et Android (§ 9 : un développeur, deux plateformes).
- **Un seul Serveur** par atelier : il détient la base de référence. Plusieurs PC peuvent être
  utilisés par des responsables : *Admin* est un **rôle**, pas un appareil (§ 7).
- **Tout appareil fonctionne hors ligne** avec sa propre base SQLite, même schéma que le Serveur (§ 7).

## 2. Couches

| Couche | Contenu | Règle |
|---|---|---|
| `core` | config, thème, hachage, ids, horloge, numérotation | aucune dépendance vers les autres couches |
| `data` | tables Drift, migrations, données initiales, repositories | règles de persistance (archivage, protections) |
| `domain` | étapes, permissions, services (connexion) | logique métier testable sans interface |
| `device` | configuration locale de l'appareil | stockée hors base (connue avant d'ouvrir la base) |
| `network` | serveur HTTP local, client, appairage, synchronisation | contrat dans `network/protocole.dart` |
| `features` | écrans | aucun accès SQL direct : passe par les providers |

**Injection** : Riverpod (`lib/providers.dart`). Les tests remplacent la base, l'horloge, le hachage
ou le stockage par des versions en mémoire.

**Navigation** : go_router ; la fonction pure `redirection()` (testée) décide de l'écran selon
l'état : mode non choisi → choix du mode ; Serveur sans responsable → assistant ; client non
appairé → connexion au Serveur ; non connecté → login ; sinon accueil du rôle.

## 3. Base de données

- **SQLite via Drift** (`lib/data/db`). 37 tables synchronisées + 2 tables locales.
- Les noms de tables et colonnes suivent le **modèle de données du cahier** (§ 6) : `piece`,
  `operation`, `affectation`, `pointage`, `lot`, `controle`, `historique`, `fiche_imprimee`, etc.
- **Dates** en texte ISO-8601 UTC ; **montants** en DA ; **cotes** en mm ; **temps** calculés en minutes
  à partir des pointages (horodatage à la seconde).
- **Index** sur les champs de recherche (§ 7 Volume) : étape, client, ouvrier, délai, date, désignation, `rev`.
- **Pointages et historique : ajout seulement.** Une correction est une nouvelle ligne qui référence
  l'ancienne (§ 7 Traçabilité) — donc aucun conflit de synchronisation sur ces tables.
- **Rien n'est effacé** : archivage (`actif = false`) si la ligne a un historique, sinon marque de
  suppression `supprime = true` (propagée aux appareils, secrets effacés).

### Colonnes communes (mixin `ColonnesSync`)

| Colonne | Rôle |
|---|---|
| `id` | UUID **v7** créé sur l'appareil (ordonné dans le temps → index compacts, pas de conflit hors ligne) |
| `created_at`, `updated_at` | dates UTC |
| `rev` | révision attribuée **par le Serveur** (compteur global) |
| `appareil_origine` | appareil auteur de la dernière écriture |
| `supprime` | marque de suppression |

### Révisions et synchronisation incrémentale

Sur le Serveur, des **déclencheurs SQLite** donnent une nouvelle `rev` (unique, croissante) à
chaque insertion ou modification. Un appareil demande « tout ce qui a `rev` > ma dernière rev ».
Avantages : insensible aux horloges fausses des téléphones, une seule requête indexée par table,
pagination sans perte (coupure à la plus petite dernière rev des tables tronquées — testé).
Les colonnes purement techniques (`derniere_synchro`) ne créent pas de révision.

### Migrations

`schemaVersion` dans `database.dart`. Toute modification de table = **+1** et une étape dans
`onUpgrade` (jamais de changement silencieux). Les déclencheurs sont réinstallés à chaque migration.
Avant une migration en production, une sauvegarde est faite (module Sauvegarde, phase suivante).
Le protocole réseau vérifie que Serveur et appareils ont **la même version de schéma**.

### Données initiales

Créées **uniquement sur le Serveur** (`activerModeServeur`) ; les appareils les reçoivent avec les
mêmes identifiants. Seul ce que le cahier fixe : 9 étapes, 7 rôles modèles, motifs de pause (§ 4),
2 motifs de rejet cités en exemple, motifs de retour de la maquette, priorités Urgente/Normale/Basse,
préfixes CMD/BL. **Aucun taux horaire, marge, prix, machine ou client par défaut.**

## 4. Réseau local (`lib/network`)

| Route | Auth | Rôle |
|---|---|---|
| `GET /v1/info` | — | nom de l'atelier, versions, heure du Serveur |
| `POST /v1/appairage` | code à 6 chiffres | enregistre l'appareil, renvoie un jeton |
| `GET /v1/sync/tirer?depuis=N` | jeton | lignes avec `rev` > N |

- **Appairage** : le code est affiché sur le Serveur (Paramètres → Appareils), valable 10 min,
  **usage unique**. Sans lui, être sur le Wi-Fi ne suffit pas pour lire les données de l'atelier.
- **Jeton** : 256 bits aléatoires ; le Serveur n'en garde que le SHA-256. Désactiver un appareil
  (téléphone perdu) coupe immédiatement sa synchronisation.
- **Téléphones** : ne reçoivent que les tables de référence (utilisateurs, rôles, machines, étapes,
  motifs, priorités) et **jamais** les hash de mots de passe PC ni les clients/prix (§ 7 Confidentialité).
  Les pièces de l'ouvrier s'ajouteront avec le module Production.
- **Écart d'horloge** : mesuré à chaque synchro (`sync_etat.ecart_horloge_ms`) pour l'alerte du § 7.
- **Clés étrangères** : vérifiées sur le Serveur ; désactivées sur les appareils, qui appliquent ce
  que le Serveur (autorité) envoie, dans n'importe quel ordre de pages.

## 5. Sécurité

- Mots de passe et PIN : **PBKDF2-HMAC-SHA256**, sel aléatoire de 16 octets, 120 000 itérations
  (mot de passe) / 30 000 (PIN, téléphones modestes), calcul dans un isolat (interface fluide).
  Implémentation vérifiée contre les vecteurs de la RFC 7914.
- Un PIN à 4 chiffres reste devinable si quelqu'un vole la base : la vraie protection est le
  **verrouillage** (5 échecs → 5 minutes, compteur en base) et la désactivation des appareils perdus.
- Identifiant inconnu et mauvais mot de passe donnent **la même réponse**.
- Le **dernier responsable actif** ne peut être ni retiré ni privé de son rôle ; personne ne peut se
  retirer soi-même. Le rôle système *Responsable* garde toujours tous les droits.

## 6. Rôles et permissions

`Permissions` = étapes visibles + étapes confirmables + droits (`admin`, `voirPrix`, `voirClients`,
`affecter`, `retourArriere`, `parametres`), stockés en JSON dans `role.permissions` (extensible sans
migration ; codes inconnus ignorés). Un utilisateur cumule plusieurs rôles : ses droits sont
**l'union**. Chaque écran du PC déclare la condition qui le rend visible (`Section.autorisee`), et le
premier écran après connexion est le premier écran autorisé (« que dois-je faire maintenant », § 5).

## 7. Interface

- **Thème unique** `lib/core/theme/app_theme.dart` (palette de la maquette) ; **constantes**
  `lib/core/config/app_config.dart` ; **textes** `lib/l10n/*.arb` (247 clés × 3 langues).
- Arabe : `MaterialApp` passe automatiquement en droite-à-gauche ; les termes techniques restent en
  français (§ 5). Clavier PIN et codes toujours de gauche à droite.
- Langue **par utilisateur** (enregistrée sur son compte) ; avant connexion, langue de l'appareil.
- Téléphone : grandes cibles (touches PIN 76 dp), bandeau réseau vert/orange permanent.
- PC : raccourcis **Ctrl+K** (recherche) et **Ctrl+N** (nouvelle commande).
- Package `material_ui` : depuis Flutter 3.4x, Material est un package séparé du SDK.

## 8. Ce qui n'est pas encore fait (phases suivantes)

| Sujet | Où il s'insère |
|---|---|
| Envoi appareil → Serveur (file `sync_file_attente`, numéros provisoires, conflits signalés) | `network/synchronisation.dart` |
| Paramètres : machines, étapes, motifs, entreprise, numérotation, tarification ; assistant complet | `features/settings` |
| Commandes, Préparation, Achats, Affectation, pointage, Contrôle, Livraison, Paiement, Archive | nouvelles `features/*`, tables déjà prêtes |
| Sauvegarde quotidienne (+ copie des séquences hors base), restauration | nouveau module `core/sauvegarde` |
| Licence (fichier signé Ed25519 vérifié hors ligne) | Serveur uniquement |
| Test de charge (plusieurs années à 1000+ pièces/mois) | `test/charge` |
