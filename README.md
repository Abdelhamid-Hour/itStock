# ITStock — Gestion du matériel informatique (Flutter + Supabase)

Application mobile Flutter réalisée dans le cadre du **Mini-projet 03 — ITStock** (Filière GINF, ENIAD Berkane), suivant l'architecture du cours (Séances 1–8 et TP00–TP06 : `Provider` / `ChangeNotifier`, `Navigator`, `ListView.builder`, `Form`, `package:http` + JSON).

---

## 1. Installation et lancement

### Prérequis
- Flutter SDK installé (`flutter doctor`)
- Émulateur Android, téléphone Android (USB debugging) ou navigateur Web
- Projet Supabase configuré avec le fichier `.env` (voir section suivante)

### Commandes
```bash
cd itstock_app
cp .env.example .env
flutter pub get
flutter test
flutter run
```

---

## 2. Configuration Supabase (Bonus API externe — 3 étapes)

1. Créer un projet sur [Supabase](https://supabase.com).
2. Ouvrir **SQL Editor** dans le tableau de bord Supabase et exécuter le script [`supabase_schema.sql`](supabase_schema.sql) (crée les tables `users`, `equipments`, `assignments`, les contraintes d'intégrité et les données de démonstration fictives).
3. Copier `.env.example` vers `.env` à la racine du projet et renseigner votre **Project URL** et **Publishable key** (`sb_publishable_...`) :
   ```env
   SUPABASE_URL=https://VOTRE-PROJET.supabase.co
   SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
   ```
   > Le chargeur [`lib/config/env.dart`](lib/config/env.dart) lit `.env` au démarrage. Les données initiales viennent uniquement de la base Supabase (`supabase_schema.sql`), tandis que les tests unitaires utilisent un service simulé en mémoire dans [`test/stock_provider_test.dart`](test/stock_provider_test.dart).

---

## 3. Règles métier (PDF Sections 6 & 8)

Toutes les règles métier sont centralisées dans [`lib/providers/stock_provider.dart`](lib/providers/stock_provider.dart) :
- **Unicité de référence** : `addEquipment()` et `updateEquipment()` refusent toute référence dupliquée (insensible à la casse).
- **Disponibilité déduite** : `getStatus()` déduit l'état (`En maintenance` si `condition == 'En maintenance'`, sinon `Affecté` s'il existe une affectation active `endDate == null`, sinon `Disponible`).
- **Une seule affectation active par équipement** : `assignEquipment()` refuse d'affecter un matériel déjà affecté ou en maintenance.
- **Restitution** : `returnEquipment()` renseigne `endDate = DateTime.now()`. Le matériel redevient `Disponible`, sauf s'il est `En maintenance`.
- **Suppression sécurisée** : `deleteEquipment()` refuse la suppression d'un matériel ayant une affectation active.
- **Cohérence des compteurs** : `availableCount + assignedCount + maintenanceCount == totalCount` à tout moment.

---

## 4. Répartition des 5 tickets (1 ticket = fichiers dédiés)

| Membre | Ticket | Fichiers responsables |
| :--- | :--- | :--- |
| Membre 1 | Modèles, shell & Tableau de bord | `lib/models/equipment.dart`, `lib/models/assignment.dart`, `lib/models/user.dart`, `lib/widgets/stat_card.dart`, `lib/screens/dashboard_screen.dart`, `lib/main.dart` |
| Membre 2 | Inventaire, recherche, filtres & cartes | `lib/widgets/status_badge.dart`, `lib/widgets/equipment_card.dart`, `lib/screens/inventory_screen.dart` |
| Membre 3 | Détail d'équipement & Service Supabase REST | `supabase_schema.sql`, `.env.example`, `lib/config/env.dart`, `lib/services/stock_service.dart`, `lib/screens/equipment_detail_screen.dart` |
| Membre 4 | Formulaire ajout/modification & État partagé | `lib/providers/stock_provider.dart`, `lib/screens/equipment_form_screen.dart` |
| Membre 5 | Écran des affectations, tests & documentation | `lib/screens/assignments_screen.dart`, `test/stock_provider_test.dart`, `README.md`, `CODE_MAP.md` |

---

## 5. Scénario de démonstration (5 à 7 minutes)

1. **Tableau de bord** : montrer les 4 compteurs (`Total`, `Disponibles`, `Affectés`, `En maintenance`) et le résumé par catégorie.
2. **Ajout + validation** : cliquer sur *Ajouter un équipement*, tenter une référence existante (`IT-PC-001`) -> refus affiché, puis créer `IT-PC-003`.
3. **Inventaire + filtres** : rechercher `IT-PC-003`, filtrer par catégorie `PC Portable` et disponibilité `Disponible`.
4. **Affectation** : ouvrir `IT-PC-003` (ou l'onglet *Affectations*) et l'affecter à un utilisateur fictif ; vérifier la mise à jour immédiate des compteurs et du badge.
5. **Blocage maintenance** : ouvrir `ProLiant DL380` (`En maintenance`) et montrer que l'affectation est bloquée.
6. **Restitution** : restituer `IT-PC-003` depuis l'écran *Affectations* (ou *Détail*) ; vérifier la fermeture de l'affectation dans l'historique et le retour des compteurs.
