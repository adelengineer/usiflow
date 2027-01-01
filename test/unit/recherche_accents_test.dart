import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/texte.dart';
import 'package:usiflow/data/repositories/clients_repository.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/recherche_repository.dart';
import 'package:usiflow/data/repositories/suivi_repository.dart';

import '../helpers.dart';

void main() {
  test('Ø, É et majuscules accentuées : trouvés partout, avec ou sans accent', () async {
    final c = await Contexte.creer();
    final resp = Acteur(utilisateurId: await c.creerAdmin(), appareilId: 'pc');
    final client = await ClientsRepository(c.db, c.historique).creer(const SaisieClient(societe: 'SNC Frères ÉTOILE'), acteur: resp);
    await CommandesRepository(c.db, c.historique).creer(
      SaisieCommande(
        clientId: client,
        delai: DateTime.utc(2027, 2),
        lignes: const [SaisieLigne(designation: 'Douille Ø20', quantite: 4), SaisieLigne(designation: 'Écrou 50%', quantite: 2)],
      ),
      acteur: resp,
      surServeur: true,
    );
    final globale = RechercheRepository(c.db), suivi = SuiviRepository(c.db);
    for (final (texte, nom) in [
      ('Ø20', 'Douille Ø20'),
      ('ø20', 'Douille Ø20'),
      ('⌀20', 'Douille Ø20'),
      ('o20', 'Douille Ø20'),
      ('Douille Ø20', 'Douille Ø20'),
      ('Écrou', 'Écrou 50%'),
      ('écrou', 'Écrou 50%'),
      ('ECROU', 'Écrou 50%'),
      ('50%', 'Écrou 50%'),
      ('étoile écrou', 'Écrou 50%'),
    ]) {
      expect([for (final r in await globale.rechercher(texte)) r.designation], [nom], reason: 'recherche du haut : $texte');
      expect([for (final p in await suivi.surveiller(filtre: texte).first) p.piece.designation], [nom], reason: 'liste : $texte');
      expect(correspond(texte, [nom, 'SNC Frères ÉTOILE']), isTrue, reason: 'en mémoire : $texte');
    }
    expect(await globale.rechercher('Ø21'), isEmpty);
    await c.db.close();
  });
}
