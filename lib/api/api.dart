import 'dart:convert'; // Importation du module dart:convert pour la manipulation de JSON
import 'package:http/http.dart' as http; // Importation du module http depuis package:http pour les requêtes HTTP
import 'package:movie/api/constants.dart'; // Importation du fichier constants.dart pour obtenir l'API key
import 'package:movie/models/cast_crew_movie.dart';
import 'package:movie/models/genre.dart';
import 'package:movie/models/movie.dart';
import 'package:movie/models/trailer_movie.dart'; // Importation du modèle movie.dart

class Api {
  // Films à découvrir
  static const _upComingMovieUrl =
      'https://api.themoviedb.org/3/movie/upcoming'; // URL de l'API TMDB pour découvrir les films
  Future<List<Movie>> getUpComingMovie() async {
    // Effectue une requête GET vers l'API TMDB
    final response = await http.get(
      Uri.parse(
          '$_upComingMovieUrl?api_key=${Constants.apiKey}'), // Utilise l'URL complète avec l'API key depuis Constants
    );

    if (response.statusCode == 200) {
      // Vérifie si la réponse de la requête est OK (code 200)
      List<Movie> movies = (jsonDecode(response.body)['results']
              as List) // Transforme la réponse JSON en liste de Movie
          .map((data) =>
              Movie.fromJson(data)) // Mappe chaque élément JSON en objet Movie
          .toList(); // Convertit le résultat en une liste
      return movies; // Retourne la liste des films découverts
    } else {
      throw Exception(
          'Echec du chargement'); // Lance une exception si la requête échoue
    }
  }

  // Films en tendance
  static const _trendingMovieUrl =
      'https://api.themoviedb.org/3/trending/movie/day'; // URL de l'API TMDB pour les films en tendance
  Future<List<Movie>> getTrendingMovie() async {
    // Effectue une requête GET vers l'API TMDB
    final response = await http.get(
      Uri.parse(
          '$_trendingMovieUrl?api_key=${Constants.apiKey}'), // Utilise l'URL complète avec l'API key depuis Constants
    );

    if (response.statusCode == 200) {
      // Vérifie si la réponse de la requête est OK (code 200)
      List<Movie> movies = (jsonDecode(response.body)['results']
              as List) // Transforme la réponse JSON en liste de Movie
          .map((data) => Movie.fromJson(
              data)) // Mappe chaque élément JSON en objet DiscoverMovie
          .toList(); // Convertit le résultat en une liste
      return movies; // Retourne la liste des films en tendance
    } else {
      throw Exception(
          'Echec du chargement'); // Lance une exception si la requête échoue
    }
  }

  // Films populaires
  static const _popularMovieUrl =
      'https://api.themoviedb.org/3/movie/popular'; // URL de l'API TMDB pour les films populaires
  Future<List<Movie>> getPopularMovie() async {
    // Effectue une requête GET vers l'API TMDB
    final response = await http.get(
      Uri.parse(
          '$_popularMovieUrl?api_key=${Constants.apiKey}'), // Utilise l'URL complète avec l'API key depuis Constants
    );

    if (response.statusCode == 200) {
      // Vérifie si la réponse de la requête est OK (code 200)
      List<Movie> movies = (jsonDecode(response.body)['results']
              as List) // Transforme la réponse JSON en liste de Movie
          .map((data) => Movie.fromJson(
              data)) // Mappe chaque élément JSON en objet DiscoverMovie
          .toList(); // Convertit le résultat en une liste
      return movies; // Retourne la liste des films populaires
    } else {
      throw Exception(
          'Echec du chargement'); // Lance une exception si la requête échoue
    }
  }

