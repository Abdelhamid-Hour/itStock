import 'package:itstock_app/models/assignment.dart';
import 'package:itstock_app/models/equipment.dart';
import 'package:itstock_app/models/user.dart';
import 'package:itstock_app/services/stock_service.dart';

class DemoStockService extends StockService {
  @override
  Future<List<User>> fetchUsers() async => [];
  @override
  Future<List<Equipment>> fetchEquipments() async => [
    for (int i = 1; i <= 3; i++)
      Equipment(
        id: '$i',
        reference: 'IT-PC-00$i',
        name: 'Ordinateur $i',
        category: 'PC Portable',
        condition: i == 3 ? 'En maintenance' : 'Usagé',
      ),
  ];
  @override
  Future<List<Assignment>> fetchAssignments() async => [
    Assignment(
      id: 'a',
      equipmentId: '2',
      userId: '1',
      startDate: DateTime(2026),
    ),
  ];
}
