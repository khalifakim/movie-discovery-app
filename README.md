# MOVIE ! — Application Flutter de Découverte de Films

Application mobile Flutter développée dans le cadre du projet d'examen de Master 1 SIR (UCAD), par **Khalif Akim**.

L'application permet de découvrir, rechercher et gérer des films en s'appuyant sur l'API [TMDB (The Movie Database)](https://www.themoviedb.org/).

---

## Fonctionnalités

### Authentification
- Connexion via un compte TMDB (username + password)
- Flux d'authentification en 4 étapes : création de token → validation login → création de session → récupération du compte
- Session persistante via `SharedPreferences` (token et account ID sauvegardés localement)
- Déconnexion depuis la barre de navigation

### Page d'accueil
- **À venir** : carousel swipeable des prochains films (via `card_swiper`)
- **En tendances** : liste horizontale scrollable des films du jour
- **Populaires** : liste horizontale scrollable des films les plus populaires
- Détection de connexion internet en temps réel — message d'erreur affiché si hors ligne

### Détail d'un film
Accessible en cliquant sur n'importe quelle affiche depuis l'accueil ou la recherche :
- Affiche haute résolution
- Note (étoile)
- Bouton **Bande Annonce** (lecture YouTube intégrée via `youtube_player_flutter`)
- Titre, année de sortie, synopsis
- Section **Cast** (acteurs) avec photo et nom
- Section **Crew** (équipe de réalisation) avec photo et nom
- Ajout / retrait des **Favoris** (synchronisé avec le compte TMDB)
- Ajout / retrait de la liste **À regarder plus tard** (synchronisé avec le compte TMDB)
- **Téléchargement** du film (stockage local SQLite)
- Section **Critiques** : rédaction et suppression de commentaires personnels (base de données locale)

### Recherche
Trois modes de recherche accessibles depuis l'onglet Recherche :
| Mode | Description |
|------|-------------|
| Par titre | Recherche textuelle dans la base TMDB |
| Par acteur / réalisateur | Recherche par nom de personne, récupère tous ses films |
| Par genre et année | Filtrage via dropdown genre + saisie année |

### Mes Films
Trois sections accessibles depuis l'onglet dédié :
- **Films favoris** : liste des films marqués favoris sur le compte TMDB
- **À regarder plus tard** : watchlist du compte TMDB
- **Téléchargements** : films sauvegardés localement (SQLite), avec page de détail

---

## Architecture technique

### Stack
| Composant | Technologie |
|-----------|-------------|
| Framework | Flutter (Dart) |
| Gestion d'état | Provider (`ChangeNotifier`) |
| API | TMDB REST API v3 |
| Requêtes HTTP | `http` |
| Persistance session | `shared_preferences` |
| Base de données locale | `sqflite` (SQLite) |
| Détection réseau | `connectivity_plus` |
| Lecture vidéo | `youtube_player_flutter` |
| Carousel | `card_swiper` |

### Structure du projet
```
lib/
├── api/
│   ├── api.dart              # Toutes les requêtes TMDB (films, recherche, cast, trailers)
│   └── constants.dart        # Clé API et URL de base des images
├── db/
│   ├── db_helper_critiques.dart   # SQLite : commentaires locaux
│   └── db_helper_download.dart    # SQLite : films téléchargés
├── models/                   # Modèles de données (Movie, Genre, Comment, etc.)
├── providers/
│   ├── login_logout_provider.dart       # Authentification TMDB
│   ├── favorite_provider.dart           # Favoris (TMDB)
│   ├── aregarder_plustard_provider.dart # Watchlist (TMDB)
│   ├── telechargements_provider.dart    # Téléchargements locaux
│   ├── search_provider.dart             # Recherche
│   ├── navigation_provider.dart         # Navigation BottomBar
│   └── connection_provider.dart         # Connectivité réseau
└── screens/
    ├── login_screen.dart
    ├── home.dart                         # Shell principal + BottomNavigationBar
    ├── loading_screen.dart
    ├── accueil/
    │   ├── home_page.dart               # Accueil (À venir, Tendances, Populaires)
    │   ├── detail_movie.dart            # Détail film
    │   └── bande_annonce.dart           # Lecteur YouTube
    ├── recherche/
    │   ├── type_search_page.dart        # Sélection du type de recherche
    │   └── page_recherche/
    │       ├── title_search_page.dart
    │       ├── cast_crew_search_page.dart
    │       └── genre_year_search_page.dart
    └── mes_films/
        ├── mes_films_page.dart
        ├── films_favoris.dart
        ├── aregarder_plustard.dart
        ├── telechargements.dart
        └── telechargements_detail.dart
```

### Providers enregistrés (main.dart)
```
MultiProvider
├── NavigationProvider
├── SearchProvider
├── LoginLogoutProvider
├── FavoriteProvider
├── ARegarderPlusTardProvider
├── TelechargementsProvider
└── ConnectionProvider
```

---

## Configuration API

### Clé API TMDB
La clé API est définie dans `lib/api/constants.dart` :
```dart
class Constants {
  static const apiKey = 'b0278e83c6f4317eee8ef8685a72fa09';
  static const imagePath = 'https://image.tmdb.org/t/p/w500';
}
```

### Identifiants de connexion
Pour tester l'application, utilisez le compte TMDB suivant :

| Champ | Valeur |
|-------|--------|
| Username | `klf_pro` |
| Password | `motdepasse` |

> Ces identifiants correspondent au compte TMDB **Khalif Akim - M1SIR UCAD** configuré et utilisé pour valider l'authentification de l'application.

---

## Installation et lancement

### Prérequis
- Flutter SDK `>=3.4.1 <4.0.0`
- Dart SDK compatible
- Android Studio / VS Code avec extension Flutter
- Un émulateur ou appareil physique Android/iOS

### Étapes
```bash
# Cloner le projet
git clone <url-du-repo>
cd movie-discovery-app

# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run
```

### Dépendances principales (`pubspec.yaml`)
```yaml
dependencies:
  http: ^1.2.2
  provider: ^6.1.2
  card_swiper: ^3.0.0
  youtube_player_flutter: ^9.1.0
  shared_preferences: ^2.3.2
  sqflite: ^2.4.0
  path_provider: ^2.1.4
  connectivity_plus: ^6.1.0
```

---

## Thème visuel
- Fond noir (`Colors.black`)
- Accentuation jaune (`Colors.yellow`)
- Police personnalisée **Harabara** (corps) et **WrongDelivery** (titre de l'AppBar)
- Navigation par `BottomNavigationBar` avec 4 onglets : Accueil, Recherche, Mes films, Déconnecter

---

## Auteur
**Khalif Akim**  
Master 1 SIR — UCAD  
Développement Mobile — Projet d'examen
