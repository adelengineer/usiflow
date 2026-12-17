import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/roles_repository.dart';
import 'package:usiflow/data/repositories/utilisateurs_repository.dart';
import 'package:usiflow/domain/etapes.dart';
import 'package:usiflow/domain/permissions.dart';

import '../helpers.dart';

void main() {
  late Contexte c;
  setUp(() async => c = await Contexte.creer());
  tearDown(() => c.db.close());

  test('rôle personnalisé à nom libre, droits par cases', () async {
    final id = await c.roles.creer(
      nom: "Chef d'équipe",
      permissions: const Permissions(etapesVisibles: {EtapeCode.fabrication}, droits: {Droit.affecter}),
      acteur: Acteur.systeme,
    );
    final u = await c.utilisateurs.creer(
      SaisieUtilisateur(nom: 'Rachid', pin: '1234', roleIds: {id}),
      acteur: Acteur.systeme,
    );
    final p = await c.roles.permissionsDe(u);
    expect(p.a(Droit.affecter), isTrue);
    expect(p.voit(EtapeCode.fabrication), isTrue);
    expect(p.voit(EtapeCode.controle), isFalse);
  });

  test('cumul de rôles = union des droits', () async {
    final u = await c.utilisateurs.creer(
      SaisieUtilisateur(nom: 'Polyvalent', pin: '1234', roleIds: {await c.roleId('ingenieur'), await c.roleId('facturation')}),
      acteur: Acteur.systeme,
    );
    final p = await c.roles.permissionsDe(u);
    expect(p.confirme(EtapeCode.ingenieur), isTrue);
    expect(p.confirme(EtapeCode.tarification), isTrue);
    expect(p.a(Droit.voirPrix), isTrue);
  });

  test('les droits du rôle système ne peuvent pas être réduits', () async {
    final sys = (await c.roles.roleSysteme())!;
    await c.roles.modifier(roleId: sys.id, nom: 'Patron', permissions: Permissions.vide, acteur: Acteur.systeme);
    final apres = (await c.roles.roleSysteme())!;
    expect(apres.nom, 'Patron');
    expect(Permissions.fromJson(apres.permissions).estAdmin, isTrue);
  });

  test('suppression : jamais utilisé → supprimé ; utilisé → refusé ; ancien → archivé', () async {
    final libre = await c.roles.creer(nom: 'Magasinier', permissions: Permissions.vide, acteur: Acteur.systeme);
    expect(await c.roles.supprimer(roleId: libre, acteur: Acteur.systeme), ResultatSuppressionRole.supprime);

    final utilise = await c.roles.creer(nom: 'Régleur', permissions: Permissions.vide, acteur: Acteur.systeme);
    final admin = await c.creerAdmin();
    final u = await c.utilisateurs.creer(
      SaisieUtilisateur(nom: 'R', pin: '1234', roleIds: {utilise}),
      acteur: Acteur.systeme,
    );
    expect(await c.roles.supprimer(roleId: utilise, acteur: Acteur.systeme), ResultatSuppressionRole.encoreUtilise);

    await c.historique.journaliser(
      acteur: Acteur(utilisateurId: u),
      entite: 'piece',
      action: 'x',
      type: 'avance',
    );
    await c.utilisateurs.retirer(u, acteur: Acteur(utilisateurId: admin));
    expect(await c.roles.supprimer(roleId: utilise, acteur: Acteur.systeme), ResultatSuppressionRole.archive);

    expect(await c.roles.supprimer(roleId: (await c.roles.roleSysteme())!.id, acteur: Acteur.systeme), ResultatSuppressionRole.systeme);
  });
}
