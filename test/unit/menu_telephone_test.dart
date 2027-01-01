import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/domain/acces.dart';
import 'package:usiflow/features/phone/accueil_telephone_page.dart';

void main() {
  const m = Niveau.modifier, v = Niveau.voir;
  List<EcranTelephone?> menu(Map<EcranTelephone, Niveau> e, {bool machine = false, bool role = false, bool travail = false}) =>
      menuTelephone(ecrans: e, machine: machine, roleOuvrier: role, aDuTravail: travail);

  test('chacun commence par son métier ; « Mon travail » (null) pour qui travaille sur une machine', () {
    const chef = {EcranTelephone.suivi: v, EcranTelephone.affectation: m, EcranTelephone.commandes: m};
    const ing = {EcranTelephone.preparation: m, EcranTelephone.archive: v};
    // Responsable ou ingénieur à qui on a coché aussi « Ouvrier », sans machine : pas de « Pièce suivante ».
    expect(menu(chef, role: true), isNot(contains(null)));
    expect(menu(ing, role: true).first, EcranTelephone.preparation);
    expect(menu(ing, role: true), isNot(contains(null)));
    // Le responsable qui tient aussi une machine : d'abord l'atelier, puis son travail, jamais sous « Plus ».
    expect(menu(chef, role: true, machine: true).take(2), [EcranTelephone.suivi, null]);
    // Une pièce affectée à quelqu'un sans machine : elle doit se voir.
    expect(menu(ing, travail: true).take(2), [EcranTelephone.preparation, null]);
    // L'ouvrier, même avec le contrôle en plus, commence par son travail.
    expect(menu(const {}, role: true), [null]);
    expect(menu(const {EcranTelephone.controle: m}, role: true, machine: true), [null, EcranTelephone.controle]);
    expect(menu(const {}), isEmpty);
  });
}
