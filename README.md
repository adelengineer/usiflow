# UsiFlow

Suivi d'atelier d'usinage : chaque pièce, de la **commande** à l'**archive**, avec le temps réel
pointé par les ouvriers sur leur téléphone. Un seul code Flutter pour **Windows** (bureau) et
**Android** (atelier), qui fonctionne **sans internet** sur le réseau local de l'atelier.

> Source de vérité fonctionnelle : le cahier des charges (Claude Doc) et la maquette validée.
> Les choix techniques et leurs raisons sont dans [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## État : phase 3 — tout le flux atelier, de la commande à l'archive

| Fait | Détail |
|---|---|
| Architecture | Couches `core / data / domain / device / network / features`, Riverpod, go_router |
| Base de données | SQLite (Drift), **37 tables** couvrant tout le modèle de données du cahier des charges, migrations versionnées, index pour 1000+ pièces/mois |
| Prête pour la synchro | UUID v7 créés sur l'appareil, révision serveur (`rev`) sur chaque ligne, marque de suppression, file d'attente locale |
| 3 langues | Français, arabe (droite à gauche), anglais — **choix par utilisateur** ; textes dans `lib/l10n/*.arb` |
| Charte | Couleurs et polices de la maquette (IBM Plex Sans + IBM Plex Sans Arabic, intégrées : pas besoin d'internet) |
| Utilisateurs | Nombre illimité, plusieurs rôles par personne, archivage si historique sinon suppression, dernier responsable protégé |
| Rôles | 7 modèles modifiables + rôles à nom libre ; cases : étapes visibles / confirmables, prix, clients, affecter, retour arrière, paramètres |
| Connexion | PC : identifiant + mot de passe. Téléphone : carte du nom + PIN 4 chiffres. Verrouillage après 5 échecs |
| Modes d'appareil | **Serveur** (PC principal), **Poste client** (autre PC), **Téléphone** — choisis au 1er lancement |
| Réseau local | Serveur HTTP intégré, appairage par **code à 6 chiffres**, synchronisation **dans les deux sens** (le travail fait hors ligne part au retour du réseau) |
| Écrans | Choix du mode, assistant de 1er démarrage, connexion au Serveur, connexions PC/PIN, cadre PC (barre latérale de la maquette, recherche Ctrl+K), « À faire maintenant », Paramètres → Utilisateurs / Machines / Clients / Rôles / Étapes / Motifs / Appareils, accueil téléphone |
| Machines | Ouvriers habilités par machine (et machines dans la fiche de l'ouvrier), commande numérique, taux horaire facultatif, état « en panne » |
| Clients | Contacts, infos fiscales facultatives (NIF, RC, NIS, article), marge propre, détection des doublons, **fusion** |
| Commandes | Société puis pièces, délai, priorité, matière client (Achats sautée), pièces déjà faites pour ce client proposées. Numéro **CMD-AAAA-NNNNN** donné par le Serveur ; hors ligne, numéro provisoire remplacé au retour du réseau |
| Flux de la pièce | Étapes dans l'ordre choisi dans Paramètres (étapes masquées sautées). Conditions de sortie : Achats = quantité achetée, Fabrication = toutes les opérations finies (ou « Passer sans temps » sur PC), Tarification = prix. **Retour arrière** à chaque étape, motif obligatoire, rien n'est effacé |
| Préparation | Gamme (opérations + type de machine), brut, matière |
| Affectation | Pièces à affecter (rejetées signalées) ; file de chaque machine : ⚡ en premier, monter/descendre, retirer ; seuls les ouvriers habilités, machine en panne refusée |
| Téléphone ouvrier | Pièce suivante en grande carte, boutons **DÉBUT / PAUSE (motif) / REPRISE / FIN (quantité)** utilisables avec des gants, liste « Ensuite » |
| Fiche papier | Saisie sur PC de Début/Fin/Quantité écrits par l'ouvrier (temps compté pour lui) ; « Passer sans temps » avec avertissement + « J'ai compris » |
| Contrôle | 100 % ou échantillon, quantité rejetée → motif obligatoire → retour en Fabrication pour retouche, visible dans Notifications |
| Tarification | Prix par pièce toujours décidé par une personne. Méthode de calcul **facultative et versionnée** (Paramètres → Tarification) : prix proposé = (Σ minutes ÷ 60 × taux DA/h de chaque machine + matière DA + frais extérieurs DA) × (1 + marge %) ÷ quantité, marge du client prioritaire, éléments manquants signalés. Le prix proposé, la version et le détail sont gardés avec le prix final |
| Livraison & paiement | BL par client, **livraison partielle**, numéro **BL-AAAA-NNNNN** donné par le Serveur seulement ; liste des BL ; « Payée » → Archive |
| Suivi | **Kanban ou Tableau**, choix retenu par utilisateur ; fiche pièce avec historique complet et temps réel |
| Paramètres | + Matières (nuance, forme, dernier prix DA/kg ou DA/m), Numérotation (préfixes, reprise d'un carnet existant, jamais vers le bas), Entreprise (coordonnées, NIF/NIS/RC/AI/RIB) |
| Impression | **Fiche suiveuse** A5 avec QR (par travail, par machine ou toutes), ouverte automatiquement si l'ouvrier est en « fiche papier par défaut », suivie jusqu'à sa saisie (« fiches non rendues ») ; **bon de livraison** A4 (coordonnées de l'atelier, client, prix si autorisé). PDF en FR/AR/EN, aperçu avant impression |
| Sauvegarde | Serveur : **automatique chaque jour** (copie cohérente `VACUUM INTO`) dans un dossier choisi (2e disque conseillé), N dernières gardées, « Sauvegarder maintenant », alerte si rien depuis 48 h ; **restauration** au redémarrage (ancienne base gardée) avec **copie de protection des séquences** : aucun numéro de commande/BL n'est jamais réutilisé |
| Accès à distance | Téléphone hors de l'atelier (4G, autre Wi-Fi) via le réseau privé **NetBird** (formule gratuite) : adresse « À distance » 100.x détectée et affichée dans Paramètres → Appareils, guide pas à pas FR/AR/EN |
| Mot de passe oublié | Sur le PC Serveur seulement : un code à 8 chiffres (15 min, 5 essais) est écrit dans `CODE-RECUPERATION-USIFLOW.txt` du dossier de données ; avec ce code on choisit un administrateur, on fixe un nouveau mot de passe (verrouillage levé, action journalisée, fichier supprimé) |
| Plans | PDF, photo **ou fichier CAO** (DXF, DWG, STEP, IGES, STL, SolidWorks…, ouvert avec le logiciel du PC) par pièce (« Ajouter le plan » en Préparation ou dans la fiche pièce, sur le Serveur), indice A, B… à chaque remplacement (ancien gardé), visible à toutes les étapes et sur le téléphone de l'ouvrier (téléchargé au Serveur puis gardé en cache) ; une nouvelle commande du même article reprend le dernier plan |
| Appairage sans rien taper | Le téléphone **cherche seul le Serveur** sur le Wi-Fi (diffusion UDP, port 8743) et l'affiche ; ou **scanne le QR** affiché dans Paramètres → Appareils (adresses + port + code). Saisie manuelle toujours possible. Sans routeur : **point d'accès mobile de Windows** sur le Serveur (carte + guide + bouton vers le réglage, 8 appareils par défaut) |
| Export Excel | **Un dossier par société** dans le dossier choisi à l'installation (modifiable dans Paramètres → Sauvegarde) : `<Société> - Commandes.xlsx` (Commandes avec état, quantités, prix, BL, date de paiement ; Livraisons ; Paiements) + `Fichiers/` avec copie des plans, photos et fichiers CAO, **liés** depuis Excel ; fichier global « Toutes les commandes ». Automatique chaque jour + « Exporter maintenant ». Lisible sans UsiFlow |
| Journée | Téléphone : gros bouton **Début de journée / Fin de journée** (fin refusée tant qu'un travail tourne ; le premier DÉBUT ouvre la journée si l'ouvrier a oublié). PC → **Journée** : présence de chaque ouvrier (arrivée, départ, durée) et **arrêts du jour** (chaque PAUSE jusqu'à la reprise) avec totaux par motif, par ouvrier et par machine, jour au choix |
| Alertes de délai | PC : pastille dans la barre du haut « N en retard · M bientôt » (rouge / orange), liste cliquable vers la fiche pièce, bandeau quand une nouvelle pièce passe en retard. Nombre de jours « bientôt » réglable (Paramètres → Entreprise, 2 par défaut). Téléphone : bandeau en haut si une pièce de l'ouvrier est en retard ou bientôt |
| Interactivité | Machines **en direct** (À faire + Affectation) : vert en marche, orange en pause avec motif (clignote), gris libre, rouge en panne, **chrono qui avance** depuis DÉBUT/PAUSE, ouvrier et pièce. **Glisser-déposer** : pièce « À affecter » → file d'une machine ; réordonner une file ; Kanban vers la colonne suivante (= avancer, mêmes contrôles) ou précédente (= retour arrière, motif demandé). Transitions douces entre écrans, compteurs animés, cartes en fondu. Téléphone : vibration + son à DÉBUT / PAUSE / FIN, bouton qui s'enfonce, message « C'est parti ! » / « Terminé » |
| Couleurs | Palette validée : une couleur par étape (repère dans la barre latérale, colonnes Kanban, étiquettes) et par statut (en cours, pause, pas commencé, retard, rejetée, terminée) — dans `app_theme.dart` |
| WhatsApp client | Livraison → « Prévenir le client (WhatsApp) » sur chaque client : choix du numéro (société ou contacts ; 0XXXXXXXXX converti en +213), message prêt avec la liste des pièces disponibles, modifiable ; ouvre WhatsApp (application ou WhatsApp Web) — l'envoi reste manuel. Message type modifiable dans Paramètres → Entreprise ([client], [pieces], [atelier]) |
| Mode Démo | Paramètres → Entreprise → « Charger la démo » (Serveur) : 3 clients, 3 machines, 3 ouvriers (PIN 1111) + un chef, 9 pièces à toutes les étapes (une en retard, une urgente, une machine en marche avec chrono, une en pause), journées et arrêts. Numéros DEMO-… (la numérotation CMD-… n'est jamais consommée). « Retirer la démo » efface tout (suppression logique, synchronisée) |
| Visite guidée | À la première ouverture de chaque écran (par utilisateur) : 3 conseils numérotés à la couleur de l'étape ; bouton « ? » pour les revoir |
| Écran atelier (TV) | À faire → « Écran atelier (TV) » : plein écran bleu nuit lisible de loin — machines en direct (état, chrono, ouvrier, pièce), compteurs, pièces en retard / bientôt, heure. Échap pour quitter |
| Estimé vs réel + TRS | Gamme : minutes estimées **par pièce** pour chaque opération (optionnel, schéma v5). Fiche pièce : temps estimé, réel et écart %. Journée → « TRS des machines » (jour / 7 / 30 jours) : Disponibilité = marche / (marche + arrêts pointés), Performance = Σ(quantité faite × min estimées) / marche, Qualité = (contrôlées − rejetées) / contrôlées, TRS = D × P × Q — formules affichées à l'écran |
| Devis | Écran **Devis** (schéma v6, tables `devis` + `devis_ligne` ; v7 : `achat.origine` achat/stock ; v8 : `article_stock`, `mouvement_stock`, `transfert_operation`) : client + lignes ; « Calculer » cherche les 5 dernières pièces de même désignation (même client d'abord) avec temps pointés → min/pièce, coût du temps (min / 60 × taux machine DA/h), matière (prix achats) par pièce, marge (client, sinon méthode) ; prix modifiable. Numéro DEV-AAAA-NNNNN (préfixe dans Numérotation), PDF A4 (sans les coûts internes), statuts brouillon / envoyé / accepté / refusé, « Créer la commande » en un clic |
| Rapport hebdomadaire | Journée → « Rapport de la semaine (PDF) » (semaine du lundi au dimanche du jour affiché) : commandes reçues, pièces livrées + BL, montant livré HT, encaissé, qualité, temps d'arrêt, pièces en retard, arrêts par motif, TRS par machine (formules). Copie dans `<données>/Rapports/` ; la semaine écoulée y est enregistrée automatiquement chaque lundi |
| Licence | Paramètres → Licence : code machine du Serveur (empreinte SHA-256 du MachineGuid Windows), clé `USF1.…` signée Ed25519 par l'éditeur (code machine + société + dernier jour), vérifiée hors ligne avec la clé publique intégrée. 30 jours d'essai sans clé, alerte à J-30, 7 jours de grâce, puis lecture seule (plus de nouvelles commandes ni de devis ; tout reste consultable, imprimable, exportable). Horloge reculée de plus de 24 h détectée. Les postes clients suivent l'état publié par le Serveur. Prix affiché : 80 000 DA/an. La clé privée (`usiflow-editeur.key`) n'est jamais dans le dépôt : posée dans le dossier des données du PC de l'éditeur, elle fait apparaître le générateur de clés |
| Grande démo (test de charge) | Paramètres → Entreprise → « Charger la grande démo » : simulation de 46 jours ouvrés (vendredi = repos) par les vrais repositories — 32 machines, 40 ouvriers + 6 personnes de bureau (identifiant `demo.chef`, mot de passe `demo1234`, PIN 1111), 25 clients complets, 13 matières, 520 commandes, plans PDF, pointages avec pauses et motifs, rejets et retouches, BL partiels, paiements en une ou deux fois, devis ; machines en marche à l'heure actuelle. Valeurs (taux, prix, temps) = exemples. Numéros `DEMO-…` : numérotation réelle intacte. Remplace la petite démo si elle est chargée. Retrait d’un clic. Chargement ≈ 20 s en test, écrans principaux < 150 ms avec ce volume |
| Colonnes côte à côte | Kanban et Affectation : barre de défilement visible et déplaçable, molette de la souris, boutons ◀ ▶ |
| Encaissement | Livraison → « À encaisser » : un bloc par BL (montant à payer = facture TTC si elle existe, sinon montant du BL), déjà payé, reste, barre de progression. « Encaisser » : montant (acompte ou solde, jamais plus que le reste), mode **espèces / CCP / chèque / virement / BaridiMob**, date, note. Liste des paiements, annulation avec motif (rien n'est effacé). Les pièces passent en Archive quand tous leurs BL sont soldés |
| Facture | Une facture par BL, numéro **FAC-AAAA-NNNNN** donné par le Serveur seulement (préfixe dans Numérotation). TVA en % réglable dans Paramètres → Entreprise (vide = pas de TVA, « Net à payer ») : TTC = HT × (1 + TVA / 100). PDF A4 FR/AR/EN : coordonnées et NIF/NIS/RC/AI, client, lignes, totaux, montant en lettres, RIB, mentions libres |
| Scan de fiche | Téléphone : « Scanner une fiche » lit le QR de la fiche suiveuse imprimée et ouvre le travail (DÉBUT / PAUSE / FIN) ; message clair si la fiche est inconnue, terminée ou affectée à un autre ouvrier |
| Copies de secours | Postes clients : copie quotidienne de leur base synchronisée (`<données>/Sauvegardes`), restaurable sur un nouveau Serveur si le PC Serveur est perdu (révisions reprises au-dessus de la plus haute connue). Serveur et postes : « Copier sur une clé USB… » (dossier `UsiFlow-Sauvegardes` + copie de protection des séquences) et pastille « Copie USB à faire » après 7 jours sans copie |
| Clé de signature APK | Secrets `USIFLOW_KEYSTORE_B64` + `USIFLOW_KEYSTORE_PASSWORD` dans la CI (jamais dans le dépôt) : mises à jour installées sans désinstaller — voir `docs/cle-signature-android.md` |
| Modèles d'impression | Paramètres → Impression : pour la Facture, le BL, le Devis, la Fiche suiveuse et le Rapport de la semaine — logo (début / centre / fin, taille) et cachet ou signature scannée (PNG/JPEG ≤ 400 Ko, communs), couleur, taille du texte, papier A4/A5, marges, langue fixe ou celle de l'utilisateur, titre, texte d'en-tête, pied de page, mentions, éléments affichés (coordonnées, NIF…, RIB, montant en lettres, signatures, n° de page, QR, légende, lignes de la fiche), colonnes (ordre par glisser, masquer, renommer ; colonnes essentielles obligatoires). Aperçu en direct sur un exemple, « Imprimer un exemple », retour au modèle d'origine. Synchronisé : tous les PC impriment pareil |
| Délais et rebut | Un délai est un jour local : la pièce n'est en retard qu'à partir du lendemain, et plus du tout une fois en Livraison / Paiement / Archive. Contrôle : rejet partiel « à retoucher » (seule la quantité rejetée retourne en Fabrication) ou « rebut » (la pièce continue avec le reste ; livrée en entier quand livrée ≥ quantité − rebut). Quantité faite bornée à la quantité affectée |
| Droit de timbre | Paramètres → Entreprise : taux, minimum, maximum (vides = pas de timbre, à régler selon la loi de finances). Ajouté à la facture seulement si le BL est payé en espèces : timbre = TTC × taux / 100, borné, arrondi au dinar |
| Disposition | Menu latéral en groupes (Général, Bureau, Préparation, Production, Clôture), repliable en icônes ; Notifications = cloche en haut avec le nombre ; Paramètres fixé en bas. Séparateur déplaçable entre « À affecter » et les machines, largeur des files machines et des colonnes du Kanban à la souris (double-clic : taille d'origine), colonnes du Kanban et du tableau masquables. Mémorisé par utilisateur (préférences synchronisées) ; « Réinitialiser la disposition » dans le menu Disposition |
| Achats assistés | Quantité proposée seulement quand le brut donne la longueur : « L120 » ou barre « Ø60 × 30 » → m = qté × L / 1000, SANS chute de coupe ; en pièces = qté ; rien en kg (masse volumique non saisie). Fournisseurs déjà utilisés en auto-complétion |
| Tests | 181 tests (unitaires + écrans), dont le flux complet d'une pièce à l'écran, le rejet au contrôle et le pointage sur téléphone |

Pas encore fait : facture, lecture du QR par le téléphone, copie des sauvegardes sur les postes clients, licence, test de charge.

## Installer (recommandé)

Chaque envoi sur GitHub construit automatiquement l'application (onglet **Actions** du dépôt →
dernier passage **CI** → section **Artifacts**) :

- **UsiFlow-Setup-Windows** : dézipper puis lancer `UsiFlow-Setup-<version>.exe`. Installation
  classique dans *Program Files*, raccourcis **menu Démarrer** et **Bureau**, règle de pare-feu
  pour le port **8742** (case cochée par défaut), désinstallation dans *Paramètres Windows →
  Applications*. Une nouvelle version s'installe par-dessus l'ancienne ; **les données de l'atelier
  sont conservées** (elles ne sont pas dans le dossier du programme).
- **UsiFlow-android-apk** : copier `app-release.apk` sur le téléphone et l'installer
  (autoriser « sources inconnues »).

L'application Windows démarre **agrandie**, avec sa propre barre de titre (bleu nuit) ;
**F11** passe en plein écran total et revient.

Les icônes (Windows `.ico` multi-tailles, Android adaptative + monochrome) sont générées par
`python3 tool/generer_icones.py` à partir de la même géométrie que le logo de l'application.

## Lancer depuis le code

### Prérequis

- [Flutter](https://docs.flutter.dev/get-started/install) **3.50.3** (canal stable), qui inclut Dart 3.14.
- Windows : Visual Studio 2022 avec la charge de travail « Développement Desktop en C++ ».
- Android : Android Studio (SDK Android) et un téléphone en mode développeur, ou un émulateur.

```bash
git clone https://github.com/adelengineer/usiflow.git
cd usiflow
flutter pub get
```

### Windows (PC Serveur ou Poste client)

```bash
flutter run -d windows                 # mode développement
flutter build windows --release        # exécutable : build\windows\x64\runner\Release\usiflow.exe
```

Sans l'installateur (lancement depuis le code), Windows demande l'autorisation réseau au premier
lancement du Serveur : acceptez pour que les téléphones puissent se connecter (port **8742**).

### Android (téléphone d'atelier)

```bash
flutter devices                        # vérifier que le téléphone est détecté
flutter run -d <id-du-téléphone>
flutter build apk --release            # APK : build/app/outputs/flutter-apk/app-release.apk
```

## Premier démarrage

1. **Sur le PC principal** : choisir **Serveur** → l'assistant demande le nom de l'atelier et crée
   le compte du **responsable** (identifiant + mot de passe, PIN optionnel).
2. Dans **Paramètres → Utilisateurs**, ajouter les ouvriers (nom, rôle *Ouvrier*, PIN à 4 chiffres).
3. Dans **Paramètres → Appareils**, noter l'adresse affichée (ex. `192.168.1.10 : 8742`) et cliquer
   **Appairer un appareil** : un code à 6 chiffres s'affiche (valable 10 minutes, usage unique).
4. **Sur le téléphone** (même Wi-Fi) : saisir l'adresse, un nom d'appareil et le code → la liste des
   ouvriers arrive ; chacun touche son nom et tape son PIN.
5. Un **autre PC du bureau** se connecte de la même façon en choisissant **Poste client**.

Un téléphone perdu se désactive dans **Paramètres → Appareils** : il ne peut plus synchroniser.

## Tests

```bash
flutter analyze
flutter test                 # tous les tests
flutter test test/unit       # règles métier, base, sécurité, réseau
flutter test test/widget     # parcours d'écrans
```

## Modifier sans chercher dans tout le code

| Je veux changer… | Où |
|---|---|
| Un texte (bouton, titre, message) | `lib/l10n/app_fr.arb`, `app_ar.arb`, `app_en.arb`, puis `flutter gen-l10n` |
| Une couleur, une police, une taille | `lib/core/theme/app_theme.dart` |
| Une constante (port, PIN, verrouillage, durée « Annuler », préfixes…) | `lib/core/config/app_config.dart` |
| Motifs, étapes, rôles, priorités | Dans l'application : **Paramètres** (aucune programmation) |
| Une table de la base | `lib/data/db/tables/*.dart`, puis `dart run build_runner build` et une **migration** (voir `docs/ARCHITECTURE.md`) |

## Structure

```
lib/
  core/        config, thème, sécurité (hachage), utilitaires (ids, horloge, numérotation)
  data/        base SQLite (tables, migrations, données initiales) et repositories
  domain/      étapes, permissions, services (connexion)
  device/      configuration locale de l'appareil (mode, Serveur, jeton)
  network/     serveur HTTP local, client, appairage, synchronisation
  features/    écrans (setup, auth, shell, todo, settings, phone)
  l10n/        traductions FR / AR / EN
test/          tests unitaires et d'écrans
docs/          architecture et décisions
```

## Licence des polices

IBM Plex Sans et IBM Plex Sans Arabic : SIL Open Font License 1.1 (`assets/fonts/OFL.txt`).
