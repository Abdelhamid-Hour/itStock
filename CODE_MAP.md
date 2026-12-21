# CODE_MAP — Localisation rapide du code (Soutenance)

Guide de navigation instantanée : chaque écran, bouton visible, règle métier et section logique pointe vers son fichier, sa méthode exacte et son **Ticket**.

---

## 1. Trouver n'importe quel élément à l'écran en 3 secondes (IDE)

1. **Par ticket (`Ctrl+Shift+F`)** : chercher `TICKET 1`, `TICKET 2`, `TICKET 3`, `TICKET 4` ou `TICKET 5` pour retrouver instantanément tous les fichiers et sections logiques d'un membre.
2. **Par l'écran (Flutter Widget Inspector)** : lancer en Debug, ouvrir **Flutter Widget Inspector**, activer **Select Widget Mode**, puis cliquer sur n'importe quel bouton ou carte à l'écran pour ouvrir la ligne exacte.

---

## 2. Architecture uniforme dans tous les écrans

Chaque écran suit exactement le même découpage en 3 blocs :
- `// 1. STATE` : lecture de `context.watch<StockProvider>()` et état local (`_selectedIndex`, filtres, contrôleurs).
- `// 2. ACTIONS` : appels `context.read<StockProvider>().methode(...)` et `Navigator.push(...)` / `pop(...)`.
- `// 3. UI BUILD` : construction du `Scaffold`.

---

## 3. Table de correspondance Écrans & Widgets

| Élément visible dans l'app | Ticket | Fichier | Classe / Méthode |
| :--- | :--- | :--- | :--- |
| Démarrage, `ChangeNotifierProvider`, `NavigationBar` | Ticket 1 | `lib/main.dart` | `main()`, `ITStockApp`, `MainShell` |
| Barre latérale gauche (logo ITStock + navigation) | Ticket 1 | `lib/widgets/app_drawer.dart` | `AppDrawer` |
| Logo PNG de l'application ITStock | Ticket 1 | `assets/images/itstock_logo.png` | Enregistré dans `pubspec.yaml` |
| Onglet **Tableau de bord** (4 compteurs + résumé) | Ticket 1 | `lib/screens/dashboard_screen.dart` | `DashboardScreen.build()` |
| Carte KPI (Total, Disponibles, Affectés, Maintenance) | Ticket 1 | `lib/widgets/stat_card.dart` | `StatCard` |
| Onglet **Inventaire** (recherche + filtres `ChoiceChip`) | Ticket 2 | `lib/screens/inventory_screen.dart` | `InventoryScreen`, `_filterEquipments()` |
| Carte équipement dans la liste | Ticket 2 | `lib/widgets/equipment_card.dart` | `EquipmentCard` |
| Badge coloré (`Disponible` / `Affecté` / `En maintenance`) | Ticket 2 | `lib/widgets/status_badge.dart` | `EquipmentStatus`, `StatusBadge` |
| Écran **Détail d'un équipement** | Ticket 3 | `lib/screens/equipment_detail_screen.dart` | `EquipmentDetailScreen` |
| Bouton **Affecter** (boîte de dialogue dans Détail) | Ticket 3 | `lib/screens/equipment_detail_screen.dart` | `_showAssignDialog()` |
| Bouton **Enregistrer la restitution** (dans Détail) | Ticket 3 | `lib/screens/equipment_detail_screen.dart` | `_handleReturn()` |
| Bouton **Supprimer** + confirmation `AlertDialog` | Ticket 3 | `lib/screens/equipment_detail_screen.dart` | `_confirmDelete()` |
| Écran **Formulaire ajout / modification** | Ticket 4 | `lib/screens/equipment_form_screen.dart` | `EquipmentFormScreen`, `_submit()` |
| Onglet **Affectations** (formulaire + ajout utilisateur + actives + historique) | Ticket 5 | `lib/screens/assignments_screen.dart` | `AssignmentsScreen`, `_assign()`, `_showAddUserDialog()`, `_returnEquipment()` |

---

## 4. Table de correspondance Modèles, Services & Règles métier

| Élément / Règle | Ticket | Fichier | Classe / Méthode |
| :--- | :--- | :--- | :--- |
| Chargement `.env` (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`) | Ticket 1 | `lib/config/env.dart` | `Env.load()`, `Env.supabaseUrl`, `Env.supabasePublishableKey` |
| Modèle `User` (utilisateurs fictifs) | Ticket 1 | `lib/models/user.dart` | `User`, `fromJson()`, `toJson()` |
| Config HTTP Supabase + `fetchUsers()` / `insertUser()` | Ticket 1 | `lib/services/stock_service.dart` | `_headers`, `_ensureConfigured()`, `fetchUsers()`, `insertUser()` |
| Chargement initial + ajout utilisateur + **Compteurs temps réel** | Ticket 1 | `lib/providers/stock_provider.dart` | `loadAll()`, `addUser()`, `totalCount`, `availableCount`, `assignedCount`, `maintenanceCount` |
| Modèle `Equipment` + listes `categories` / `conditions` | Ticket 2 | `lib/models/equipment.dart` | `Equipment`, `fromJson()`, `toJson()` |
| Lecture inventaire (`fetchEquipments()`) | Ticket 2 | `lib/services/stock_service.dart` | `fetchEquipments()` |
| **Calcul de disponibilité** (`Disponible` / `Affecté` / `Maintenance`) | Ticket 2 | `lib/providers/stock_provider.dart` | `getStatus()`, `equipments`, `availableEquipments` |
| **Blocage suppression si affecté** + `deleteEquipment()` | Ticket 3 | `lib/providers/stock_provider.dart` & `stock_service.dart` | `getEquipmentById()`, `deleteEquipment()` |
| **Refus référence dupliquée** + Ajout / Modif HTTP | Ticket 4 | `lib/providers/stock_provider.dart` & `stock_service.dart` | `referenceExists()`, `addEquipment()`, `updateEquipment()`, `insertEquipment()` |
| Modèle `Assignment` (`endDate == null` = actif) | Ticket 5 | `lib/models/assignment.dart` | `Assignment`, `isActive`, `fromJson()`, `toJson()` |
| **Blocage affectation si déjà affecté ou maintenance** | Ticket 5 | `lib/providers/stock_provider.dart` & `stock_service.dart` | `getActiveAssignment()`, `assignEquipment()`, `insertAssignment()` |
| **Clôture d'affectation (restitution)** | Ticket 5 | `lib/providers/stock_provider.dart` & `stock_service.dart` | `returnEquipment()`, `closeAssignment()` |
| Tests automatisés de validation (Section 8 du PDF) | Tickets 1, 3, 4, 5 | `test/stock_provider_test.dart` | `main()` (Tests 1–7 tagués par ticket) |
