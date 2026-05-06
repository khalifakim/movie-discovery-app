import 'package:flutter/material.dart';
import 'package:movie/api/constants.dart';
import 'package:movie/providers/favorite_provider.dart';
import 'package:movie/screens/accueil/detail_movie.dart';
import 'package:provider/provider.dart';

// Page pour afficher les films favoris, utilisant un StatefulWidget pour la gestion de l'état
class FilmsFavorisPage extends StatefulWidget {
  const FilmsFavorisPage({super.key});

  @override
  State<FilmsFavorisPage> createState() => FilmsFavorisPageState();
}

class FilmsFavorisPageState extends State<FilmsFavorisPage> {
  // Variable pour gérer le chargement des films favoris de manière asynchrone
  late Future<void> _futureFavoriteMovies;

  @override
  void initState() {
    super.initState();
    // Initialiser le chargement des films favoris à partir du provider des favoris
    _futureFavoriteMovies = Provider.of<FavoriteProvider>(context, listen: false)
        .getFavoriteMovies(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barre d'application avec un titre et un fond noir
      appBar: AppBar(
        title: const Text(
          'Films favoris',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      // Affichage du corps de la page avec un FutureBuilder pour gérer l'état de chargement
      body: FutureBuilder<void>(
        future: _futureFavoriteMovies,
        builder: (context, snapshot) {
          // Afficher un indicateur de chargement tant que les données sont en cours de récupération
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } 
          // Afficher un message d'erreur si une erreur survient pendant le chargement
          else if (snapshot.hasError) {
            return Center(child: Text("Erreur lors du chargement"));
          } 
          // Afficher la liste des films favoris une fois les données récupérées avec succès
          else {
            return Consumer<FavoriteProvider>(
              builder: (context, favoriteProvider, child) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  // Afficher un message si aucun film favori n'est trouvé, sinon afficher la liste
                  child: favoriteProvider.favoriteMovies.isEmpty
                      ? Center(child: Text("Aucun film trouvé"))
                      : ListView.builder(
                          itemCount: favoriteProvider.favoriteMovies.length,
                          itemBuilder: (context, index) {
                            // Récupérer les informations d'un film favori
                            final movie = favoriteProvider.favoriteMovies[index];
                            return _buildMovieRow(
                              context,
                              movie['id'],
                              '${Constants.imagePath}${movie['poster_path']}',
                              movie['title'],
                              movie['release_date'],
                              movie['overview'],
                              movie['vote_average'].toString(),
                            );
                          },
                        ),
                );
              },
            );
          }
        },
      ),
    );
  }

  // Méthode pour construire une ligne de film (affichage de chaque film dans la liste)
  Widget _buildMovieRow(BuildContext context, int movieId, String imagePath, String title, String releaseDate, String synopsis, String voteAverage) {
    // Extraire l'année de la date de sortie pour un affichage simplifié
    String year = releaseDate.split('-')[0];

    return GestureDetector(
      // Action lors du clic sur une ligne de film pour afficher les détails du film
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMovie(
              id: movieId,
              originalTitle: title,
              overview: synopsis,
              posterPath: imagePath,
              releaseDate: year,
              voteAverage: voteAverage,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Afficher une ligne avec l'image du film et ses détails
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Afficher l'image du film avec des coins arrondis
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  imagePath,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              // Afficher les informations textuelles du film (titre, année)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Afficher le titre du film
                    Text(
                      title,
                      style: const TextStyle(color: Colors.white, fontSize: 20),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Afficher l'année de sortie
                    Text(
                      year,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    // Icône de favori pour permettre la suppression d'un film de la liste des favoris
                    Consumer<FavoriteProvider>(
                      builder: (context, favoriteProvider, child) {
                        return GestureDetector(
                          onTap: () async {
                            // Afficher un indicateur de progression pendant la suppression
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => const Center(child: CircularProgressIndicator()),
                            );

                            // Supprimer le film des favoris
                            await favoriteProvider.removeMovieFromFavorites(movieId, context);

                            // Fermer la boîte de dialogue après la suppression
                            Navigator.of(context).pop();

                            // Recharger la liste des films favoris après la suppression
                            await favoriteProvider.getFavoriteMovies(context);
                          },
                          child: Icon(
                            Icons.favorite,
                            color: Colors.yellow,
                            size: 24,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
