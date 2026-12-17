import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/numerotation.dart';

import '../helpers.dart';

import 'package:usiflow/data/repositories/sequences_repository.dart';
import 'package:usiflow/core/util/horloge.dart';

void main() {
  test('formats du cahier des charges', () {
    expect(Numerotation.serie('CMD', 2026, 123), 'CMD-2026-00123');
    expect(Numerotation.piece('CMD-2026-00123', 2), 'CMD-2026-00123-02');
    expect(Numerotation.serie('BL', 2026, 45), 'BL-2026-00045');
    expect(() => Numerotation.serie('CMD', 2026, 0), throwsArgumentError);
  });

  group('séquences annuelles', () {
    test('incrémentent, repartent à 1 chaque année, jamais réutilisées', () async {
      final db = await baseDeTest();
      final h = HorlogeFixe(DateTime.utc(2026, 12, 31, 23));
      final seq = SequencesRepository(db, horloge: h);
      expect(await seq.prochain('CMD'), 1);
      expect(await seq.prochain('CMD'), 2);
      expect(await seq.prochain('BL'), 1);
      h.valeur = DateTime.utc(2027, 1, 1, 8);
      expect(await seq.prochain('CMD'), 1);
      h.valeur = DateTime.utc(2026, 12, 31, 23);
      expect(await seq.prochain('CMD'), 3);
      await db.close();
    });

    test('après restauration, repart du plus grand (copie hors base)', () async {
      final db = await baseDeTest();
      final seq = SequencesRepository(db, horloge: HorlogeFixe(DateTime.utc(2026, 6, 1)));
      expect(await seq.prochain('BL'), 1);
      // La sauvegarde restaurée connaît 1, mais le BL 45 a déjà été imprimé.
      expect(await seq.prochain('BL', plancher: 45), 46);
      expect(await seq.prochain('BL', plancher: 45), 47);
      await db.close();
    });
  });
}
