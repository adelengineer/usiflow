import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/montant_lettres.dart';

void main() {
  test('nombres en lettres (orthographe traditionnelle)', () {
    final cas = {
      0: 'zéro',
      1: 'un',
      16: 'seize',
      17: 'dix-sept',
      21: 'vingt et un',
      22: 'vingt-deux',
      71: 'soixante et onze',
      72: 'soixante-douze',
      80: 'quatre-vingts',
      81: 'quatre-vingt-un',
      91: 'quatre-vingt-onze',
      99: 'quatre-vingt-dix-neuf',
      100: 'cent',
      101: 'cent un',
      200: 'deux cents',
      201: 'deux cent un',
      280: 'deux cent quatre-vingts',
      1000: 'mille',
      1001: 'mille un',
      2000: 'deux mille',
      80000: 'quatre-vingt mille',
      200000: 'deux cent mille',
      1000000: 'un million',
      2500000: 'deux millions cinq cent mille',
      1000000000: 'un milliard',
      123456: 'cent vingt-trois mille quatre cent cinquante-six',
    };
    cas.forEach((n, t) => expect(MontantLettres.entier(n), t, reason: '$n'));
  });

  test('montant en dinars et centimes', () {
    expect(MontantLettres.dinars(1), 'un dinar algérien');
    expect(MontantLettres.dinars(95200), 'quatre-vingt-quinze mille deux cents dinars algériens');
    expect(MontantLettres.dinars(1190.5), 'mille cent quatre-vingt-dix dinars algériens et cinquante centimes');
  });
}
