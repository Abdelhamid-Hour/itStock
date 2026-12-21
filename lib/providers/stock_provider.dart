// ============================================================================
// FICHIER PARTAGÉ (Tickets 1 à 5) — État partagé (Provider) & Règles métier
// Chaque section ci-dessous correspond au ticket d'un membre précis.
// ============================================================================

import 'package:flutter/foundation.dart';

import '../models/assignment.dart';
import '../models/equipment.dart';
import '../models/user.dart';
import '../services/stock_service.dart';
import '../widgets/status_badge.dart';

/// Central shared state holding inventory, assignments, and all business rules.
class StockProvider extends ChangeNotifier {
  // ==================== TICKET 1 (Membre 1) — État global, Chargement, Utilisateurs & Compteurs ====================
  final StockService _service;

  List<User> _users = [];
  List<Equipment> _equipments = [];
  List<Assignment> _assignments = [];
  bool isLoading = false;
  String? error;

  StockProvider({StockService? service})
    : _service = service ?? StockService();

  List<User> get users => List.unmodifiable(_users);

  int get totalCount => _equipments.length;

  int get availableCount => _equipments
      .where((e) => getStatus(e) == EquipmentStatus.available)
      .length;

  int get assignedCount => _equipments
      .where((e) => getStatus(e) == EquipmentStatus.assigned)
      .length;

  int get maintenanceCount => _equipments
      .where((e) => getStatus(e) == EquipmentStatus.maintenance)
      .length;

  User? getUserById(String userId) {
    for (final user in _users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  Future<User> addUser(String name) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw Exception('Le nom est obligatoire.');
    }
    final exists = _users.any(
      (u) => u.name.trim().toLowerCase() == cleanName.toLowerCase(),
    );
    if (exists) {
      throw Exception('Cet utilisateur existe déjà.');
    }

    final user = User(
      id: 'U${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
    );
    final created = await _service.insertUser(user);
    _users = [..._users, created];
    notifyListeners();
    return created;
  }

  Future<void> loadAll() async {
    if (isLoading) return;
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _users = await _service.fetchUsers();
      _equipments = await _service.fetchEquipments();
      _assignments = await _service.fetchAssignments();
    } catch (e) {
      error =
          'Impossible de charger les données (${e.toString().replaceFirst('Exception: ', '')})';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ==================== TICKET 2 (Membre 2) — Inventaire & Disponibilité déduite ====================
  List<Equipment> get equipments => List.unmodifiable(_equipments);

  List<Equipment> get availableEquipments => List.unmodifiable(
    _equipments.where((e) => getStatus(e) == EquipmentStatus.available),
  );

  /// Derives availability from condition and active assignments (PDF Section 6).
  EquipmentStatus getStatus(Equipment equipment) {
    if (equipment.isInMaintenance) {
      return EquipmentStatus.maintenance;
    }
    if (getActiveAssignment(equipment.id) != null) {
      return EquipmentStatus.assigned;
    }
    return EquipmentStatus.available;
  }

  // ==================== TICKET 3 (Membre 3) — Détail & Suppression sécurisée ====================
  Equipment? getEquipmentById(String equipmentId) {
    for (final equipment in _equipments) {
      if (equipment.id == equipmentId) return equipment;
    }
    return null;
  }

  Future<void> deleteEquipment(String id) async {
    if (getActiveAssignment(id) != null) {
      throw Exception(
        'Impossible de supprimer un équipement actuellement affecté.',
      );
    }

    await _service.deleteEquipment(id);

    _equipments = _equipments.where((e) => e.id != id).toList();
    _assignments = _assignments.where((a) => a.equipmentId != id).toList();
    notifyListeners();
  }

  // ==================== TICKET 4 (Membre 4) — Ajout, Modification & Unicité Référence ====================
  bool referenceExists(String reference, {String? excludeId}) {
    final normalized = reference.trim().toLowerCase();
    return _equipments.any(
      (e) =>
          e.id != excludeId &&
          e.reference.trim().toLowerCase() == normalized,
    );
  }

  Future<void> addEquipment({
    required String reference,
    required String name,
    required String category,
    required String condition,
  }) async {
    final cleanRef = reference.trim();
    final cleanName = name.trim();
    if (referenceExists(cleanRef)) {
      throw Exception('Référence déjà utilisée.');
    }

    final item = Equipment(
      id: 'E${DateTime.now().microsecondsSinceEpoch}',
      reference: cleanRef,
      name: cleanName,
      category: category,
      condition: condition,
    );

    final created = await _service.insertEquipment(item);
    _equipments = [..._equipments, created];
    notifyListeners();
  }

  Future<void> updateEquipment(Equipment updated) async {
    final cleanRef = updated.reference.trim();
    final cleanName = updated.name.trim();
    if (referenceExists(cleanRef, excludeId: updated.id)) {
      throw Exception('Référence déjà utilisée.');
    }

    final cleanUpdated = updated.copyWith(
      reference: cleanRef,
      name: cleanName,
    );

    final saved = await _service.updateEquipment(cleanUpdated);

    _equipments = _equipments
        .map((e) => e.id == saved.id ? saved : e)
        .toList();
    notifyListeners();
  }

  // ==================== TICKET 5 (Membre 5) — Affectations, Restitutions & Intégrité ====================
  List<Assignment> get assignments => List.unmodifiable(_assignments);

  List<Assignment> get activeAssignments =>
      List.unmodifiable(_assignments.where((a) => a.isActive));

  List<Assignment> get closedAssignments =>
      List.unmodifiable(_assignments.where((a) => !a.isActive));

  Assignment? getActiveAssignment(String equipmentId) {
    for (final assignment in _assignments) {
      if (assignment.equipmentId == equipmentId && assignment.isActive) {
        return assignment;
      }
    }
    return null;
  }

  Future<void> assignEquipment({
    required String equipmentId,
    required String userId,
  }) async {
    final equipment = getEquipmentById(equipmentId);
    if (equipment == null) {
      throw Exception('Équipement introuvable.');
    }

    final status = getStatus(equipment);
    if (status == EquipmentStatus.maintenance) {
      throw Exception(
        'Un équipement en maintenance ne peut pas être affecté.',
      );
    }
    if (status == EquipmentStatus.assigned) {
      throw Exception('Cet équipement est déjà affecté.');
    }

    final assignment = Assignment(
      id: 'A${DateTime.now().microsecondsSinceEpoch}',
      equipmentId: equipmentId,
      userId: userId,
      startDate: DateTime.now(),
    );

    final saved = await _service.insertAssignment(assignment);

    _assignments = [saved, ..._assignments];
    notifyListeners();
  }

  Future<void> returnEquipment(String assignmentId) async {
    final index = _assignments.indexWhere((a) => a.id == assignmentId);
    if (index == -1) {
      throw Exception('Affectation introuvable.');
    }

    final existing = _assignments[index];
    if (!existing.isActive) {
      throw Exception('Cette affectation est déjà clôturée.');
    }

    final now = DateTime.now();
    final updated = await _service.closeAssignment(assignmentId, now);

    _assignments = [
      for (int i = 0; i < _assignments.length; i++)
        if (i == index) updated else _assignments[i],
    ];
    notifyListeners();
  }
}
