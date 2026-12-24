# ITStock

ITStock est une application Flutter de gestion du matériel informatique. Cette version ajoute trois fonctionnalités.

## Essayer ITStock Perspective sur Android

[Ouvrir le site ITStock Perspective](https://itstock-eniad-android.vercel.app/perspective) · [Télécharger l’APK 1.1.0](https://itstock-eniad-android.vercel.app/ITStock-Perspective.apk)

Scannez ce QR code avec votre téléphone Android, ouvrez le fichier téléchargé et confirmez l’installation. Une connexion Internet et un compte sont nécessaires pour accéder au stock.

<a href="https://itstock-eniad-android.vercel.app/ITStock-Perspective.apk">
  <img src="distribution/ITStock-Perspective-APK-QR.png" width="384" alt="QR code de téléchargement de l’APK ITStock Perspective">
</a>

[Ouvrir le QR code en pleine résolution (PNG, 768 × 768)](distribution/ITStock-Perspective-APK-QR.png)

La [démo hors ligne 1.0.0](https://itstock-eniad-android.vercel.app/) reste disponible sur le même site. Vous pouvez installer les deux versions sur le même téléphone.

## Connexion et gestion du compte

Avec Supabase Auth, les utilisateurs peuvent créer un compte, se connecter avec leur adresse e-mail et leur mot de passe, modifier leur mot de passe et se déconnecter.

## Rapport PDF des équipements disponibles

Sur Android, le responsable peut générer et enregistrer un PDF qui liste les équipements disponibles. Le rapport exclut le matériel déjà affecté ou en maintenance.

## Assistant de gestion du stock

L’assistant répond à des questions sur l’inventaire, par exemple « Quels PC sont disponibles ? ». Il peut effectuer une recherche locale ou utiliser OpenAI via la fonction Supabase `stock-chat` si elle est configurée.
