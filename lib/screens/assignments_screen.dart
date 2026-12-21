// ============================================================================
// TICKET 5 (Membre 5) — Affectations, Restitutions & Règles d'intégrité
// Rôle : Écran des affectations (nouvelle affectation, actives, restitution, historique).
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/assignment.dart';
import '../models/equipment.dart';
import '../models/user.dart';
import '../providers/stock_provider.dart';

/// Assignments screen to create new equipment loans and record returns.
class AssignmentsScreen extends StatefulWidget {
  final Widget? drawer;

  const AssignmentsScreen({super.key, this.drawer});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  // 1. STATE
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _selectedEquipmentId;
  String? _selectedUserId;
  bool _isSubmitting = false;

  // 2. ACTIONS
  Future<void> _refresh() async {
    await context.read<StockProvider>().loadAll();
  }

  Future<void> _assign(String? equipmentId, String? userId) async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (equipmentId == null || userId == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await context.read<StockProvider>().assignEquipment(
        equipmentId: equipmentId,
        userId: userId,
      );
      if (!mounted) return;
      setState(() {
        _selectedEquipmentId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Équipement affecté')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _returnEquipment(String assignmentId) async {
    try {
      await context.read<StockProvider>().returnEquipment(assignmentId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restitution enregistrée')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showAddUserDialog() async {
    final dialogFormKey = GlobalKey<FormState>();
    String enteredName = '';

    final confirmedName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nouvel utilisateur fictif'),
          content: Form(
            key: dialogFormKey,
            child: TextFormField(
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nom complet',
                hintText: 'Ex: Karim Mansouri',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Veuillez saisir un nom';
                }
                return null;
              },
              onChanged: (v) => enteredName = v,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (dialogFormKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, enteredName.trim());
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        );
      },
    );

    if (confirmedName == null || !mounted) return;

    try {
      final created = await context.read<StockProvider>().addUser(confirmedName);
      if (!mounted) return;
      setState(() {
        _selectedUserId = created.id;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Utilisateur ajouté')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  // 3. UI BUILD
  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockProvider>();

    return Scaffold(
      drawer: widget.drawer,
      appBar: AppBar(
        title: const Text('Affectations'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
            onPressed: stock.isLoading ? null : _refresh,
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(stock)),
    );
  }

  Widget _buildBody(StockProvider stock) {
    if (stock.isLoading && stock.equipments.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (stock.error != null && stock.equipments.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(stock.error!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _refresh,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final available = stock.availableEquipments;
    final users = stock.users;
    final active = stock.activeAssignments;
    final closed = stock.closedAssignments;

    final effectiveEquipmentId = available.any((e) => e.id == _selectedEquipmentId)
        ? _selectedEquipmentId
        : (available.isNotEmpty ? available.first.id : null);

    final effectiveUserId = users.any((u) => u.id == _selectedUserId)
        ? _selectedUserId
        : (users.isNotEmpty ? users.first.id : null);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAssignFormCard(
            available: available,
            users: users,
            effectiveEquipmentId: effectiveEquipmentId,
            effectiveUserId: effectiveUserId,
          ),
          const SizedBox(height: 20),
          Text(
            'Affectations actives (${active.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (active.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Aucune affectation active'),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: active.length,
              itemBuilder: (context, index) =>
                  _buildActiveTile(stock, active[index]),
            ),
          const SizedBox(height: 20),
          Text(
            'Historique des restitutions (${closed.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (closed.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Aucun historique de restitution'),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: closed.length,
              itemBuilder: (context, index) =>
                  _buildClosedTile(stock, closed[index]),
            ),
        ],
      ),
    );
  }

  Widget _buildAssignFormCard({
    required List<Equipment> available,
    required List<User> users,
    required String? effectiveEquipmentId,
    required String? effectiveUserId,
  }) {
    final canAssign = available.isNotEmpty && users.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Nouvelle affectation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ajouter un utilisateur fictif',
                    icon: const Icon(Icons.person_add),
                    onPressed: _showAddUserDialog,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!canAssign)
                Text(
                  users.isEmpty
                      ? 'Aucun utilisateur disponible. Ajoutez-en un avec +.'
                      : 'Aucun équipement disponible à affecter actuellement.',
                )
              else ...[
                DropdownButtonFormField<String>(
                  key: ValueKey('eq-${available.length}-$effectiveEquipmentId'),
                  initialValue: effectiveEquipmentId,
                  decoration: const InputDecoration(
                    labelText: 'Équipement disponible',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: available
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.id,
                          child: Text('${e.reference} — ${e.name}'),
                        ),
                      )
                      .toList(),
                  validator: (v) =>
                      v == null ? 'Sélectionnez un équipement' : null,
                  onChanged: (value) {
                    setState(() {
                      _selectedEquipmentId = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('user-${users.length}-$effectiveUserId'),
                  initialValue: effectiveUserId,
                  decoration: const InputDecoration(
                    labelText: 'Utilisateur fictif',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: users
                      .map(
                        (u) => DropdownMenuItem(
                          value: u.id,
                          child: Text(u.name),
                        ),
                      )
                      .toList(),
                  validator: (v) =>
                      v == null ? 'Sélectionnez un utilisateur' : null,
                  onChanged: (value) {
                    setState(() {
                      _selectedUserId = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _isSubmitting
                      ? null
                      : () => _assign(effectiveEquipmentId, effectiveUserId),
                  icon: const Icon(Icons.assignment_turned_in),
                  label: const Text('Affecter'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTile(StockProvider stock, Assignment assignment) {
    final equipment = stock.getEquipmentById(assignment.equipmentId);
    final user = stock.getUserById(assignment.userId);

    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.laptop_mac)),
        title: Text(
          equipment == null
              ? assignment.equipmentId
              : '${equipment.name} (${equipment.reference})',
        ),
        subtitle: Text(
          '${user?.name ?? assignment.userId} • Depuis le ${_formatDate(assignment.startDate)}',
        ),
        trailing: TextButton(
          onPressed: () => _returnEquipment(assignment.id),
          child: const Text('Restituer'),
        ),
      ),
    );
  }

  Widget _buildClosedTile(StockProvider stock, Assignment assignment) {
    final equipment = stock.getEquipmentById(assignment.equipmentId);
    final user = stock.getUserById(assignment.userId);
    final endText = assignment.endDate == null
        ? '-'
        : _formatDate(assignment.endDate!);

    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.history)),
        title: Text(
          equipment == null
              ? assignment.equipmentId
              : '${equipment.name} (${equipment.reference})',
        ),
        subtitle: Text(
          '${user?.name ?? assignment.userId} • ${_formatDate(assignment.startDate)} → $endText',
        ),
      ),
    );
  }
}
