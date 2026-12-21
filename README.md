# ITStock

## Configuration Supabase (`.env`)

1. Copier `.env.example` vers `.env` à la racine du projet :
   ```bash
   cp .env.example .env
   ```
2. Remplir vos identifiants Supabase dans `.env` :
   ```env
   SUPABASE_URL=https://VOTRE-PROJET.supabase.co
   SUPABASE_PUBLISHABLE_KEY=sb_publishable_VOTRE_CLE
   ```

## Répartition logique & par fichiers des 5 tickets

> Astuce soutenance : dans VS Code / Android Studio, faites `Ctrl+Shift+F` et cherchez `TICKET 1` .. `TICKET 5` pour retrouver instantanément tous les fichiers et sections d'un membre.

| Membre | Ticket (Fonctionnalité) | Fichiers dédiés | Sections logiques partagées (`stock_provider.dart`, `stock_service.dart`, tests) |
| :--- | :--- | :--- | :--- |
| Membre 1 | App Shell, Config, Utilisateurs & Tableau de bord | `lib/main.dart`, `lib/config/env.dart`, `lib/models/user.dart`, `lib/widgets/app_drawer.dart`, `lib/widgets/stat_card.dart`, `lib/screens/dashboard_screen.dart` | Config HTTP + `fetchUsers()`, `insertUser()`, `loadAll()`, `users`, `getUserById()`, `addUser()`, compteurs (`totalCount`, `availableCount`, `assignedCount`, `maintenanceCount`), Tests 5 & 7 |
| Membre 2 | Inventaire, Recherche, Filtres & Disponibilité | `lib/models/equipment.dart`, `lib/widgets/status_badge.dart`, `lib/widgets/equipment_card.dart`, `lib/screens/inventory_screen.dart` | `fetchEquipments()`, `equipments`, `availableEquipments`, `getStatus()` |
| Membre 3 | Détail d'équipement & Suppression sécurisée | `lib/screens/equipment_detail_screen.dart` | `deleteEquipment()`, `getEquipmentById()`, Test 6 |
| Membre 4 | Formulaire Ajout / Modification & Unicité Référence | `lib/screens/equipment_form_screen.dart` | `insertEquipment()`, `updateEquipment()`, `referenceExists()`, `addEquipment()`, `updateEquipment()`, Test 1 |
| Membre 5 | Affectations, Restitutions & Règles d'intégrité | `lib/models/assignment.dart`, `lib/screens/assignments_screen.dart` | `fetchAssignments()`, `insertAssignment()`, `closeAssignment()`, `assignments`, `activeAssignments`, `closedAssignments`, `getActiveAssignment()`, `assignEquipment()`, `returnEquipment()`, Tests 2–4 |
