# ITStock

ITStock permet de consulter la disponibilité du matériel informatique et de suivre les prêts et les restitutions.

## Essayer ITStock sur Android

[Ouvrir le site ITStock](https://itstock-eniad-android.vercel.app/) · [Télécharger l’APK](https://itstock-eniad-android.vercel.app/ITStock.apk)

Scannez ce QR code avec votre téléphone Android pour télécharger l’APK. Ouvrez ensuite le fichier et confirmez l’installation.

<a href="https://itstock-eniad-android.vercel.app/ITStock.apk">
  <img src="distribution/ITStock-QR.png" width="384" alt="QR code de téléchargement de l’APK ITStock">
</a>

[Ouvrir le QR code en pleine résolution (PNG, 768 × 768)](distribution/ITStock-QR.png)

La démo fonctionne hors ligne avec six équipements fictifs. Vos modifications restent sur votre téléphone. La configuration Supabase ci-dessous concerne uniquement la version du projet connectée au serveur.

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

| Membre | Ticket (Fonctionnalité) | Fichiers dédiés | Sections logiques partagées (`stock_provider.dart`, `stock_service.dart`) |
| :--- | :--- | :--- | :--- |
| Membre 1 | App Shell, Config, Utilisateurs & Tableau de bord | `lib/main.dart`, `lib/config/env.dart`, `lib/models/user.dart`, `lib/widgets/app_drawer.dart`, `lib/widgets/stat_card.dart`, `lib/screens/dashboard_screen.dart` | Config HTTP + `fetchUsers()`, `insertUser()`, `loadAll()`, `users`, `getUserById()`, `addUser()`, compteurs (`totalCount`, `availableCount`, `assignedCount`, `maintenanceCount`) |
| Membre 2 | Inventaire, Recherche, Filtres & Disponibilité | `lib/models/equipment.dart`, `lib/widgets/status_badge.dart`, `lib/widgets/equipment_card.dart`, `lib/screens/inventory_screen.dart` | `fetchEquipments()`, `equipments`, `availableEquipments`, `getStatus()` |
| Membre 3 | Détail d'équipement & Suppression sécurisée | `lib/screens/equipment_detail_screen.dart` | `deleteEquipment()`, `getEquipmentById()` |
| Membre 4 | Formulaire Ajout / Modification & Unicité Référence | `lib/screens/equipment_form_screen.dart` | `insertEquipment()`, `updateEquipment()`, `referenceExists()`, `addEquipment()`, `updateEquipment()` |
| Membre 5 | Affectations, Restitutions & Règles d'intégrité | `lib/models/assignment.dart`, `lib/screens/assignments_screen.dart` | `fetchAssignments()`, `insertAssignment()`, `closeAssignment()`, `assignments`, `activeAssignments`, `closedAssignments`, `getActiveAssignment()`, `assignEquipment()`, `returnEquipment()` |
