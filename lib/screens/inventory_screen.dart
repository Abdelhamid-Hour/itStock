// ============================================================================
// TICKET 2 (Membre 2) — Inventaire, Recherche, Filtres & Disponibilité déduite
// Rôle : Écran Inventaire avec recherche, filtres ChoiceChip et ListView.builder.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/equipment.dart';
import '../providers/stock_provider.dart';
import '../widgets/equipment_card.dart';
import '../widgets/status_badge.dart';
import 'equipment_detail_screen.dart';
import 'equipment_form_screen.dart';

/// Inventory screen with live search, category/status filters, and item list.
class InventoryScreen extends StatefulWidget {
  final Widget? drawer;

  const InventoryScreen({super.key, this.drawer});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  // 1. STATE
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  EquipmentStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // 2. ACTIONS
  Future<void> _refresh() async {
    await context.read<StockProvider>().loadAll();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim().toLowerCase();
    });
  }

  void _selectCategory(String? category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  void _selectStatus(EquipmentStatus? status) {
    setState(() {
      _selectedStatus = status;
    });
  }

  void _openDetail(Equipment equipment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EquipmentDetailScreen(equipmentId: equipment.id),
      ),
    );
  }

  void _openAddForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EquipmentFormScreen()),
    );
  }

  List<Equipment> _filterEquipments(StockProvider stock) {
    return stock.equipments.where((item) {
      final matchesQuery = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery) ||
          item.reference.toLowerCase().contains(_searchQuery);
      final matchesCategory =
          _selectedCategory == null || item.category == _selectedCategory;
      final matchesStatus =
          _selectedStatus == null || stock.getStatus(item) == _selectedStatus;
      return matchesQuery && matchesCategory && matchesStatus;
    }).toList();
  }

  // 3. UI BUILD
  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockProvider>();
    final filtered = _filterEquipments(stock);

    return Scaffold(
      drawer: widget.drawer,
      appBar: AppBar(
        title: Text('Inventaire (${filtered.length})'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
            onPressed: stock.isLoading ? null : _refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Ajouter un équipement',
        onPressed: _openAddForm,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Rechercher par nom ou référence...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Toutes'),
                      selected: _selectedCategory == null,
                      onSelected: (_) => _selectCategory(null),
                    ),
                  ),
                  ...Equipment.categories.map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: _selectedCategory == cat,
                        onSelected: (_) => _selectCategory(
                          _selectedCategory == cat ? null : cat,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Tous'),
                      selected: _selectedStatus == null,
                      onSelected: (_) => _selectStatus(null),
                    ),
                  ),
                  ...EquipmentStatus.values.map(
                    (status) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(statusLabel(status)),
                        selected: _selectedStatus == status,
                        onSelected: (_) => _selectStatus(
                          _selectedStatus == status ? null : status,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(child: _buildList(stock, filtered)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(StockProvider stock, List<Equipment> filtered) {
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

    if (filtered.isEmpty) {
      return const Center(child: Text('Aucun équipement trouvé'));
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final equipment = filtered[index];
          final status = stock.getStatus(equipment);
          final active = stock.getActiveAssignment(equipment.id);
          final user = active == null ? null : stock.getUserById(active.userId);

          return EquipmentCard(
            equipment: equipment,
            status: status,
            assignedUserName: user?.name,
            onTap: () => _openDetail(equipment),
          );
        },
      ),
    );
  }
}
