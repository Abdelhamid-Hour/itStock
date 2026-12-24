# ITStock

ITStock est une application Flutter de gestion du matériel informatique. Cette version ajoute trois fonctionnalités.

## Connexion et gestion du compte

Avec Supabase Auth, les utilisateurs peuvent créer un compte, se connecter avec leur adresse e-mail et leur mot de passe, modifier leur mot de passe et se déconnecter.

## Rapport PDF des équipements disponibles

Sur Android, le responsable peut générer et enregistrer un PDF qui liste les équipements disponibles. Le rapport exclut le matériel déjà affecté ou en maintenance.

## Assistant de gestion du stock

L’assistant répond à des questions sur l’inventaire, par exemple « Quels PC sont disponibles ? ». Il peut effectuer une recherche locale ou utiliser OpenAI via la fonction Supabase `stock-chat` si elle est configurée.
