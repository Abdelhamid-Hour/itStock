# ITStock sur Android

## Connexion Supabase

Copiez `.env.example` vers `.env` et renseignez uniquement l’URL et la clé publique de Supabase. Activez la connexion par e-mail et mot de passe. Lancez `flutter pub get`, puis `flutter run`.

Choisissez « Premier accès », créez un compte et confirmez votre adresse si nécessaire. Le raccourci admin/admin ouvre uniquement le formulaire de création. Le menu latéral permet de changer le mot de passe et de se déconnecter.

Pour associer le nom admin à une adresse, lancez `flutter run --dart-define=ITSTOCK_ADMIN_EMAIL=admin@example.org` avec votre adresse en minuscules. Cette option ne protège pas la base. Vérifiez les règles RLS de Supabase avant d’utiliser des données réelles.

Pour un projet à administrateur unique, remplacez le marqueur dans `supabase/secure_stock.sql` par l’adresse confirmée. L’exécution de ce script dans Supabase retire l’accès anonyme et limite les trois tables au compte choisi. Elle affecte aussi les autres clients. Ne l’exécutez que si ce modèle correspond à votre projet.

## Rapport PDF

Dans « Disponibilités PDF », actualisez le stock et choisissez « Enregistrer le PDF ». Le sélecteur de fichiers Android permet de choisir le dossier. Le rapport exclut les équipements affectés ou en maintenance.

## Assistant ITStock

Ouvrez « Assistant ITStock » et essayez « PC disponibles » ou « Bilan du stock ». Le mode local interprète la question à partir du stock chargé et permet aussi d’ouvrir le rapport PDF.

Pour activer le mode OpenAI, configurez les secrets `OPENAI_API_KEY` et `ITSTOCK_ADMIN_EMAIL` dans Supabase puis déployez la fonction `supabase/functions/stock-chat`. Ne placez jamais la clé OpenAI dans le fichier `.env` de Flutter. La fonction vérifie que le compte connecté possède l’adresse confirmée configurée.

En mode OpenAI, le texte de la question est transmis au service. Les résultats de la recherche sont calculés dans Flutter. En cas d’échec, l’application revient à l’interprétation locale.
