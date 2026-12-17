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

## Répartition des 5 tickets

| Membre | Ticket | Fichiers Dart |
| :--- | :--- | :--- |
| Membre 1 | Modèles, shell, barre latérale & Tableau de bord | `lib/main.dart`, `lib/models/equipment.dart`, `lib/models/assignment.dart`, `lib/models/user.dart`, `lib/widgets/app_drawer.dart`, `lib/widgets/stat_card.dart`, `lib/screens/dashboard_screen.dart` |
| Membre 2 | Inventaire, recherche, filtres & cartes | `lib/widgets/status_badge.dart`, `lib/widgets/equipment_card.dart`, `lib/screens/inventory_screen.dart` |
| Membre 3 | Détail d'équipement & Service Supabase HTTP | `lib/config/env.dart`, `lib/services/stock_service.dart`, `lib/screens/equipment_detail_screen.dart` |
| Membre 4 | État partagé & Formulaire ajout/modification | `lib/providers/stock_provider.dart`, `lib/screens/equipment_form_screen.dart` |
| Membre 5 | Affectations, restitutions & Tests | `lib/screens/assignments_screen.dart`, `test/stock_provider_test.dart` |
