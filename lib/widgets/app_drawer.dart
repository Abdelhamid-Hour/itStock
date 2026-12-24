// ============================================================================
// TICKET 1 (Membre 1) — App Shell, Configuration, Utilisateurs & Tableau de bord
// Rôle : Barre latérale gauche affichant le logo ITStock et les raccourcis d'écrans.
// ============================================================================

import 'package:flutter/material.dart';

import '../screens/equipment_form_screen.dart';
import '../screens/assistant_screen.dart';
import '../screens/report_screen.dart';
import '../screens/account_screen.dart';
import '../services/account.dart';

/// Left navigation sidebar displaying the ITStock logo and main routes.
class AppDrawer extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelectTab;

  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onSelectTab,
  });

  // 2. ACTIONS
  void _selectDestination(BuildContext context, int index) {
    Navigator.pop(context);
    onSelectTab(index);
  }

  void _openAddForm(BuildContext context) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EquipmentFormScreen()),
    );
  }

  // 3. UI BUILD
  @override
  Widget build(BuildContext context) {
    // 1. STATE
    final colorScheme = Theme.of(context).colorScheme;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: colorScheme.primaryContainer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/itstock_logo.png',
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'ITStock',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  'ENIAD Berkane • Filière GINF',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onPrimaryContainer.withValues(
                      alpha: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Tableau de bord'),
            selected: selectedIndex == 0,
            onTap: () => _selectDestination(context, 0),
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2),
            title: const Text('Inventaire'),
            selected: selectedIndex == 1,
            onTap: () => _selectDestination(context, 1),
          ),
          ListTile(
            leading: const Icon(Icons.assignment),
            title: const Text('Affectations'),
            selected: selectedIndex == 2,
            onTap: () => _selectDestination(context, 2),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.chat_outlined),
            title: const Text('Assistant ITStock'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AssistantScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: const Text('Disponibilités PDF'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Ajouter un équipement'),
            onTap: () => _openAddForm(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Changer le mot de passe'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AccountScreen(change: true),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Déconnexion'),
            onTap: () {
              Navigator.pop(context);
              Account.logout();
            },
          ),
        ],
      ),
    );
  }
}
