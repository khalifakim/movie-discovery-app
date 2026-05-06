import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie/api/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ARegarderPlusTardProvider with ChangeNotifier {
  final String _baseUrl = "https://api.themoviedb.org/3/account"; // Base URL constante pour les requêtes

  String? sessionId; // Variable pour stocker le sessionId
  int? accountId; // Variable pour stocker le accountId
  List<dynamic> watchlistMovies = []; // Liste pour stocker les films à regarder plus tard

  // Constructeur de la classe
  ARegarderPlusTardProvider() {
    _loadPreferences(); // Charge les préférences lors de l'initialisation
  }

  // Méthode pour charger les préférences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    sessionId = prefs.getString('session_id'); // Récupère le session_id stocké
    accountId = prefs.getInt('account_id'); // Récupère le account_id stocké
  }

  // Méthode pour vérifier si un film est dans la liste à regarder plus tard
  Future<bool> isMovieInWatchlist(int movieId, BuildContext context) async {
    try {
      // Vérifie si le sessionId ou le accountId est manquant
      if (sessionId == null || accountId == null) {
        return false; // Retourne false si les identifiants sont manquants
      }

      // Effectue la requête pour obtenir les films à regarder plus tard
      final response = await http.get(
        Uri.parse('$_baseUrl/$accountId/watchlist/movies?api_key=${Constants.apiKey}&session_id=$sessionId'),
      );

      // Vérifie le statut de la réponse
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> watchlistMovies = data['results'];

        // Vérifie si le film est dans la liste des films à regarder plus tard
        return watchlistMovies.any((movie) => movie['id'] == movieId);
      } else {
        return false; // Retourne false si la récupération échoue
      }
    } catch (e) {
      // Capture les exceptions et affiche un message d'erreur
      print('Erreur dans la méthode isMovieInWatchlist: $e');
      return false; // Retourne false en cas d'exception
    }
  }

  // Ajouter ou retirer un film de la liste à regarder plus tard
  Future<void> toggleMovieWatchlist(int movieId, BuildContext context) async {
    final isInWatchlist = await isMovieInWatchlist(movieId, context);

    if (isInWatchlist) {
      await removeMovieFromWatchlist(movieId, context);
    } else {
      await addMovieToWatchlist(movieId, context);
    }

    notifyListeners();
  }

  // Ajoute un film à la liste à regarder plus tard de l'utilisateur
  Future<void> addMovieToWatchlist(int movieId, BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      sessionId = prefs.getString('session_id');
      accountId = prefs.getInt('account_id');

      if (sessionId == null || accountId == null) {
        throw Exception('Session ID ou Account ID est manquant');
      }

      final url = '$_baseUrl/$accountId/watchlist?api_key=${Constants.apiKey}&session_id=$sessionId';

      final body = jsonEncode({
        'media_type': 'movie',
        'media_id': movieId,
        'watchlist': true,
      });

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 201) {
        showMessage('Ajouté aux films à regarder plus tard', context);
      } else {
        showMessage('Erreur lors de l\'ajout à la liste', context);
      }
    } catch (e) {
      showMessage('Erreur lors de l\'ajout à la liste', context);
    }
  }

  // Supprime un film de la liste à regarder plus tard de l'utilisateur
  Future<void> removeMovieFromWatchlist(int movieId, BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      sessionId = prefs.getString('session_id');
      accountId = prefs.getInt('account_id');

      if (sessionId == null || accountId == null) {
        throw Exception('Session ID ou Account ID est manquant');
      }

      final url = '$_baseUrl/$accountId/watchlist?api_key=${Constants.apiKey}&session_id=$sessionId';

      final body = jsonEncode({
        'media_type': 'movie',
        'media_id': movieId,
        'watchlist': false,
      });

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        showMessage('Retiré des films à regarder plus tard', context);
      } else {
        showMessage('Erreur lors du retrait de la liste', context);
      }
    } catch (e) {
      showMessage('Erreur lors du retrait de la liste', context);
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

  // Méthode pour obtenir tous les films à regarder plus tard
  Future<void> getWatchlistMovies(BuildContext context) async {
    try {
      if (sessionId == null || accountId == null) {
        throw Exception('Session ID ou Account ID est manquant');
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/$accountId/watchlist/movies?api_key=${Constants.apiKey}&session_id=$sessionId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        watchlistMovies = data['results']; // Stocker les films à regarder plus tard dans la liste
        notifyListeners(); // Notifier les auditeurs que la liste a changé
      } else {
        throw Exception('Erreur lors de la récupération des films à regarder plus tard: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('Erreur dans la méthode getWatchlistMovies: $e');
      showMessage('Erreur lors de la récupération', context);
    }
  }
}
