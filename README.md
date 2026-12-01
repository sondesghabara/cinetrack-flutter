# CineTrack - Films & Séries (Flutter)

## Lancer le projet
1. `flutter create .`
2. Supprimer `test/widget_test.dart` s'il existe
3. `flutter pub get`
4. (Recommandé) Coller votre clé TMDB dans `lib/config.dart`
   (compte gratuit sur themoviedb.org > Paramètres > API). Sans clé : mode démo.
5. `flutter run -d chrome`

Pour un APK Android release, vérifier que `android/app/src/main/AndroidManifest.xml`
contient `<uses-permission android:name="android.permission.INTERNET"/>`.

## Fonctionnalités
- Inscription / Connexion / Déconnexion (SharedPreferences, mots de passe hachés)
- Session vérifiée au démarrage
- Recherche et détails via l'API TMDB (titre, affiche, synopsis, genres, durée)
- Listes À voir / En cours / Vu (CRUD) avec note (étoiles) et avis personnel
- Filtrage par statut, statistiques, mode clair/sombre

## Volet SOA (à venir)
- REST /films (GET, POST, PUT, DELETE) avec filtre ?statut=avoir|encours|vu
- SOAP StatistiquesFilms : noteMoyenne(idUtilisateur), repartitionParStatut(idUtilisateur)
