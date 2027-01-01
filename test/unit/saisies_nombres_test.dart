import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/features/commun/saisie_nombres.dart';

void main() {
  test('nombres : espaces, virgule, chiffres arabes ; jamais infini', () {
    expect(lireNombre('25 000'), 25000);
    expect(lireNombre('25\u202F000,50'), 25000.5);
    expect(lireNombre('٣٥٫٥'), 35.5);
    expect(lireNombre('1e999'), isNull);
    expect(lireNombre(''), isNull);
    expect(lireNombre(null), isNull);
    expect(lireEntier(' ١٢ '), 12);
    expect(lireEntier('1,5'), isNull);
  });

  test('clavier arabe : les chiffres sont gardés, la quantité est limitée à 7 chiffres', () {
    TextEditingValue saisir(List<TextInputFormatter> f, String t) =>
        f.fold(TextEditingValue(text: t), (v, x) => x.formatEditUpdate(TextEditingValue.empty, v));
    expect(saisir(saisieEntier, '٣٥').text, '35');
    expect(saisir(saisieEntier, '999999999999').text, '9999999');
    expect(saisir(saisieNombre, '١٢٫٥').text, '12,5');
    expect(saisir(saisieNombre, '12 400').text, '12400');
  });
}
