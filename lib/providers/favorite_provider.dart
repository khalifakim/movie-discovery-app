import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie/api/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteProvider with ChangeNotifier {
  final String _baseUrl = "https://api.themoviedb.org/3/account"; // Base URL constante pour les requêtes

  String? sessionId; // Variable pour stocker le sessionId
  int? accountId; // Variable pour stocker le accountId
  List<dynamic> favoriteMovies = []; // Liste pour stocker les films favoris

  // Constructeur de la classe
  FavoriteProvider() {
    _loadPreferences(); // Charge les préférences lors de l'initialisation
  }

  // Méthode pour charger les préférences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    sessionId = prefs.getString('session_id'); // Récupère le session_id stocké
    accountId = prefs.getInt('account_id'); // Récupère le account_id stocké
  }

  // Méthode pour vérifier si un film est favori
  Future<bool> isMovieFavorited(int movieId, BuildContext context) async {
    try {
      // Vérifie si le sessionId ou le accountId est manquant
      if (sessionId == null || accountId == null) {
        return false; // Retourne false si les identifiants sont manquants
      }

      // Effectue la requête pour obtenir les films favoris
      final response = await http.get(
        Uri.parse('$_baseUrl/$accountId/favorite/movies?api_key=${Constants.apiKey}&session_id=$sessionId'),
      );

      // Vérifie le statut de la réponse
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> favoriteMovies = data['results'];

        // Vérifie si le film est dans la liste des favoris
        return favoriteMovies.any((movie) => movie['id'] == movieId);
      } else {
        return false; // Retourne false si la récupération échoue
      }
    } catch (e) {
      // Capture les exceptions et affiche un message d'erreur
      print('Erreur dans la méthode isMovieFavorited: $e');
      return false; // Retourne false en cas d'exception
    }
  }

  // Ajouter ou retirer un film des favoris
  Future<void> toggleMovieFavorited(int movieId, BuildContext context) async {
    final isFavorited = await isMovieFavorited(movieId, context);

    if (isFavorited) {
      await removeMovieFromFavorites(movieId, context);
    } else {
      await addMovieToFavorites(movieId, context);
    }

    notifyListeners();
  }

  // Ajoute un film aux favoris de l'utilisateur
  Future<void> addMovieToFavorites(int movieId, BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      sessionId = prefs.getString('session_id');
      accountId = prefs.getInt('account_id');

      if (sessionId == null || accountId == null) {
        throw Exception('Session ID ou Account ID est manquant');
      }

      final url = '$_baseUrl/$accountId/favorite?api_key=${Constants.apiKey}&session_id=$sessionId';

      final body = jsonEncode({
        'media_type': 'movie',
        'media_id': movieId,
        'favorite': true,
      });

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 201) {
        showMessage('Ajouté aux favoris', context);
      } else {
        showMessage('Erreur lors de l\'ajout aux favoris', context);
      }
    } catch (e) {
      showMessage('Erreur lors de l\'ajout aux favoris', context);
    }
  }

  // Supprime un film des favoris de l'utilisateur
  Future<void> removeMovieFromFavorites(int movieId, BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      sessionId = prefs.getString('session_id');
      accountId = prefs.getInt('account_id');

      if (sessionId == null || accountId == null) {
        throw Exception('Session ID ou Account ID est manquant');
      }

      final url = '$_baseUrl/$accountId/favorite?api_key=${Constants.apiKey}&session_id=$sessionId';

      final body = jsonEncode({
        'media_type': 'movie',
        'media_id': movieId,
        'favorite': false,
      });

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        showMessage('Retiré des favoris', context);
      } else {
        showMessage('Erreur lors du retrait des favoris', context);
      }
    } catch (e) {
      showMessage('Erreur lors du retrait des favoris', context);
    }
  }

  // Méthode pour afficher un message à l'utilisateur
  void showMessage(String message, BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // Méthode pour obtenir tous les films favoris
  Future<void> getFavoriteMovies(BuildContext context) async { // Ajout de BuildContext ici
    try {
      if (sessionId == null || accountId == null) {
        throw Exception('Session ID ou Account ID est manquant');
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/$accountId/favorite/movies?api_key=${Constants.apiKey}&session_id=$sessionId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        favoriteMovies = data['results']; // Stocker les films favoris dans la liste
        notifyListeners(); // Notifier les auditeurs que la liste a changé
      } else {
        throw Exception('Erreur lors de la récupération des films favoris: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('Erreur dans la méthode getFavoriteMovies: $e');
      showMessage('Erreur lors de la récupération', context); // Utilisation du context passé
    }
  }
}
