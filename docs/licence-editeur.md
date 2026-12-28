# Licences UsiFlow — côté éditeur

La clé publique est dans `lib/core/licence/licence.dart` (`ReglesLicence.clePublique`).
La clé privée correspondante (`usiflow-editeur.key`) n'est **jamais** dans le dépôt :
elle reste sur le PC de l'éditeur, avec une copie de secours sur clé USB.
Perdue = impossible de renouveler les licences vendues (il faudrait une nouvelle paire,
une nouvelle version du programme, et une nouvelle clé pour chaque client).

Paire actuelle créée le 2026-12-20 (v0.3.34). L'ancienne paire (v0.3.16) n'est plus valable.

## Générateur

`UsiFlow-Generateur-Licence.exe` (construit par la CI Windows, pré-version « outils-editeur »).
Mettre `usiflow-editeur.key` dans le même dossier, double-cliquer :

1. **Nouvelle licence** : code machine du client (Paramètres → Licence sur son Serveur),
   société, dernier jour (par défaut : un an moins un jour). La clé est vérifiée avec la clé
   publique du programme, copiée dans le presse-papiers, enregistrée dans
   `Licences/<Société> - <4 derniers du code> - fin <date>.lic` et ajoutée à `licences-emises.csv`.
2. **Transfert** : coller la demande copiée par le client (base déplacée sur un nouveau PC) ;
   nouvelle clé pour le nouveau code, même date de fin.
3. **Vérifier** une clé reçue.

L'outil refuse une clé éditeur qui ne correspond pas au programme, et `--nouvelle-cle`
refuse d'écraser une clé existante.

Sans Windows : `dart run tool/generateur_licence.dart`.

Le Serveur affiche aussi une carte « Éditeur » dans Paramètres → Licence si
`usiflow-editeur.key` est dans son dossier de données (à ne faire que sur le PC de l'éditeur).
