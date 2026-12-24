import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itstock_app/main.dart';

void main() {
  testWidgets('Initial admin code opens setup without loading stock', (
    tester,
  ) async {
    await tester.pumpWidget(const ITStockApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'admin');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Créer mon compte'), findsOneWidget);
    expect(find.text('Tableau de bord'), findsNothing);
  });
}
