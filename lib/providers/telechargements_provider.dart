import 'dart:io';
import 'package:flutter/material.dart';
import 'package:movie/db/db_helper_download.dart';
import 'package:movie/models/movie_data.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class TelechargementsProvider extends ChangeNotifier {
  final DbHelperDownload dbHelper = DbHelperDownload();

  List<MovieData> filmsTelecharges = [];

  Future<void> telechargerFilm(
    BuildContext context,
    int id,
    String originalTitle,
    String overview,
    String posterPath,
    String releaseDate,
    String voteAverage,
  ) async {
    try {
      // Télécharger et sauvegarder l'affiche localement
      String localPosterPath = await _downloadPoster(posterPath);

      // Créer un objet MovieData avec les informations nécessaires
      final movieData = MovieData(
        id: id,
        originalTitle: originalTitle,
        overview: overview,
        posterPath: localPosterPath, // Utilisation du chemin local de l'affiche
        releaseDate: releaseDate,
        voteAverage: voteAverage,
      );

      // Enregistrer le film dans la base de données SQLite
      await dbHelper.insertMovie(movieData);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Film téléchargé avec succès')),
      );

      notifyListeners();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors du téléchargement : $e')),
      );
    }
  }

  Future<String> _downloadPoster(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/posters/${url.split('/').last}';
      final file = File(filePath);
      await file.create(recursive: true);
      await file.writeAsBytes(response.bodyBytes);
      return file.path; // Retourne le chemin local
    } else {
      throw Exception('Erreur lors du téléchargement de l\'affiche');
    }
  }

  Future<void> getFilmsTelecharges() async {
    filmsTelecharges = await dbHelper.getAllMovies();
    notifyListeners();
  }

  Future<void> removeFilmTelecharge(int movieId) async {
    try {
      await dbHelper.deleteMovie(movieId);
      await getFilmsTelecharges();
      notifyListeners();
    } catch (e) {
      print('Erreur lors de la suppression du film : $e');
    }
  }
}
