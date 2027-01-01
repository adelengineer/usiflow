import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/domain/dimension_matiere.dart';

void main() {
  test('relit les dimensions déjà enregistrées et les réécrit pareil', () {
    for (final (texte, forme, cotes, ecrit) in [
      ('Ø50', FormeMatiere.rond, [50.0], 'Ø50'),
      ('ø 12,5 mm', FormeMatiere.rond, [12.5], 'Ø12,5'),
      ('Rond 30', FormeMatiere.rond, [30.0], 'Ø30'),
      ('Rond Ø30', FormeMatiere.rond, [30.0], 'Ø30'),
      ('Plat 40×10', FormeMatiere.plat, [40.0, 10.0], 'Plat 40×10'),
      ('plat 40 x 10', FormeMatiere.plat, [40.0, 10.0], 'Plat 40×10'),
      ('Tube 60×5', FormeMatiere.tube, [60.0, 5.0], 'Tube 60×5'),
      ('Tôle ép. 10', FormeMatiere.tole, [10.0], 'Tôle ép. 10'),
      ('Plaque 20 mm', FormeMatiere.tole, [20.0], 'Tôle ép. 20'),
      ('Hexagone 27', FormeMatiere.hexagone, [27.0], 'Hexagone 27'),
      ('Carré 25', FormeMatiere.carre, [25.0], 'Carré 25'),
      ('Rond (barres)', FormeMatiere.autre, <double>[], 'Rond (barres)'),
      ('Axe Ø20 · AXE-020', FormeMatiere.autre, <double>[], 'Axe Ø20 · AXE-020'),
    ]) {
      final d = DimensionMatiere.lire(texte);
      expect(d.cotes, cotes, reason: texte);
      expect((d.forme, d.libelle), (forme, ecrit), reason: texte);
      expect(d.complete, isTrue, reason: texte);
      expect(DimensionMatiere.lire(d.libelle), d, reason: texte);
    }
  });

  test('section du brut : sans la longueur, rien si elle est ambiguë', () {
    String? s(String b) => DimensionMatiere.duBrut(b)?.libelle;
    expect(s('Ø45 × 320'), 'Ø45');
    expect(s('Rond Ø50 × 120'), 'Ø50');
    expect(s('Plat 130 × 20'), 'Plat 130×20');
    expect(s('Plat 50 × 25 × 300'), 'Plat 50×25');
    expect(s('Tube 40 × 8 × 50'), 'Tube 40×8');
    expect(s('Hexagone 27'), 'Hexagone 27');
    expect(s('Tube Ø40 × 25'), isNull);
    expect(s('Bloc 200 × 150 × 60'), isNull);
    expect(s('L120'), isNull);
    expect(s(''), isNull);
  });

  test('tri par forme puis par taille', () {
    final d = ['Ø100', 'Plat 40×10', 'Ø8', 'Ø20', 'Plat 40×5'].map(DimensionMatiere.lire).toList()..sort((a, b) => a.compareTo(b));
    expect(d.map((x) => x.libelle), ['Ø8', 'Ø20', 'Ø100', 'Plat 40×5', 'Plat 40×10']);
  });
}
