import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/domain/etapes.dart';
import 'package:usiflow/domain/permissions.dart';

void main() {
  test('JSON aller-retour', () {
    const p = Permissions(
      etapesVisibles: {EtapeCode.controle, EtapeCode.fabrication},
      etapesConfirmables: {EtapeCode.controle},
      droits: {Droit.retourArriere},
    );
    expect(Permissions.fromJson(p.toJson()), p);
  });

  test('codes inconnus ignorés (version plus récente)', () {
    final p = Permissions.fromJson('{"voir":["controle","futur"],"droits":["voirPrix","nouveau_droit"]}');
    expect(p.etapesVisibles, {EtapeCode.controle});
    expect(p.droits, {Droit.voirPrix});
  });

  test('confirmer une étape implique la voir', () {
    const p = Permissions(etapesConfirmables: {EtapeCode.achats});
    expect(p.voit(EtapeCode.achats), isTrue);
    expect(p.voit(EtapeCode.controle), isFalse);
  });

  test('admin a tout, y compris les droits futurs', () {
    const p = Permissions(droits: {Droit.admin});
    for (final d in Droit.values) {
      expect(p.a(d), isTrue);
    }
    for (final e in EtapeCode.values) {
      expect(p.confirme(e), isTrue);
    }
  });

  test('union de plusieurs rôles', () {
    final p = ModeleRole.ouvrier.permissionsParDefaut.union(ModeleRole.controle.permissionsParDefaut);
    expect(p.confirme(EtapeCode.fabrication), isTrue);
    expect(p.confirme(EtapeCode.controle), isTrue);
    expect(p.a(Droit.voirPrix), isFalse);
  });

  test('l’ouvrier ne voit ni les prix ni les clients par défaut (§ 7)', () {
    final p = ModeleRole.ouvrier.permissionsParDefaut;
    expect(p.a(Droit.voirPrix), isFalse);
    expect(p.a(Droit.voirClients), isFalse);
    expect(p.a(Droit.parametres), isFalse);
  });

  test('étapes verrouillées : Commande, Fabrication, Contrôle', () {
    expect(EtapeCode.values.where((e) => e.verrouillee), [EtapeCode.commande, EtapeCode.fabrication, EtapeCode.controle]);
  });
}
