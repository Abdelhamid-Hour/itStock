// ============================================================================
// TICKET 3 (Membre 3) — Détail d'un équipement & Suppression sécurisée
// Rôle : Écran Détail d'un équipement (métadonnées, affectation active, actions).
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/equipment.dart';
import '../providers/stock_provider.dart';
import '../widgets/status_badge.dart';
import 'equipment_form_screen.dart';

/// Detail screen displaying equipment metadata, current assignment, and actions.
class EquipmentDetailScreen extends StatelessWidget {
  final String equipmentId;

  const EquipmentDetailScreen({
    super.key,
    required this.equipmentId,
  });

  // 2. ACTIONS
  void _openEditForm(BuildContext context, Equipment equipment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EquipmentFormScreen(equipment: equipment),
      ),
    );
  }

  Future<void> _showAssignDialog(
    BuildContext context,
    StockProvider stock,
    Equipment equipment,
  ) async {
    if (stock.users.isEmpty) {
      _showMessage(context, 'Aucun utilisateur disponible');
      return;
    }

    String selectedUserId = stock.users.first.id;
    final confirmedUserId = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Affecter l\'équipement'),
              content: DropdownButtonFormField<String>(
                initialValue: selectedUserId,
                decoration: const InputDecoration(
                  labelText: 'Utilisateur fictif',
                  border: OutlineInputBorder(),
                ),
                items: stock.users
                    .map(
                      (u) => DropdownMenuItem(
                        value: u.id,
                        child: Text(u.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() {
                      selectedUserId = value;
                    });
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Annuler'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, selectedUserId),
                  child: const Text('Affecter'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmedUserId == null || !context.mounted) return;

    try {
      await context.read<StockProvider>().assignEquipment(
        equipmentId: equipment.id,
        userId: confirmedUserId,
      );
      if (context.mounted) {
        _showMessage(context, 'Équipement affecté');
      }
    } catch (e) {
      if (context.mounted) {
        _showMessage(context, _cleanError(e));
      }
    }
  }

  Future<void> _handleReturn(BuildContext context, String assignmentId) async {
    try {
      await context.read<StockProvider>().returnEquipment(assignmentId);
      if (context.mounted) {
        _showMessage(context, 'Restitution enregistrée');
      }
    } catch (e) {
      if (context.mounted) {
        _showMessage(context, _cleanError(e));
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, Equipment equipment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer l\'équipement'),
          content: Text(
            'Voulez-vous supprimer ${equipment.name} (${equipment.reference}) ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<StockProvider>().deleteEquipment(equipment.id);
      if (context.mounted) {
        Navigator.pop(context);
        _showMessage(context, 'Équipement supprimé');
      }
    } catch (e) {
      if (context.mounted) {
        _showMessage(context, _cleanError(e));
      }
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  // 3. UI BUILD
  @override
  Widget build(BuildContext context) {
    // 1. STATE
    final stock = context.watch<StockProvider>();
    final equipment = stock.getEquipmentById(equipmentId);

    if (equipment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail équipement')),
        body: const Center(child: Text('Équipement introuvable')),
      );
    }

    final status = stock.getStatus(equipment);
    final activeAssignment = stock.getActiveAssignment(equipment.id);
    final assignedUser = activeAssignment == null
        ? null
        : stock.getUserById(activeAssignment.userId);

    return Scaffold(
      appBar: AppBar(
        title: Text(equipment.reference),
        actions: [
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit),
            onPressed: () => _openEditForm(context, equipment),
          ),
          IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, equipment),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            equipment.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        StatusBadge(status: status),
                      ],
                    ),
                    const Divider(height: 24),
                    _infoRow('Référence', equipment.reference),
                    _infoRow('Catégorie', equipment.category),
                    _infoRow('État', equipment.condition),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Affectation actuelle',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (activeAssignment == null)
                      const Text('Aucune affectation active')
                    else ...[
                      _infoRow(
                        'Utilisateur',
                        assignedUser?.name ?? activeAssignment.userId,
                      ),
                      _infoRow(
                        'Date de début',
                        _formatDate(activeAssignment.startDate),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (status == EquipmentStatus.available)
              FilledButton.icon(
                onPressed: () => _showAssignDialog(context, stock, equipment),
                icon: const Icon(Icons.person_add),
                label: const Text('Affecter'),
              ),
            if (status == EquipmentStatus.assigned && activeAssignment != null)
              FilledButton.icon(
                onPressed: () => _handleReturn(context, activeAssignment.id),
                icon: const Icon(Icons.assignment_return),
                label: const Text('Enregistrer la restitution'),
              ),
            if (status == EquipmentStatus.maintenance)
              Card(
                color: Colors.red.shade50,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.build_circle, color: Colors.red),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Équipement en maintenance : affectation impossible.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _openEditForm(context, equipment),
              icon: const Icon(Icons.edit),
              label: const Text('Modifier'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => _confirmDelete(context, equipment),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Supprimer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
