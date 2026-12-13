import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/features/phone/accueil_telephone_page.dart';

void main() {
  test('QR de la fiche suiveuse : id d\'affectation lu, autres QR refusés', () {
    expect(affectationDepuisQr('USIFLOW:AFF:0193b2c4-7d1e-7abc-9def-0123456789ab'), '0193b2c4-7d1e-7abc-9def-0123456789ab');
    expect(affectationDepuisQr('  USIFLOW:AFF:abc-1 \n'), 'abc-1');
    expect(affectationDepuisQr('usiflow://appairage?h=192.168.1.10'), isNull);
    expect(affectationDepuisQr('USIFLOW:AFF:'), isNull);
    expect(affectationDepuisQr('https://exemple.com'), isNull);
  });
}
