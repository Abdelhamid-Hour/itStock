// ============================================================================
// TICKET 1 (Membre 1) — App Shell, Configuration, Utilisateurs & Tableau de bord
// Rôle : Point d'entrée, ChangeNotifierProvider global et navigation principale (NavigationBar).
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/env.dart';
import 'providers/stock_provider.dart';
import 'screens/assignments_screen.dart';
import 'screens/account_screen.dart';
import 'services/account.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inventory_screen.dart';
import 'widgets/app_drawer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Env.load();
  runApp(const ITStockApp());
}

/// Root widget configuring Material 3 theme and main navigation shell.
class ITStockApp extends StatelessWidget {
  const ITStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: Account.signedIn,
      builder: (_, loggedIn, _) {
        final app = MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'ITStock',
          theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
          home: loggedIn ? const MainShell() : const AccountScreen(),
        );
        return loggedIn
            ? ChangeNotifierProvider(
                create: (_) => StockProvider()..loadAll(),
                child: app,
              )
            : app;
      },
    );
  }
}

/// Primary bottom navigation shell switching between the three top-level tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // 1. STATE
  int _selectedIndex = 0;

  // 2. ACTIONS
  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // 3. UI BUILD
  @override
  Widget build(BuildContext context) {
    final drawer = AppDrawer(
      selectedIndex: _selectedIndex,
      onSelectTab: _onTabSelected,
    );
    final screens = [
      DashboardScreen(drawer: drawer),
      InventoryScreen(drawer: drawer),
      AssignmentsScreen(drawer: drawer),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Tableau de bord',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventaire',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Affectations',
          ),
        ],
      ),
    );
  }
}
