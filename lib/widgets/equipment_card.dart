// ============================================================================
// TICKET 2 (Membre 2) — Inventaire, Recherche, Filtres & Disponibilité déduite
// Rôle : Carte réutilisable affichant un équipement et son statut dans l'inventaire.
// ============================================================================

import 'package:flutter/material.dart';

import '../models/equipment.dart';
import 'status_badge.dart';

/// Reusable list card summarizing an equipment item and its current status.
class EquipmentCard extends StatelessWidget {
  final Equipment equipment;
  final EquipmentStatus status;
  final String? assignedUserName;
  final VoidCallback onTap;

  const EquipmentCard({
    super.key,
    required this.equipment,
    required this.status,
    this.assignedUserName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor(status).withValues(alpha: 0.14),
          child: Icon(Icons.computer, color: statusColor(status)),
        ),
        title: Text(
          equipment.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              '${equipment.reference} • ${equipment.category} • ${equipment.condition}',
            ),
            if (assignedUserName != null) ...[
              const SizedBox(height: 2),
              Text(
                'Affecté à : $assignedUserName',
                style: TextStyle(
                  color: Colors.orange.shade800,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        trailing: StatusBadge(status: status),
        onTap: onTap,
      ),
    );
  }
}
