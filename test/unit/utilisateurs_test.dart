import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/db/database.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/utilisateurs_repository.dart';

import '../helpers.dart';

Matcher erreur(ErreurUtilisateur e) => throwsA(isA<UtilisateurException>().having((x) => x.erreur, 'erreur', e));

void main() {
  late Contexte c;
  setUp(() async => c = await Contexte.creer());
  tearDown(() => c.db.close());

  test('création : secrets hachés, identifiant en minuscules, historique écrit', () async {
    final id = await c.utilisateurs.creer(
      SaisieUtilisateur(
        nom: '  Karim B. ',
        identifiant: 'Karim',
        motDePasse: 'motdepasse',
        pin: '1111',
        roleIds: {await c.roleId('ouvrier')},
      ),
      acteur: Acteur.systeme,
    );
    final d = (await c.utilisateurs.detail(id))!;
    expect(d.utilisateur.nom, 'Karim B.');
    expect(d.utilisateur.identifiant, 'karim');
    expect(d.utilisateur.pinHash, isNot(contains('1111')));
    expect(d.roles.single.modele, 'ouvrier');
    final h = await (c.db.select(c.db.historiques)..where((x) => x.entiteId.equals(id))).get();
    expect(h.single.action, 'creation');
  });

  group('validations', () {
    test('au moins un moyen de connexion', () async {
      expect(
        c.utilisateurs.creer(
          SaisieUtilisateur(nom: 'X', roleIds: {await c.roleId('ouvrier'), await c.roleId('controle')}),
          acteur: Acteur.systeme,
        ),
        erreur(ErreurUtilisateur.aucunAcces),
      );
    });
    test('un ouvrier sans téléphone : ni PIN ni mot de passe', () async {
      final id = await c.utilisateurs.creer(
        SaisieUtilisateur(nom: 'Sans téléphone', roleIds: {await c.roleId('ouvrier')}),
        acteur: Acteur.systeme,
      );
      final u = await (c.db.select(c.db.utilisateurs)..where((x) => x.id.equals(id))).getSingle();
      expect((u.pinHash, u.motDePasseHash, u.identifiant), (null, null, null));
    });
    test('au moins un rôle', () async {
      expect(
        c.utilisateurs.creer(
          const SaisieUtilisateur(nom: 'X', pin: '1234', roleIds: {}),
          acteur: Acteur.systeme,
        ),
        erreur(ErreurUtilisateur.aucunRole),
      );
    });
    test('PIN de 4 chiffres', () async {
      expect(
        c.utilisateurs.creer(
          SaisieUtilisateur(nom: 'X', pin: '12', roleIds: {await c.roleId('ouvrier')}),
          acteur: Acteur.systeme,
        ),
        erreur(ErreurUtilisateur.pinInvalide),
      );
    });
    test('mot de passe trop court', () async {
      expect(
        c.utilisateurs.creer(
          SaisieUtilisateur(nom: 'X', identifiant: 'x', motDePasse: '123', roleIds: {await c.roleId('ouvrier')}),
          acteur: Acteur.systeme,
        ),
        erreur(ErreurUtilisateur.motDePasseCourt),
      );
    });
    test('mot de passe sans identifiant', () async {
      expect(
        c.utilisateurs.creer(
          SaisieUtilisateur(nom: 'X', motDePasse: '123456', roleIds: {await c.roleId('ouvrier')}),
          acteur: Acteur.systeme,
        ),
        erreur(ErreurUtilisateur.motDePasseSansIdentifiant),
      );
    });
    test('identifiant unique, sans tenir compte des majuscules', () async {
      await c.creerAdmin(identifiant: 'Adel');
      expect(
        c.utilisateurs.creer(
          SaisieUtilisateur(nom: 'Autre', identifiant: 'ADEL', motDePasse: '123456', roleIds: {await c.roleId('achats')}),
          acteur: Acteur.systeme,
        ),
        erreur(ErreurUtilisateur.identifiantPris),
      );
    });
  });

  test('nombre illimité : 300 ouvriers créés et listés', () async {
    final role = await c.roleId('ouvrier');
    await c.db.batch((b) {
      for (var i = 0; i < 300; i++) {
        b.insert(c.db.utilisateurs, UtilisateursCompanion.insert(nom: 'Ouvrier $i', pinHash: const Value('x')));
      }
    });
    final ids = (await c.db.select(c.db.utilisateurs).get()).map((u) => u.id);
    await c.db.batch((b) {
      for (final id in ids) {
        b.insert(c.db.utilisateurRoles, UtilisateurRolesCompanion.insert(utilisateurId: id, roleId: role));
      }
    });
    expect((await c.utilisateurs.lister()).length, 300);
  });

  group('retrait (§ 4)', () {
    test('sans historique → supprimé (secrets effacés)', () async {
      final admin = await c.creerAdmin();
      final id = await c.creerOuvrier('Nouveau');
      expect(await c.utilisateurs.retirer(id, acteur: Acteur(utilisateurId: admin)), ResultatRetrait.supprime);
      final u = await (c.db.select(c.db.utilisateurs)..where((x) => x.id.equals(id))).getSingle();
      expect(u.supprime, isTrue);
      expect(u.pinHash, isNull);
      expect((await c.utilisateurs.lister(inclureArchives: true)).map((d) => d.utilisateur.id), isNot(contains(id)));
    });

    test('avec historique → archivé, réactivable', () async {
      final admin = await c.creerAdmin();
      final id = await c.creerOuvrier('Ancien');
      // L'ouvrier a fait une action tracée.
      await c.historique.journaliser(
        acteur: Acteur(utilisateurId: id),
        entite: 'piece',
        action: 'debut',
        type: 'avance',
      );
      expect(await c.utilisateurs.retirer(id, acteur: Acteur(utilisateurId: admin)), ResultatRetrait.archive);
      final u = (await c.utilisateurs.detail(id))!.utilisateur;
      expect(u.actif, isFalse);
      expect(u.supprime, isFalse);
      expect(u.pinHash, isNotNull);
      expect((await c.utilisateurs.lister()).map((d) => d.utilisateur.id), isNot(contains(id)));
      expect((await c.utilisateurs.lister(inclureArchives: true)).map((d) => d.utilisateur.id), contains(id));
      await c.utilisateurs.reactiver(id, acteur: Acteur(utilisateurId: admin));
      expect((await c.utilisateurs.detail(id))!.utilisateur.actif, isTrue);
    });

    test('on ne se retire pas soi-même', () async {
      final admin = await c.creerAdmin();
      final autre = await c.creerAdmin(identifiant: 'admin2');
      expect(c.utilisateurs.retirer(admin, acteur: Acteur(utilisateurId: admin)), erreur(ErreurUtilisateur.soiMeme));
      expect(autre, isNotEmpty);
    });
  });

  group('protection du dernier responsable (§ 7)', () {
    test('ne peut pas être retiré', () async {
      final admin = await c.creerAdmin();
      expect(c.utilisateurs.retirer(admin, acteur: Acteur.systeme), erreur(ErreurUtilisateur.dernierAdmin));
    });

    test('ne peut pas perdre son rôle Responsable', () async {
      final admin = await c.creerAdmin();
      expect(
        c.utilisateurs.modifier(
          admin,
          SaisieUtilisateur(nom: 'Adel', identifiant: 'admin', roleIds: {await c.roleId('ouvrier')}),
          acteur: Acteur.systeme,
        ),
        erreur(ErreurUtilisateur.dernierAdmin),
      );
    });

    test('avec deux responsables, on peut en retirer un', () async {
      final a1 = await c.creerAdmin();
      final a2 = await c.creerAdmin(identifiant: 'admin2');
      expect(await c.utilisateurs.retirer(a1, acteur: Acteur(utilisateurId: a2)), isA<ResultatRetrait>());
      expect(c.utilisateurs.retirer(a2, acteur: Acteur.systeme), erreur(ErreurUtilisateur.dernierAdmin));
    });
  });

  test('modification : secrets conservés si laissés vides, rôles remplacés', () async {
    final admin = await c.creerAdmin();
    final id = await c.creerOuvrier('Yacine');
    final avant = (await c.utilisateurs.detail(id))!.utilisateur.pinHash;
    await c.utilisateurs.modifier(
      id,
      SaisieUtilisateur(nom: 'Yacine M.', langue: 'ar', roleIds: {await c.roleId('controle')}),
      acteur: Acteur(utilisateurId: admin),
    );
    final d = (await c.utilisateurs.detail(id))!;
    expect(d.utilisateur.nom, 'Yacine M.');
    expect(d.utilisateur.langue, 'ar');
    expect(d.utilisateur.pinHash, avant);
    expect(d.roles.map((r) => r.modele), ['controle']);
  });
}
