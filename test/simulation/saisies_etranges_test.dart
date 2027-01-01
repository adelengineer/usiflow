// Saisies étranges : chaque action du bureau reçoit des valeurs folles (négatives, énormes,
// vides, mauvais type, chiffres arabes, émojis, morceaux de SQL, dates impossibles).
// Le Serveur doit refuser proprement ou accepter sans abîmer la base, jamais planter.
//
// ETRANGE_GRAINES=1,2 ETRANGE_PAS=4000 flutter test test/simulation/saisies_etranges_test.dart
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/security/hachage.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/flux_repository.dart';
import 'package:usiflow/data/repositories/plans_repository.dart';
import 'package:usiflow/domain/acces.dart';
import 'package:usiflow/domain/services/demo_service.dart';
import 'package:usiflow/network/bureau_telephone.dart';
import 'package:usiflow/network/erreurs_metier.dart';

import '../helpers.dart';

void main() {
  final graines = (Platform.environment['ETRANGE_GRAINES'] ?? '1').split(',').map(int.parse);
  final pas = int.parse(Platform.environment['ETRANGE_PAS'] ?? '1500');
  for (final g in graines) {
    test('saisies étranges, graine $g ($pas appels)', () async {
      final r = Random(g);
      final c = await Contexte.creer();
      addTearDown(c.db.close);
      await DemoService(c.db, hachage: const Hachage.rapide(), horloge: c.horloge).charger();
      final admin = await c.creerAdmin();
      await (c.db.update(c.db.utilisateurs)..where((u) => u.id.equals(admin))).write(
        UtilisateursCompanion(
          acces: Value(AccesPersonne(telephone: {for (final e in EcranTelephone.values) e: Niveau.modifier}).toJson()),
        ),
      );
      final plans = Directory.systemTemp.createTempSync('etrange-');
      addTearDown(() => plans.deleteSync(recursive: true));
      final bureau = BureauTelephone(c.db, dossierPlans: plans, horloge: c.horloge);

      Future<List<Map<String, Object?>>> q(String sql) async => [for (final x in await c.db.customSelect(sql).get()) x.data];
      T un<T>(List<T> l) => l[r.nextInt(l.length)];
      Future<String> id(String table, [String ou = '1']) async {
        final l = await q('SELECT id FROM $table WHERE $ou ORDER BY id');
        return l.isEmpty ? 'inconnu' : un(l)['id']! as String;
      }

      Future<String> piece(String etape) => id('piece', "etape_actuelle = '$etape' AND supprime = 0");
      const textes = ['', ' ', '٣٥', '12,5', "'; DROP TABLE piece; --", '🔧⚙️', '\u0000', '\n\n', 'ابن الجزائر 😀', '<b>x</b>', '"', '%_', '-1', '1e309', 'null'];
      Object? fou() => switch (r.nextInt(14)) {
        0 => -1,
        1 => 0,
        2 => 9007199254740991,
        3 => -9007199254740991,
        4 => 1e308,
        5 => 0.0000001,
        6 => null,
        7 => true,
        8 => <Object?>[],
        9 => <String, Object?>{},
        10 => 'x' * 100000,
        11 => 999999999,
        12 => '9999-99-99',
        _ => un(textes),
      };
      int n() => 1 + r.nextInt(5);

      // Une demande correcte pour chaque action ; on l'abîme ensuite (ou pas).
      final demandes = <String, Future<Map<String, Object?>> Function()>{
        'affecter': () async => {'piece': await piece('fabrication'), 'machine': await id('machine'), 'ouvrier': await id('utilisateur'), 'operation': null, 'quantite': n()},
        'commenter': () async => {'piece': await piece('ingenieur'), 'texte': 'ok'},
        'preparer': () async => {
          'piece': await piece('ingenieur'), 'lu': '2026-12-11T09:00:00Z', 'quandMeme': true, 'brut': 'Ø50', 'matiere': null,
          'operations': [
            for (var i = 0; i < n(); i++)
              <String, Object?>{'description': 'Op', 'type': null, 'minutes': 5, 'premiere': false, 'controleApres': false, 'nature': 'usinage', 'externe': r.nextInt(4) == 0, 'fournisseur': null},
          ],
        },
        'avancer': () async => {'piece': await piece('ingenieur')},
        'besoin': () async => {'piece': await piece('ingenieur'), 'matiere': true, 'designation': 'Acier', 'quantite': 2.5, 'unite': 'kg'},
        'reculer': () async => {
          'ecran': 'achats', 'piece': await piece('achats'), 'motif': null, 'texte': 'erreur', 'forcer': false, 'matiereRendue': false,
        },
        'acheter': () async => {'piece': await piece('achats'), 'quantite': 3, 'quantiteStock': 0, 'article': null, 'unite': 'kg', 'fournisseur': 'X'},
        'controler': () async => {
          'piece': await piece('controle'), 'controlee': n(), 'rejetee': r.nextInt(3), 'motif': null, 'texte': 'cote', 'mode': 'total', 'rebut': r.nextBool(), 'refaire': r.nextBool(), 'photo': null,
        },
        'livrer': () async => {
          'client': await id('client'), 'quantites': <String, Object?>{await piece('livraison'): n()}, 'recuPar': 'Ali',
        },
        'creerClient': () async => {'societe': 'Client ${r.nextInt(1 << 30)}', 'telephone': '0550', 'adresse': '', 'contact': 'Ali'},
        'modifierClient': () async => {'client': await id('client'), 'societe': 'Client ${r.nextInt(1 << 30)}', 'telephone': null, 'adresse': null},
        'articlesClient': () async => {'client': await id('client')},
        'creerCommande': () async => {
          'client': await id('client'), 'delai': '2027-02-01', 'bc': null, 'matiereClient': false, 'valider': r.nextBool(),
          'lignes': [for (var i = 0; i < n(); i++) <String, Object?>{'designation': 'P$i', 'quantite': n(), 'reference': null, 'urgente': false, 'reparation': false}],
        },
        'validerCommande': () async => {'commande': await id('commande')},
        'delaiCommande': () async => {'commande': await id('commande'), 'delai': '2027-03-01', 'motif': 'client'},
        'mouvements': () async => {'article': await id('article_stock')},
        'stock': () async => {'article': await id('article_stock'), 'type': un(['entree', 'sortie', 'inventaire']), 'quantite': n(), 'note': null},
        'creerArticle': () async => {'matiere': null, 'dimension': 'Ø${r.nextInt(900)}', 'unite': 'm', 'emplacement': null, 'quantite': n()},
        'envoyerSousTraitance': () async {
          final o = await q('SELECT o.id, o.piece_id p FROM operation o WHERE o.externe = 1 AND o.supprime = 0');
          final x = o.isEmpty ? {'id': 'x', 'p': 'y'} : un(o);
          return {'piece': x['p'], 'operation': x['id'], 'fournisseur': 'ST', 'quantite': n(), 'retour': '2027-01-20', 'bon': null};
        },
        'recevoirSousTraitance': () async => {'envoi': await id('sous_traitance'), 'bonnes': n(), 'refusees': 0, 'motif': null},
        'proposerPrix': () async => {'piece': await id('piece')},
        'fixerPrix': () async => {'piece': await piece('tarification'), 'prix': 1500},
        'encaisser': () async => {'bl': await id('livraison'), 'mode': 'especes', 'montant': 100, 'note': null, 'echeance': null},
        'calculerDevis': () async => {'designation': 'Axe', 'client': await id('client')},
        'creerDevis': () async => {
          'client': await id('client'), 'validite': 30, 'note': null,
          'lignes': [for (var i = 0; i < n(); i++) <String, Object?>{'designation': 'P$i', 'quantite': n(), 'prix': 1000, 'calcule': r.nextBool()}],
        },
        'statutDevis': () async => {'devis': await id('devis'), 'statut': 'envoye'},
        'refuserDevis': () async => {'devis': await id('devis'), 'motif': 'prix', 'texte': null},
        'convertirDevis': () async => {'devis': await id('devis'), 'delai': '2027-02-10'},
      };

      void abimer(Map<String, Object?> d) {
        final k = un(d.keys.toList());
        final v = d[k];
        if (v is List && v.isNotEmpty && r.nextInt(4) != 0) {
          abimer(un(v) as Map<String, Object?>);
        } else if (v is Map<String, Object?> && v.isNotEmpty && r.nextInt(4) != 0) {
          abimer(v);
        } else {
          d[k] = fou();
        }
      }

      final plantages = <String, String>{}, acceptees = <String, int>{}, folles = <String, Set<String>>{};
      final colonnes = [
        for (final t in await q("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'"))
          for (final col in await q('PRAGMA table_info("${t['name']}")'))
            if (RegExp('INT|REAL').hasMatch('${col['type']}') && RegExp('quantite|montant|prix|minutes|cout|validite').hasMatch('${col['name']}'))
              (t['name']! as String, col['name']! as String),
      ];
      final signales = <String>{};
      for (var i = 0; i < pas; i++) {
        final action = un(demandes.keys.toList());
        final d = await demandes[action]!();
        final abime = r.nextInt(5) != 0;
        if (abime) abimer(d);
        final resume = '$action ${'$d'.length > 300 ? '${'$d'.substring(0, 300)}…' : d}';
        try {
          await bureau.agir(action, d, utilisateurId: admin, appareilId: 'tel');
          acceptees[action] = (acceptees[action] ?? 0) + 1;
        } on BureauException {
          // refus normal
        } on FluxException {
          // refus normal
        } on PlanException {
          // refus normal
        } catch (e, pile) {
          if (codeErreurMetier(e) == null) {
            final ou = '$pile'.split('\n').where((l) => l.contains('package:usiflow')).take(2).join(' | ');
            plantages.putIfAbsent('$action ${e.runtimeType} ${'$e'.split('\n').first}', () => '$resume\n     $ou');
          }
          continue;
        }
        for (final (t, col) in colonnes) {
          if (signales.contains('$t.$col')) continue;
          final l = await q('SELECT "$col" v FROM "$t" WHERE "$col" < 0 OR "$col" > 1e12 LIMIT 1');
          // Une sortie de stock est un mouvement négatif.
          if (l.isEmpty || (t == 'mouvement_stock' && (l.first['v']! as num) < 0 && (l.first['v']! as num) > -1e12)) continue;
          signales.add('$t.$col');
          folles.putIfAbsent('$t.$col = ${l.first['v']}', () => {}).add(resume);
        }
      }
      expect((await q('PRAGMA integrity_check')).single.values.single, 'ok');
      expect(await q('PRAGMA foreign_key_check'), isEmpty);
      // Tous les écrans s'ouvrent encore.
      for (final e in EcranTelephone.values) {
        try {
          await bureau.vue(e, admin);
        } catch (x) {
          plantages['ÉCRAN ${e.name} $x'] = '';
        }
      }
      // ignore: avoid_print
      print('@@ graine $g acceptées : $acceptees');
      final bilan = [
        for (final e in plantages.entries) 'PLANTAGE ${e.key}\n     ${e.value}',
        for (final e in folles.entries) 'VALEUR FOLLE ${e.key}  ←  ${e.value.first}',
      ];
      expect(bilan, isEmpty, reason: bilan.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
