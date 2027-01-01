import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/domain/acces.dart';
import 'package:usiflow/domain/etapes.dart';
import 'package:usiflow/domain/permissions.dart';

/// Cas d'Adel (01/01/2027) : tous les rôles cochés pour une personne, Responsable compris.
void main() {
  test('cumuler Responsable et les autres rôles n’enlève aucun écran du téléphone', () {
    final tous = Permissions(
      etapesVisibles: EtapeCode.values.toSet(),
      etapesConfirmables: EtapeCode.values.toSet(),
      droits: Droit.values.toSet(),
    );
    final sansAdmin = Permissions(
      etapesVisibles: EtapeCode.values.toSet(),
      etapesConfirmables: EtapeCode.values.toSet(),
      droits: Droit.values.toSet()..remove(Droit.admin),
    );
    final cumul = AccesPersonne.vide.ecransTelephone(tous);
    expect(cumul.keys, containsAll(AccesPersonne.vide.ecransTelephone(sansAdmin).keys));
    expect(cumul.keys, unorderedEquals(EcranTelephone.values.where((e) => !e.avecPrix)));
  });
}
