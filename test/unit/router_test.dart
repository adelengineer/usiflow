import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/device/config_appareil.dart';
import 'package:usiflow/features/shell/sections.dart';
import 'package:usiflow/router.dart';
import 'package:usiflow/domain/permissions.dart';

void main() {
  const vierge = ConfigAppareil(appareilId: 'a');
  String? r(ConfigAppareil c, {bool admin = true, bool connecte = false, String chemin = '/'}) =>
      redirection(config: c, adminExiste: admin, connecte: connecte, accueil: Section.todo, chemin: chemin);

  test('appareil neuf → choix du mode', () => expect(r(vierge), Routes.mode));
  test('Serveur sans responsable → assistant', () {
    expect(r(vierge.copyWith(mode: ModeAppareil.serveur), admin: false), Routes.assistant);
  });
  test('client non appairé → connexion au Serveur', () {
    expect(r(vierge.copyWith(mode: ModeAppareil.telephone)), Routes.connexionServeur);
    expect(r(vierge.copyWith(mode: ModeAppareil.posteClient)), Routes.connexionServeur);
  });
  test('non connecté → login', () {
    expect(r(vierge.copyWith(mode: ModeAppareil.serveur)), Routes.login);
    expect(r(vierge.copyWith(mode: ModeAppareil.serveur), chemin: Routes.login), isNull);
  });
  test('connecté : PC → shell, téléphone → /m', () {
    expect(r(vierge.copyWith(mode: ModeAppareil.serveur), connecte: true, chemin: Routes.login), Section.todo.route);
    final tel = vierge.copyWith(mode: ModeAppareil.telephone, hoteServeur: '1.2.3.4', jeton: 'j');
    expect(r(tel, connecte: true, chemin: Routes.login), Routes.telephone);
    expect(r(tel, connecte: true, chemin: '/app/parametres'), Routes.telephone);
  });

  test('accueil = premier écran autorisé du rôle', () {
    expect(Section.accueil(Permissions.tout), Section.todo);
    expect(Section.accueil(ModeleRole.controle.permissionsParDefaut), Section.suivi);
    expect(Section.accueil(ModeleRole.achats.permissionsParDefaut), Section.suivi);
  });

  test('écrans visibles par rôle', () {
    final ouvrier = ModeleRole.ouvrier.permissionsParDefaut;
    expect(Section.parametres.autorisee(ouvrier), isFalse);
    expect(Section.tarification.autorisee(ouvrier), isFalse);
    expect(Section.tarification.autorisee(ModeleRole.facturation.permissionsParDefaut), isTrue);
    expect(Section.values.every((s) => s.autorisee(Permissions.tout)), isTrue);
  });
}
