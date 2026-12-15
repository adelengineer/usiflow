import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usiflow/features/commun/widgets.dart';

void main() {
  testWidgets('colonnes côte à côte : boutons ◀ ▶ et molette de la souris font défiler', (tester) async {
    tester.view.physicalSize = const Size(1000, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DefilementHorizontal(
            children: [for (var i = 0; i < 30; i++) SizedBox(width: 260, child: Center(child: Text('Machine $i')))],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Machine 29'), findsNothing);
    double offset() => tester.widget<ListView>(find.byKey(const Key('defilement-horizontal'))).controller!.offset;

    // Boutons ◀ ▶ en haut, au-dessus des colonnes (jamais sur les cartes du bas).
    expect(
      tester.getBottomLeft(find.byKey(const Key('defiler-suivant'))).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byKey(const Key('defilement-horizontal'))).dy),
    );
    await tester.tap(find.byKey(const Key('defiler-suivant')));
    await tester.pumpAndSettle();
    expect(offset(), greaterThan(700));

    // Molette verticale (souris) → défilement horizontal.
    final avant = offset();
    final souris = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(souris.hover(const Offset(500, 300)));
    await tester.sendEventToBinding(souris.scroll(const Offset(0, 400)));
    await tester.pumpAndSettle();
    expect(offset(), greaterThan(avant + 300));

    await tester.tap(find.byKey(const Key('defiler-precedent')));
    await tester.pumpAndSettle();
    expect(offset(), lessThan(avant + 300));
  });
}
