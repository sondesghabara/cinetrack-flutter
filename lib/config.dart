/// Clé API TMDB (v3). Créez un compte gratuit sur https://www.themoviedb.org
/// puis : Paramètres > API > "Clé d'API". Collez-la ici entre les guillemets.
///
/// Si la clé est vide, l'application fonctionne en MODE DÉMO
/// (quelques films/séries intégrés, sans affiches).
const String tmdbApiKey = 'd9acab480026c8b3c9c6ab4d481bfb38';

bool get demoMode => tmdbApiKey.trim().isEmpty;
