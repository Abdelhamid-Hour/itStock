# CODE_MAP — Localisation rapide du code (Soutenance)

Guide de navigation instantanée : chaque écran, bouton visible et règle métier pointe vers son fichier, sa classe et sa méthode exacte.

---

## 1. Trouver n'importe quel élément à l'écran en 3 secondes (IDE)

1. Lancer l'application en mode Debug dans **VS Code** ou **Android Studio**.
2. Ouvrir **Flutter Widget Inspector** et activer **Select Widget Mode** (icône cible).
3. Cliquer directement sur n'importe quel élément de l'écran (carte, badge, bouton, texte) : l'IDE ouvre immédiatement le fichier `.dart` et la ligne exacte.

---

## 2. Architecture uniforme dans tous les écrans

Chaque écran suit exactement le même découpage en 3 blocs :
- `// 1. STATE` : lecture de `context.watch<StockProvider>()` et état local (`_selectedIndex`, filtres, contrôleurs).
- `// 2. ACTIONS` : appels `context.read<StockProvider>().methode(...)` et `Navigator.push(...)` / `pop(...)`.
- `// 3. UI BUILD` : construction du `Scaffold`.

---

## 3. Table de correspondance Écrans & Widgets

| Élément visible dans l'app | Fichier | Classe / Méthode |
| :--- | :--- | :--- |
| Démarrage, `ChangeNotifierProvider`, `NavigationBar` | `lib/main.dart` | `main()`, `ITStockApp`, `MainShell` |
| Barre latérale gauche (logo ITStock + navigation) | `lib/widgets/app_drawer.dart` | `AppDrawer` |
| Logo PNG de l'application ITStock | `assets/images/itstock_logo.png` | Enregistré dans `pubspec.yaml` |
| Onglet **Tableau de bord** (4 compteurs + résumé) | `lib/screens/dashboard_screen.dart` | `DashboardScreen.build()` |
| Carte KPI (Total, Disponibles, Affectés, Maintenance) | `lib/widgets/stat_card.dart` | `StatCard` |
| Onglet **Inventaire** (recherche + filtres `ChoiceChip`) | `lib/screens/inventory_screen.dart` | `InventoryScreen`, `_filterEquipments()` |
| Carte équipement dans la liste | `lib/widgets/equipment_card.dart` | `EquipmentCard` |
| Badge coloré (`Disponible` / `Affecté` / `En maintenance`) | `lib/widgets/status_badge.dart` | `EquipmentStatus`, `StatusBadge` |
| Écran **Détail d'un équipement** | `lib/screens/equipment_detail_screen.dart` | `EquipmentDetailScreen` |
| Bouton **Affecter** (boîte de dialogue dans Détail) | `lib/screens/equipment_detail_screen.dart` | `_showAssignDialog()` |
| Bouton **Enregistrer la restitution** (dans Détail) | `lib/screens/equipment_detail_screen.dart` | `_handleReturn()` |
| Bouton **Supprimer** + confirmation `AlertDialog` | `lib/screens/equipment_detail_screen.dart` | `_confirmDelete()` |
| Écran **Formulaire ajout / modification** | `lib/screens/equipment_form_screen.dart` | `EquipmentFormScreen`, `_submit()` |
| Onglet **Affectations** (formulaire + actives + historique) | `lib/screens/assignments_screen.dart` | `AssignmentsScreen`, `_assign()`, `_returnEquipment()` |

---

## 4. Table de correspondance Modèles, Données & Règles métier

| Élément / Règle | Fichier | Classe / Méthode |
| :--- | :--- | :--- |
| Modèle `Equipment` + listes `categories` / `conditions` | `lib/models/equipment.dart` | `Equipment`, `fromJson()`, `toJson()` |
| Modèle `Assignment` (`endDate == null` = actif) | `lib/models/assignment.dart` | `Assignment`, `isActive`, `fromJson()`, `toJson()` |
| Modèle `User` (utilisateurs fictifs) | `lib/models/user.dart` | `User`, `fromJson()`, `toJson()` |
| Chargement des variables `.env` (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`) | `lib/config/env.dart` | `Env.load()`, `Env.supabaseUrl`, `Env.supabasePublishableKey` |
| Appels HTTP REST vers Supabase (`http.get/post/patch/delete`) | `lib/services/stock_service.dart` | `StockService` |
| Schéma PostgreSQL + données de démo + contraintes uniques | `supabase_schema.sql` | Tables `users`, `equipments`, `assignments` |
| **Refus référence dupliquée** | `lib/providers/stock_provider.dart` | `referenceExists()`, `addEquipment()`, `updateEquipment()` |
| **Calcul de disponibilité** (`Disponible` / `Affecté` / `Maintenance`) | `lib/providers/stock_provider.dart` | `getStatus()`, `getActiveAssignment()` |
| **Blocage affectation si déjà affecté ou en maintenance** | `lib/providers/stock_provider.dart` | `assignEquipment()` |
| **Clôture d'affectation (restitution)** | `lib/providers/stock_provider.dart` | `returnEquipment()` |
| **Blocage suppression si affecté** | `lib/providers/stock_provider.dart` | `deleteEquipment()` |
| **Compteurs temps réel** | `lib/providers/stock_provider.dart` | `totalCount`, `availableCount`, `assignedCount`, `maintenanceCount` |
| Tests automatisés de validation (Section 8 du PDF) | `test/stock_provider_test.dart` | `main()` |
