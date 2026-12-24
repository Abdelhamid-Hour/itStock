# ITStock sur Android

## Connexion Supabase

Copiez `.env.example` vers `.env` et renseignez uniquement l’URL et la clé publique de Supabase. Activez la connexion par e-mail et mot de passe. Lancez `flutter pub get`, puis `flutter run`.

Choisissez « Premier accès », créez un compte et confirmez votre adresse si nécessaire. Le raccourci admin/admin ouvre uniquement le formulaire de création. Le menu latéral permet de changer le mot de passe et de se déconnecter.

Pour associer le nom admin à une adresse, lancez `flutter run --dart-define=ITSTOCK_ADMIN_EMAIL=admin@example.org` avec votre adresse en minuscules. Cette option ne protège pas la base. Vérifiez les règles RLS de Supabase avant d’utiliser des données réelles.

Pour un projet à administrateur unique, remplacez le marqueur dans `supabase/secure_stock.sql` par l’adresse confirmée. L’exécution de ce script dans Supabase retire l’accès anonyme et limite les trois tables au compte choisi. Elle affecte aussi les autres clients. Ne l’exécutez que si ce modèle correspond à votre projet.

## Rapport PDF

Dans « Disponibilités PDF », actualisez le stock et choisissez « Enregistrer le PDF ». Le sélecteur de fichiers Android permet de choisir le dossier. Le rapport exclut les équipements affectés ou en maintenance.
