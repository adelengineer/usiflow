import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/config/app_config.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/utilisateurs_repository.dart';
import 'package:usiflow/domain/etapes.dart';
import 'package:usiflow/domain/permissions.dart';
import 'package:usiflow/domain/services/auth_service.dart';

import '../helpers.dart';

void main() {
  late Contexte c;
  setUp(() async => c = await Contexte.creer());
  tearDown(() => c.db.close());

  test('connexion PC réussie : droits du rôle Responsable', () async {
    await c.creerAdmin();
    final r = await c.auth.connexionMotDePasse('ADMIN', 'secret123');
    expect(r, isA<ConnexionReussie>());
    final s = (r as ConnexionReussie).session;
    expect(s.permissions.estAdmin, isTrue);
    expect(s.utilisateur.derniereConnexion, c.horloge.maintenant());
  });

  test('identifiant inconnu et mauvais mot de passe : même réponse', () async {
    await c.creerAdmin();
    expect(await c.auth.connexionMotDePasse('inconnu', 'secret123'), isA<ConnexionRefusee>());
    final r = await c.auth.connexionMotDePasse('admin', 'faux');
    expect(r, isA<ConnexionRefusee>().having((x) => x.essaisRestants, 'restants', AppConfig.echecsAvantVerrouillage - 1));
  });

  test('verrouillage après N échecs, levé après la durée', () async {
    await c.creerAdmin();
    for (var i = 0; i < AppConfig.echecsAvantVerrouillage - 1; i++) {
      expect(await c.auth.connexionMotDePasse('admin', 'faux'), isA<ConnexionRefusee>());
    }
    expect(await c.auth.connexionMotDePasse('admin', 'faux'), isA<CompteVerrouille>());
    // Même le bon mot de passe est refusé pendant le verrouillage.
    expect(await c.auth.connexionMotDePasse('admin', 'secret123'), isA<CompteVerrouille>());
    c.horloge.avancer(AppConfig.dureeVerrouillage + const Duration(seconds: 1));
    expect(await c.auth.connexionMotDePasse('admin', 'secret123'), isA<ConnexionReussie>());
  });

  test('le responsable lève le verrouillage en réinitialisant le PIN', () async {
    final admin = await c.creerAdmin();
    final id = await c.creerOuvrier('Karim', pin: '1111');
    for (var i = 0; i < AppConfig.echecsAvantVerrouillage; i++) {
      await c.auth.connexionPin(id, '0000');
    }
    expect(await c.auth.connexionPin(id, '1111'), isA<CompteVerrouille>());
    await c.utilisateurs.modifier(
      id,
      SaisieUtilisateur(nom: 'Karim', pin: '2222', roleIds: {await c.roleId('ouvrier')}),
      acteur: Acteur(utilisateurId: admin),
    );
    expect(await c.auth.connexionPin(id, '2222'), isA<ConnexionReussie>());
  });

  test('connexion PIN d’un ouvrier : droits limités', () async {
    final id = await c.creerOuvrier('Sofiane', pin: '5678');
    final r = await c.auth.connexionPin(id, '5678');
    final p = (r as ConnexionReussie).session.permissions;
    expect(p.confirme(EtapeCode.fabrication), isTrue);
    expect(p.a(Droit.parametres), isFalse);
    expect(p.a(Droit.voirPrix), isFalse);
  });

  test('compte archivé refusé', () async {
    final admin = await c.creerAdmin();
    final id = await c.creerOuvrier('Parti', pin: '1111');
    await c.historique.journaliser(
      acteur: Acteur(utilisateurId: id),
      entite: 'piece',
      action: 'fin',
      type: 'avance',
    );
    await c.utilisateurs.retirer(id, acteur: Acteur(utilisateurId: admin));
    expect(await c.auth.connexionPin(id, '1111'), isA<CompteArchive>());
  });

  test('une connexion n’empêche pas la suppression (pas un « travail »)', () async {
    final admin = await c.creerAdmin();
    final id = await c.creerOuvrier('Essai', pin: '1111');
    await c.auth.connexionPin(id, '1111');
    expect(await c.utilisateurs.retirer(id, acteur: Acteur(utilisateurId: admin)), ResultatRetrait.supprime);
  });
}
