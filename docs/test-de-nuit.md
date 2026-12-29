# Test de nuit

`.github/workflows/nuit.yml` tourne chaque nuit à 02:17 (heure d'Algérie) sur la branche `main`.

- 4 groupes de 100 ateliers simulés : 1 Serveur, 1 poste client, 3 téléphones, 800 actions chacun
  (commandes, affectations, DÉBUT / PAUSE / FIN, pointage au bureau, contrôle, BL, paiements,
  retours…), réseau coupé au hasard et horloges décalées.
- Après les actions, des règles sont vérifiées : aucune pièce perdue ou bloquée, quantités et
  montants justes, mêmes données sur tous les appareils, base intacte.
- La suite de tests complète est aussi relancée.

**En cas d'échec** : un ticket « Test de nuit en échec » s'ouvre dans l'onglet *Issues*, avec la
graine. La même graine refait exactement les mêmes actions :

    FUZZ_GRAINES=70012 FUZZ_PAS=800 flutter test test/simulation/fuzz_atelier_test.dart

Le ticket se ferme tout seul quand une nuit suivante passe.

**Lancer à la main** : onglet *Actions* → *Test de nuit* → *Run workflow*.

GitHub arrête les tâches planifiées d'un dépôt public après 60 jours sans activité : il suffit
alors de réactiver *Test de nuit* dans l'onglet *Actions*.

Le dépôt est public : seules des données inventées par la simulation y sont écrites, jamais un
rapport d'erreur de client.
