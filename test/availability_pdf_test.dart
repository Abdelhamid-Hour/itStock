import 'package:flutter_test/flutter_test.dart';
import 'package:itstock_app/providers/stock_provider.dart';
import 'package:itstock_app/services/availability_pdf.dart';

import 'demo_stock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StockProvider stock;
  setUp(() async {
    stock = StockProvider(service: DemoStockService());
    await stock.loadAll();
  });
  test('PDF available stock, empty report and pagination', () async {
    for (final n in [0, 1, 80]) {
      final items = List.generate(
        n,
        (i) => stock.availableEquipments.single.copyWith(
          reference: 'IT-PC-${i + 1}',
        ),
      );
      final bytes = await availabilityPdf(
        items,
        DateTime(2026, 12, 23, 10, 15),
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      expect(bytes.length, greaterThan(5000));
    }
  });
}
