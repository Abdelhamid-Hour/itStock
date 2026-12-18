// ============================================================================
// TICKET 2 (Membre 2) — Inventaire, Recherche, Filtres & Disponibilité déduite
// Rôle : Enum EquipmentStatus (Disponible/Affecté/En maintenance) et badge coloré.
// ============================================================================

import 'package:flutter/material.dart';

/// Derived availability status computed from active assignments and condition.
enum EquipmentStatus { available, assigned, maintenance }

extension EquipmentStatusDisplay on EquipmentStatus {
  String get label {
    switch (this) {
      case EquipmentStatus.available:
        return 'Disponible';
      case EquipmentStatus.assigned:
        return 'Affecté';
      case EquipmentStatus.maintenance:
        return 'En maintenance';
    }
  }

  Color get color {
    switch (this) {
      case EquipmentStatus.available:
        return Colors.green;
      case EquipmentStatus.assigned:
        return Colors.orange;
      case EquipmentStatus.maintenance:
        return Colors.red;
    }
  }
}

/// Compact colored pill badge showing an equipment's derived status.
class StatusBadge extends StatelessWidget {
  final EquipmentStatus status;

  const StatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
