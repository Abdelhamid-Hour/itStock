// ============================================================================
// FICHIER PARTAGÉ (Tickets 1, 3, 4, 5) — Tests de validation (PDF Section 8)
// Chaque test est tagué selon le ticket qu'il valide.
// ============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:itstock_app/models/assignment.dart';
import 'package:itstock_app/models/equipment.dart';
import 'package:itstock_app/models/user.dart';
import 'package:itstock_app/providers/stock_provider.dart';
import 'package:itstock_app/services/stock_service.dart';
import 'package:itstock_app/widgets/status_badge.dart';

class _FakeStockService extends StockService {
  final List<User> _users = [
    const User(id: 'U01', name: 'Sara El Amrani'),
    const User(id: 'U02', name: 'Yassine Bennani'),
    const User(id: 'U03', name: 'Amine Tazi'),
    const User(id: 'U04', name: 'Nadia Chraibi'),
  ];

  final List<Equipment> _equipments = [
    const Equipment(
      id: 'E01',
      reference: 'IT-PC-001',
      name: 'ThinkPad T14',
      category: 'PC Portable',
      condition: 'Bon état',
    ),
    const Equipment(
      id: 'E02',
      reference: 'IT-PC-002',
      name: 'Dell Latitude 5540',
      category: 'PC Portable',
      condition: 'Usagé',
    ),
    const Equipment(
      id: 'E03',
      reference: 'IT-MON-001',
      name: 'Dell UltraSharp 27"',
      category: 'Écran',
      condition: 'Bon état',
    ),
    const Equipment(
      id: 'E04',
      reference: 'IT-SRV-001',
      name: 'ProLiant DL380',
      category: 'Serveur',
      condition: 'En maintenance',
    ),
    const Equipment(
      id: 'E05',
      reference: 'IT-IMP-001',
      name: 'HP LaserJet Pro',
      category: 'Imprimante',
      condition: 'Bon état',
    ),
    const Equipment(
      id: 'E06',
      reference: 'IT-NET-001',
      name: 'Switch Cisco 24P',
      category: 'Réseau',
      condition: 'Usagé',
    ),
  ];

  final List<Assignment> _assignments = [
    Assignment(
      id: 'A01',
      equipmentId: 'E01',
      userId: 'U01',
      startDate: DateTime(2026, 12, 1),
    ),
    Assignment(
      id: 'A02',
      equipmentId: 'E03',
      userId: 'U02',
      startDate: DateTime(2026, 11, 10),
      endDate: DateTime(2026, 11, 25),
    ),
  ];

  @override
  Future<List<User>> fetchUsers() async => List.of(_users);

  @override
  Future<User> insertUser(User user) async {
    _users.add(user);
    return user;
  }

  @override
  Future<List<Equipment>> fetchEquipments() async => List.of(_equipments);

  @override
  Future<List<Assignment>> fetchAssignments() async => List.of(_assignments);

  @override
  Future<Equipment> insertEquipment(Equipment equipment) async {
    _equipments.add(equipment);
    return equipment;
  }

  @override
  Future<Equipment> updateEquipment(Equipment equipment) async {
    final index = _equipments.indexWhere((e) => e.id == equipment.id);
    if (index != -1) {
      _equipments[index] = equipment;
    }
    return equipment;
  }

  @override
  Future<void> deleteEquipment(String id) async {
    _equipments.removeWhere((e) => e.id == id);
    _assignments.removeWhere((a) => a.equipmentId == id);
  }

  @override
  Future<Assignment> insertAssignment(Assignment assignment) async {
    _assignments.insert(0, assignment);
    return assignment;
  }

  @override
  Future<Assignment> closeAssignment(String id, DateTime endDate) async {
    final index = _assignments.indexWhere((a) => a.id == id);
    if (index == -1) {
      throw Exception('Affectation introuvable');
    }
    final updated = _assignments[index].copyWith(endDate: endDate);
    _assignments[index] = updated;
    return updated;
  }
}

