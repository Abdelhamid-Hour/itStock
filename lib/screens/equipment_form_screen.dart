// ============================================================================
// TICKET 4 (Membre 4) — Formulaire Ajout / Modification & Unicité Référence
// Rôle : Écran formulaire (GlobalKey<FormState>, validateurs et soumission ajout/modif).
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/equipment.dart';
import '../providers/stock_provider.dart';

/// Add/Edit form screen for creating or updating an equipment record.
class EquipmentFormScreen extends StatefulWidget {
  final Equipment? equipment;

  const EquipmentFormScreen({
    super.key,
    this.equipment,
  });

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  // 1. STATE
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _referenceController;
  late final TextEditingController _nameController;
  late String _selectedCategory;
  late String _selectedCondition;
  bool _isSubmitting = false;

  bool get _isEditing => widget.equipment != null;

  @override
  void initState() {
    super.initState();
    final item = widget.equipment;
    _referenceController = TextEditingController(text: item?.reference ?? '');
    _nameController = TextEditingController(text: item?.name ?? '');
    _selectedCategory = item?.category ?? Equipment.categories.first;
    _selectedCondition = item?.condition ?? Equipment.conditions.first;
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  // 2. ACTIONS
  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    final stock = context.read<StockProvider>();
    try {
      if (_isEditing) {
        final updated = widget.equipment!.copyWith(
          reference: _referenceController.text.trim(),
          name: _nameController.text.trim(),
          category: _selectedCategory,
          condition: _selectedCondition,
        );
        await stock.updateEquipment(updated);
      } else {
        await stock.addEquipment(
          reference: _referenceController.text.trim(),
          name: _nameController.text.trim(),
          category: _selectedCategory,
          condition: _selectedCondition,
        );
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Équipement modifié' : 'Équipement ajouté',
          ),
        ),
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

  // 3. UI BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Modifier l\'équipement' : 'Ajouter un équipement',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _referenceController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Référence unique',
                    hintText: 'Ex: IT-PC-003',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.qr_code),
                  ),
                  validator: (value) {
                    final clean = (value ?? '').trim();
                    if (clean.isEmpty) {
                      return 'Veuillez saisir une référence';
                    }
                    final exists = context.read<StockProvider>().referenceExists(
                      clean,
                      excludeId: widget.equipment?.id,
                    );
                    if (exists) {
                      return 'Cette référence existe déjà';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom de l\'équipement',
                    hintText: 'Ex: MacBook Pro 14',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.devices),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez saisir un nom';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: Equipment.categories
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCondition,
                  decoration: const InputDecoration(
                    labelText: 'État du matériel',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.health_and_safety),
                  ),
                  items: Equipment.conditions
                      .map(
                        (cond) =>
                            DropdownMenuItem(value: cond, child: Text(cond)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCondition = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isEditing ? 'Enregistrer les modifications' : 'Ajouter',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
