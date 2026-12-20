import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/domain/achat_propose.dart';

void main() {
  test('longueur lue dans le brut seulement quand elle est sans ambiguïté', () {
    expect(AchatPropose.longueurDuBrut('L120'), 120);
    expect(AchatPropose.longueurDuBrut('Barre Ø40 L = 85,5'), 85.5);
    expect(AchatPropose.longueurDuBrut('Ø60 × 30'), 30);
    expect(AchatPropose.longueurDuBrut('D60 x 30'), 30);
    expect(AchatPropose.longueurDuBrut('200 × 100 × 20'), isNull, reason: 'plat : pas de règle sûre');
    expect(AchatPropose.longueurDuBrut(null), isNull);
  });

  test('quantité proposée : m = qté × L / 1000 sans chute ; pièce = qté ; kg = rien', () {
    final m = AchatPropose.calculer(quantitePieces: 5, unite: 'm', brut: 'L120')!;
    expect(m.quantite, closeTo(0.6, 1e-9));
    expect(AchatPropose.calculer(quantitePieces: 5, unite: 'piece', brut: null)!.quantite, 5);
    expect(AchatPropose.calculer(quantitePieces: 5, unite: 'kg', brut: 'L120'), isNull);
    expect(AchatPropose.calculer(quantitePieces: 5, unite: 'm', brut: 'Plaque 200 × 100'), isNull);
  });
}
