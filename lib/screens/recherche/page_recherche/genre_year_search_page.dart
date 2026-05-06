import 'package:flutter/material.dart';
import 'package:movie/api/constants.dart';
import 'package:provider/provider.dart'; // Provider pour la gestion d'état
import 'package:movie/api/api.dart'; // API pour interagir avec TMDB
import 'package:movie/models/genre.dart'; // Modèle Genre
import 'package:movie/models/movie.dart'; // Modèle Movie
import 'package:movie/providers/search_provider.dart'; // Provider pour la recherche
import 'package:movie/screens/accueil/detail_movie.dart'; // Page de détails

// Page de recherche de films par genre et année
class GenreYearSearchPage extends StatefulWidget {
  const GenreYearSearchPage({super.key});

  @override
  State<GenreYearSearchPage> createState() => _GenreYearSearchPageState();
}

class _GenreYearSearchPageState extends State<GenreYearSearchPage> {
  final TextEditingController yearController = TextEditingController(); // Contrôleur pour l'année

  @override
  void initState() {
    super.initState();
    _fetchGenres(); // Charge les genres disponibles dès le démarrage
  }

  // Méthode pour récupérer les genres depuis l'API
  Future<void> _fetchGenres() async {
    try {
      Api api = Api();
      List<Genre> genres = await api.getGenres(); // Appel API pour les genres
      Provider.of<SearchProvider>(context, listen: false).setGenres(genres); // Mise à jour des genres dans le provider
    } catch (e) {
      print('Erreur lors de la récupération des genres: $e');
    }
  }

  // Méthode pour rechercher des films en fonction du genre et de l'année
  Future<void> _searchMovies(BuildContext context) async {
    final String year = yearController.text.trim(); // Récupère l'année saisie
    final String genreId = Provider.of<SearchProvider>(context, listen: false).selectedGenre?.id?.toString() ?? ''; // Récupère l'ID du genre sélectionné

    // Vérifie si l'année saisie est valide
    if (year.isNotEmpty && int.tryParse(year) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer une année valide.')), // Affiche un message d'erreur
      );
      return;
    }

    // Vérifie si aucun filtre n'est appliqué
    if (year.isEmpty && genreId.isEmpty) {
      Provider.of<SearchProvider>(context, listen: false).setSearchResults([]); // Réinitialise les résultats de recherche
      return;
    }

    Api api = Api();
    Provider.of<SearchProvider>(context, listen: false).setLoading(true); // Indique que la recherche est en cours

    try {
      // Appel API pour rechercher les films
      List<Movie> movies = await api.searchMoviesByGenreAndYear(genreId, year);
      // Filtre les films par année si nécessaire
      if (year.isNotEmpty) {
        movies = movies.where((movie) => movie.releaseDate?.contains(year) == true).toList();
      }
      Provider.of<SearchProvider>(context, listen: false).setSearchResults(movies); // Mise à jour des résultats de recherche
    } finally {
      Provider.of<SearchProvider>(context, listen: false).setLoading(false); // Indique que la recherche est terminée
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = Provider.of<SearchProvider>(context); // Récupère le provider de recherche

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Recherche de films',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildDropdownButton(searchProvider), // Construction du bouton déroulant pour les genres
            const SizedBox(height: 10),
            _buildTextField(yearController, 'Année', 'Entrez l\'année...', Icons.calendar_today), // Champ de texte pour l'année
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                await _searchMovies(context); // Recherche des films au clic sur le bouton
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: Colors.yellow,
              ),
              child: const Text('Rechercher'),
            ),
            const SizedBox(height: 20),
            _buildMovieResults(searchProvider), // Construction des résultats des films
          ],
        ),
      ),
    );
  }

  // Construction du bouton déroulant pour sélectionner un genre
  Widget _buildDropdownButton(SearchProvider searchProvider) {
    final selectedGenre = searchProvider.selectedGenre; // Récupère le genre sélectionné
    final List<Genre> allGenres = [
      Genre(id: null, name: 'Aucun genre'),
      ...searchProvider.genres, // Récupère tous les genres
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Genre>(
          isExpanded: true,
          hint: const Text(
            'Sélectionner un genre',
            style: TextStyle(color: Colors.grey),
          ),
          value: selectedGenre,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
          onChanged: (Genre? newValue) {
            searchProvider.setSelectedGenre(newValue); // Mise à jour du genre sélectionné
          },
          items: allGenres.map((Genre genre) {
            return DropdownMenuItem<Genre>(
              value: genre,
              child: Text(genre.name ?? 'Nom inconnu', style: const TextStyle(color: Colors.black)),
            );
          }).toList(),
          dropdownColor: Colors.white,
        ),
      ),
    );
  }

  // Construction du champ de texte pour l'année
  Widget _buildTextField(TextEditingController controller, String label, String hint, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.black),
          hintStyle: const TextStyle(color: Colors.grey),
        ),
        style: const TextStyle(color: Colors.black),
      ),
    );
  }

  // Construction des résultats de recherche de films
  Widget _buildMovieResults(SearchProvider searchProvider) {
    if (searchProvider.isLoading) {
      return const Center(child: CircularProgressIndicator()); // Indicateur de chargement
    }

    if (searchProvider.searchResults.isEmpty) {
      return const Text('Aucun film trouvé.', style: TextStyle(color: Colors.black)); // Message lorsque aucun film n'est trouvé
    }

    return Expanded(
      child: ListView.builder(
        itemCount: searchProvider.searchResults.length, // Nombre de résultats
        itemBuilder: (context, index) {
          final movie = searchProvider.searchResults[index]; // Récupère le film actuel
          return _buildMovieRow(
            context,
            '${Constants.imagePath}${movie.posterPath ?? ''}',
            movie.originalTitle ?? 'Titre inconnu',
            movie.releaseDate?.substring(0, 4) ?? 'Date inconnue',
            movie,
          );
        },
      ),
    );
  }

  // Construction d'une ligne pour afficher les informations d'un film
  Widget _buildMovieRow(BuildContext context, String imagePath, String title, String year, dynamic movie) {
    return GestureDetector(
      onTap: () {
        // Navigation vers la page de détails du film au clic
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMovie(
              id: movie.id,
              originalTitle: movie.originalTitle ?? 'Titre inconnu',
              overview: movie.overview ?? 'Synopsis indisponible',
              posterPath: movie.posterPath ?? '',
              releaseDate: movie.releaseDate ?? 'Date inconnue',
              voteAverage: movie.voteAverage.toString(),
            ),
          ),
        );
      },
      child: Padding( // Ajout d'un padding pour espacer les films
        padding: const EdgeInsets.only(bottom: 16.0), // Espace vertical entre les films
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.network(
                imagePath,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    'assets/images/default_placeholder.png',
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ); // Image par défaut en cas d'erreur de chargement
                },
              ),
            ),
            const SizedBox(width: 10), // Espace entre l'image et le titre
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    year,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
