import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:usiflow/features/production/commun_production.dart';

void main() {
  setUpAll(initializeDateFormatting);

  test('heure seule aujourd’hui, avec la date un autre jour', () {
    final maintenant = DateTime(2027, 1, 1, 2, 11);
    expect(depuisQuand(DateTime(2027, 1, 1, 1, 21), maintenant: maintenant), ltr('01:21'));
    expect(depuisQuand(DateTime(2026, 12, 30, 22, 46), maintenant: maintenant), ltr('30/12 22:46'));
  });
}