void main() {
  group('ITStock Section 8 Validation Tests', () {
    late StockProvider provider;

    setUp(() async {
      provider = StockProvider(service: _FakeStockService());
      await provider.loadAll();
    });

    // TICKET 4 (Membre 4) — Unicité de référence lors de l'ajout et la modification
    test('1. Duplicate reference is rejected on add and update', () async {
      expect(
        () => provider.addEquipment(
          reference: 'it-pc-001',
          name: 'Doublon PC',
          category: 'PC Portable',
          condition: 'Bon état',
        ),
        throwsException,
      );

      final secondItem = provider.getEquipmentById('E02')!;
      expect(
        () => provider.updateEquipment(
          secondItem.copyWith(reference: 'IT-PC-001'),
        ),
        throwsException,
      );
    });

    // TICKET 5 (Membre 5) — Une seule affectation active par équipement
    test('2. Already-assigned equipment cannot be assigned again', () async {
      final assignedEquipment = provider.getEquipmentById('E01')!;
      expect(
        provider.getStatus(assignedEquipment),
        EquipmentStatus.assigned,
      );

      expect(
        () => provider.assignEquipment(equipmentId: 'E01', userId: 'U02'),
        throwsException,
      );
    });

    // TICKET 5 (Membre 5) — Blocage de l'affectation si en maintenance
    test('3. Equipment in maintenance cannot be assigned', () async {
      final maintenanceEquipment = provider.getEquipmentById('E04')!;
      expect(
        provider.getStatus(maintenanceEquipment),
        EquipmentStatus.maintenance,
      );

      expect(
        () => provider.assignEquipment(equipmentId: 'E04', userId: 'U01'),
        throwsException,
      );
    });

    // TICKET 5 (Membre 5) — La restitution ferme l'affectation active
    test(
      '4. Return closes active assignment and restores availability unless in maintenance',
      () async {
        final active = provider.getActiveAssignment('E01')!;
        expect(active.isActive, isTrue);

        await provider.returnEquipment(active.id);

        final returnedEquipment = provider.getEquipmentById('E01')!;
        expect(provider.getActiveAssignment('E01'), isNull);
        expect(
          provider.getStatus(returnedEquipment),
          EquipmentStatus.available,
        );
        expect(
          provider.closedAssignments.any(
            (a) => a.id == active.id && a.endDate != null,
          ),
          isTrue,
        );

        // If an assigned item is moved to maintenance then returned, it stays in maintenance.
        await provider.assignEquipment(equipmentId: 'E02', userId: 'U03');
        final item2 = provider.getEquipmentById('E02')!;
        await provider.updateEquipment(
          item2.copyWith(condition: 'En maintenance'),
        );
        final active2 = provider.getActiveAssignment('E02')!;
        await provider.returnEquipment(active2.id);

        expect(
          provider.getStatus(provider.getEquipmentById('E02')!),
          EquipmentStatus.maintenance,
        );
      },
    );

    // TICKET 1 (Membre 1) — Cohérence des compteurs du tableau de bord
    test('5. Counters always match inventory across end-to-end scenario', () async {
      void assertCountersMatch() {
        expect(
          provider.availableCount +
              provider.assignedCount +
              provider.maintenanceCount,
          provider.totalCount,
        );
        expect(provider.totalCount, provider.equipments.length);
      }

      assertCountersMatch();
      final initialTotal = provider.totalCount;

      // Add a new PC
      await provider.addEquipment(
        reference: 'IT-PC-099',
        name: 'Lenovo ThinkBook',
        category: 'PC Portable',
        condition: 'Bon état',
      );
      expect(provider.totalCount, initialTotal + 1);
      assertCountersMatch();

      final added = provider.equipments.firstWhere(
        (e) => e.reference == 'IT-PC-099',
      );
      expect(provider.getStatus(added), EquipmentStatus.available);

      // Assign the new PC
      await provider.assignEquipment(equipmentId: added.id, userId: 'U04');
      expect(provider.getStatus(added), EquipmentStatus.assigned);
      assertCountersMatch();

      // Return the new PC
      final active = provider.getActiveAssignment(added.id)!;
      await provider.returnEquipment(active.id);
      expect(provider.getStatus(added), EquipmentStatus.available);
      assertCountersMatch();

      // Delete the new PC
      await provider.deleteEquipment(added.id);
      expect(provider.totalCount, initialTotal);
      assertCountersMatch();
    });

    // TICKET 3 (Membre 3) — Suppression bloquée si affecté, autorisée si disponible
    test(
      '6. Deleting an actively assigned equipment is refused; available succeeds',
      () async {
        expect(
          () => provider.deleteEquipment('E01'),
          throwsException,
        );

        await provider.deleteEquipment('E05');
        expect(provider.getEquipmentById('E05'), isNull);
      },
    );

    // TICKET 1 (Membre 1) — Ajout d'un utilisateur fictif (nom unique et non vide)
    test('7. Adding a fictional user succeeds and rejects empty or duplicate', () async {
      final initialCount = provider.users.length;
      final created = await provider.addUser('Karim Mansouri');
      expect(created.name, 'Karim Mansouri');
      expect(provider.users.length, initialCount + 1);

      expect(() => provider.addUser('  '), throwsException);
      expect(() => provider.addUser('karim mansouri'), throwsException);
    });
  });
}