  // Cast et Crew pour un film spécifique
  Future<List<CastCrewMovie>> getCastCrewMovie(int movieId) async {
    // Remplacer {movie_id} par l'ID du film
    final String url =
        'https://api.themoviedb.org/3/movie/$movieId/credits?api_key=${Constants.apiKey}';

    // Effectue une requête GET vers l'API TMDB
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      // On récupère la liste des acteurs et de l'équipe
      List<CastCrewMovie> castCrewList = [];

      // Extraction des acteurs
      List<dynamic> cast = jsonDecode(response.body)['cast'];
      for (var actor in cast) {
        castCrewList.add(CastCrewMovie(
          nameCast: actor['name'],
          profilePathCast: actor['profile_path'],
          nameCrew: null,
          profilePathCrew: null,
        ));
      }

      // Extraction de l'équipe
      List<dynamic> crew = jsonDecode(response.body)['crew'];
      for (var member in crew) {
        castCrewList.add(CastCrewMovie(
          nameCast: null,
          profilePathCast: null,
          nameCrew: member['name'],
          profilePathCrew: member['profile_path'],
        ));
      }

      return castCrewList;
    } else {
      throw Exception('Échec du chargement des crédits');
    }
  }

  // Méthode pour obtenir les vidéos d'un film spécifique (comme les bandes annonces)
  Future<List<TrailerMovie>> getTrailerMovie(int movieId) async {
    final String url =
        'https://api.themoviedb.org/3/movie/$movieId/videos?api_key=${Constants.apiKey}';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<dynamic> videos = jsonDecode(response.body)['results'];

      // Filtrer les vidéos pour ne garder que celles de type "Trailer" ou "Teaser" et où official est true
      List<TrailerMovie> trailers = videos
          .where((video) =>
              (video['type'] == 'Trailer' || video['type'] == 'Teaser') &&
              video['official'] == true)
          .map((video) => TrailerMovie.fromJson(video))
          .toList();

      // Si on veut seulement la première bande annonce, on peut faire :
      if (trailers.isNotEmpty) {
        return [trailers.first]; // Retourner la première bande annonce trouvée
      } else {
        return []; // Retourner une liste vide si aucune bande annonce n'est trouvée
      }
    } else {
      throw Exception('Échec du chargement des vidéos');
    }
  }

  // Recherche avancée

  // Recherche par titre
  static const _searchMovieUrl =
      'https://api.themoviedb.org/3/search/movie'; // URL pour rechercher un film par titre

  // Méthode pour rechercher des films par titre
  Future<List<Movie>> searchMovieByTitle(String title) async {
    final response = await http.get(
      Uri.parse('$_searchMovieUrl?api_key=${Constants.apiKey}&query=$title'),
    );

    if (response.statusCode == 200) {
      // Vérifie si la réponse de la requête est OK (code 200)
      List<Movie> movies = (jsonDecode(response.body)['results'] as List)
          .map((data) => Movie.fromJson(data))
          .toList();
      return movies; // Retourne la liste des films trouvés
    } else {
      throw Exception(
          'Échec du chargement des films'); // Lance une exception si la requête échoue
    }
  }

  // Recherche par acteur ou réalisateur
  static const _searchPersonUrl =
      'https://api.themoviedb.org/3/search/person'; // URL pour rechercher une personne
  static const _searchCreditsMoviePersonUrl =
      'https://api.themoviedb.org/3/person'; // URL pour rechercher les crédit de film d'une personne
  Future<List<Movie>> getMoviesByPersonName(String personName) async {
    // Étape 1 : Recherche de la personne pour obtenir son ID
    final searchResponse = await http.get(
      Uri.parse(
          '$_searchPersonUrl?api_key=${Constants.apiKey}&query=$personName'),
    );

    if (searchResponse.statusCode == 200) {
      List<dynamic> results = jsonDecode(searchResponse.body)['results'];
      if (results.isEmpty) {
        throw Exception('Aucune personne trouvée avec ce nom');
      }

      // Prenons le premier résultat
      int personId = results[0]['id'];

      // Étape 2 : Obtenir les crédits de films de la personne
      final creditsResponse = await http.get(
        Uri.parse(
            '$_searchCreditsMoviePersonUrl/$personId/movie_credits?api_key=${Constants.apiKey}'),
      );

      if (creditsResponse.statusCode == 200) {
        List<dynamic> credits = jsonDecode(creditsResponse.body)['cast'];
        // Nous pouvons aussi inclure les films réalisés (crew) si nécessaire
        credits.addAll(jsonDecode(creditsResponse.body)['crew']);

        // Étape 3 : Convertir les crédits en objets Movie
        List<Movie> movies =
            credits.map((data) => Movie.fromJson(data)).toList();
        return movies; // Retourne la liste des films
      } else {
        throw Exception('Échec du chargement des crédits');
      }
    } else {
      throw Exception('Échec de la recherche de la personne');
    }
  }

  // Recherche par genre ou année

  // Méthode pour obtenir la liste des genres de films
  static const _genreMovieUrl = 'https://api.themoviedb.org/3/genre/movie/list';
  Future<List<Genre>> getGenres() async {
    final String url = '$_genreMovieUrl?api_key=${Constants.apiKey}';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      // Récupération de la liste des genres
      List<Genre> genres = (jsonDecode(response.body)['genres'] as List)
          .map((data) => Genre.fromJson(data))
          .toList();
      return genres; // Retourner la liste des genres
    } else {
      throw Exception('Échec du chargement des genres');
    }
  }

  // Méthode pour rechercher des films par genre et année
  static const _searchGenreYearMovieUrl = 'https://api.themoviedb.org/3/discover/movie';
  Future<List<Movie>> searchMoviesByGenreAndYear(String genreId, String year) async {
    String url = '$_searchGenreYearMovieUrl?api_key=${Constants.apiKey}&language=fr-FR';

    // Ajouter les paramètres si disponibles
    if (year.isNotEmpty) {
      url += '&primary_release_year=$year';
    }
    if (genreId.isNotEmpty) {
      url += '&with_genres=$genreId';
    }

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<Movie> movies = (jsonDecode(response.body)['results'] as List)
          .map((data) => Movie.fromJson(data))
          .toList();
      return movies; // Retourner la liste des films trouvés
    } else {
      throw Exception('Échec de la recherche des films');
    }
  }

  

}
