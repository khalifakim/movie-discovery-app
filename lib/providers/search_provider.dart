import 'package:flutter/material.dart';
import 'package:movie/models/movie.dart';
import 'package:movie/models/genre.dart';

class SearchProvider with ChangeNotifier {
  Genre? selectedGenre; // Genre sélectionné
  List<Movie> _searchResults = []; // Liste des résultats de recherche
  List<Genre> _genres = []; // Liste des genres récupérés
  bool _isLoading = false; // État de chargement

  List<Movie> get searchResults => _searchResults;
  List<Genre> get genres => _genres; // Getter pour les genres
  bool get isLoading => _isLoading; // Getter pour l'état de chargement

  // Méthode pour mettre à jour l'état de chargement
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Méthode pour mettre à jour les résultats de recherche
  void setSearchResults(List<Movie> results) {
    _searchResults = results;
    notifyListeners();
  }

  // Méthode pour mettre à jour le genre sélectionné
  void setSelectedGenre(Genre? genre) {
    selectedGenre = genre;
    notifyListeners();
  }

  // Méthode pour mettre à jour la liste des genres
  void setGenres(List<Genre> newGenres) {
    _genres = newGenres;
    notifyListeners();
  }
}

