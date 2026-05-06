import 'package:flutter/material.dart';
import 'package:movie/api/constants.dart';
import 'package:movie/screens/accueil/detail_movie.dart';
import 'package:provider/provider.dart';
import 'package:movie/api/api.dart';
import 'package:movie/providers/search_provider.dart';

class TitleSearchPage extends StatefulWidget {
  const TitleSearchPage({super.key});

  @override
  State<TitleSearchPage> createState() => _TitleSearchPageState();
}

class _TitleSearchPageState extends State<TitleSearchPage> {
  final TextEditingController titleController = TextEditingController();

  void _searchMovie(BuildContext context) async {
    Provider.of<SearchProvider>(context, listen: false).setLoading(true);

    try {
      Api api = Api();
      final results = await api.searchMovieByTitle(titleController.text);
      Provider.of<SearchProvider>(context, listen: false).setSearchResults(results);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de recherche')),
      );
    } finally {
      Provider.of<SearchProvider>(context, listen: false).setLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<SearchProvider>(context).isLoading;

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
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildTextField(titleController, 'Recherche par titre', 'Titre du film...', Icons.search),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => _searchMovie(context),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.black,
                  backgroundColor: Colors.yellow,
                ),
                child: Text('Rechercher'),
              ),
              const SizedBox(height: 10),
              if (isLoading)
                const CircularProgressIndicator()
              else
                _buildResultsList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextField(
        controller: controller,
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

  Widget _buildResultsList() {
    final searchResults = Provider.of<SearchProvider>(context).searchResults;

    if (searchResults.isEmpty) {
      return const Text(
        'Aucun résultat trouvé',
        style: TextStyle(color: Colors.grey),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final movie = searchResults[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: _buildMovieRow(
            context,
            movie.posterPath != null && movie.posterPath!.isNotEmpty
                ? '${Constants.imagePath}${movie.posterPath}'
                : 'assets/images/default_placeholder.png',
            movie.originalTitle ?? 'Titre inconnu',
            movie.releaseDate != null && movie.releaseDate!.isNotEmpty
                ? movie.releaseDate!.substring(0, 4)
                : 'Année inconnue',
            movie, // Pass the movie object to build row
          ),
        );
      },
    );
  }

  // Ajout de la navigation lors du clic sur un film
  Widget _buildMovieRow(BuildContext context, String imagePath, String title, String year, dynamic movie) {
    return GestureDetector(
      onTap: () {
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
                );
              },
            ),
          ),
          const SizedBox(width: 10),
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
    );
  }
}
