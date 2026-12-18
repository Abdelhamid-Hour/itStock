// ============================================================================
// TICKET 1 (Membre 1) — App Shell, Configuration, Utilisateurs & Tableau de bord
// Rôle : Écran Tableau de bord affichant les 4 compteurs et le résumé par catégorie.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/equipment.dart';
import '../providers/stock_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';
import 'equipment_form_screen.dart';

/// Dashboard screen showing real-time equipment availability and category totals.
class DashboardScreen extends StatelessWidget {
  final Widget? drawer;

  const DashboardScreen({super.key, this.drawer});

  // 2. ACTIONS
  Future<void> _refresh(BuildContext context) async {
    await context.read<StockProvider>().loadAll();
  }

  void _openAddForm(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EquipmentFormScreen()),
    );
  }

  // 3. UI BUILD
  @override
  Widget build(BuildContext context) {
    // 1. STATE
    final stock = context.watch<StockProvider>();

    return Scaffold(
      drawer: drawer,
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/itstock_logo.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Tableau de bord'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
            onPressed: stock.isLoading ? null : () => _refresh(context),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, stock)),
    );
  }

  Widget _buildBody(BuildContext context, StockProvider stock) {
    if (stock.isLoading && stock.equipments.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (stock.error != null && stock.equipments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(stock.error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => _refresh(context),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (stock.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                color: Colors.red.shade50,
                child: ListTile(
                  leading: const Icon(Icons.error_outline, color: Colors.red),
                  title: Text(stock.error!),
                  trailing: TextButton(
                    onPressed: () => _refresh(context),
                    child: const Text('Réessayer'),
                  ),
                ),
              ),
            ),
          const Text(
            'Disponibilité du matériel',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.55,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              StatCard(
                icon: Icons.inventory_2,
                label: 'Total',
                count: stock.totalCount,
                color: Colors.indigo,
              ),
              StatCard(
                icon: Icons.check_circle,
                label: 'Disponibles',
                count: stock.availableCount,
                color: Colors.green,
              ),
              StatCard(
                icon: Icons.assignment_ind,
                label: 'Affectés',
                count: stock.assignedCount,
                color: Colors.orange,
              ),
              StatCard(
                icon: Icons.build_circle,
                label: 'En maintenance',
                count: stock.maintenanceCount,
                color: Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _openAddForm(context),
            icon: const Icon(Icons.add),
            label: const Text('Ajouter un équipement'),
          ),
          const SizedBox(height: 20),
          const Text(
            'Résumé par catégorie',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...Equipment.categories.map((category) {
            final items = stock.equipments
                .where((e) => e.category == category)
                .toList();
            final available = items
                .where((e) => stock.getStatus(e) == EquipmentStatus.available)
                .length;
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.devices)),
                title: Text(category),
                subtitle: Text('$available disponible(s) sur ${items.length}'),
                trailing: Text(
                  '${items.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
