import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itstock_app/providers/stock_provider.dart';
import 'package:itstock_app/services/stock_assistant.dart';
import 'package:itstock_app/screens/assistant_screen.dart';
import 'package:provider/provider.dart';

import 'demo_stock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StockProvider stock;
  setUp(() async {
    stock = StockProvider(service: DemoStockService());
    await stock.loadAll();
  });
  test('Assistant filters availability, categories and references', () {
    String ask(String q) => StockQuery.parse(q).answer(stock);
    expect(ask('Quels PC sont disponibles ?'), contains('IT-PC-001'));
    expect(ask('PC disponibles'), isNot(contains('IT-PC-002')));
    expect(ask('PC disponibles'), isNot(contains('IT-PC-003')));
    expect(ask('En maintenance'), contains('IT-PC-003'));
    expect(ask('Affectés'), contains('IT-PC-002'));
    expect(ask('IT-PC-002'), contains('Affecté'));
    expect(ask('Bilan du stock'), contains('3 au total'));
  });
  testWidgets('Assistant opens report with only available equipment', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: stock,
        child: const MaterialApp(home: AssistantScreen()),
      ),
    );
    await tester.tap(find.text('PC disponibles'));
    await tester.pumpAndSettle();
    expect(find.textContaining('IT-PC-001'), findsOneWidget);
    await tester.tap(find.byTooltip('Disponibilités PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Ordinateur 1'), findsOneWidget);
    expect(find.text('Ordinateur 2'), findsNothing);
    expect(find.text('Ordinateur 3'), findsNothing);
  });
}
