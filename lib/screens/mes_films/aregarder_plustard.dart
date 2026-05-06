import 'package:flutter/material.dart';
import 'package:movie/api/constants.dart';
import 'package:movie/providers/aregarder_plustard_provider.dart';
import 'package:movie/screens/accueil/detail_movie.dart';
import 'package:provider/provider.dart';

// Page pour afficher les films à regarder plus tard, utilisant un StatefulWidget pour la gestion de l'état
class ARegarderPlusTardPage extends StatefulWidget {
  const ARegarderPlusTardPage({super.key});

  @override
  State<ARegarderPlusTardPage> createState() => ARegarderPlusTardPageState();
}

class ARegarderPlusTardPageState extends State<ARegarderPlusTardPage> {
  // Variable pour gérer le chargement des films à regarder plus tard de manière asynchrone
  late Future<void> _futureWatchlistMovies;

  @override
  void initState() {
    super.initState();
    // Initialiser le chargement des films à regarder plus tard à partir du provider de la watchlist
    _futureWatchlistMovies = Provider.of<ARegarderPlusTardProvider>(context, listen: false)
        .getWatchlistMovies(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barre d'application avec un titre et un fond noir
      appBar: AppBar(
        title: const Text(
          'À regarder plus tard',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      // Affichage du corps de la page avec un FutureBuilder pour gérer l'état de chargement
      body: FutureBuilder<void>(
        future: _futureWatchlistMovies,
        builder: (context, snapshot) {
          // Afficher un indicateur de chargement tant que les données sont en cours de récupération
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } 
          // Afficher un message d'erreur si une erreur survient pendant le chargement
          else if (snapshot.hasError) {
            return Center(child: Text("Erreur lors du chargement"));
          } 
          // Afficher la liste des films à regarder plus tard une fois les données récupérées avec succès
          else {
            return Consumer<ARegarderPlusTardProvider>(
              builder: (context, watchlistProvider, child) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  // Afficher un message si aucun film à regarder plus tard n'est trouvé, sinon afficher la liste
                  child: watchlistProvider.watchlistMovies.isEmpty
                      ? Center(child: Text("Aucun film trouvé"))
                      : ListView.builder(
                          itemCount: watchlistProvider.watchlistMovies.length,
                          itemBuilder: (context, index) {
                            // Récupérer les informations d'un film à regarder plus tard
                            final movie = watchlistProvider.watchlistMovies[index];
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
                    // Icône de bookmark pour permettre la suppression d'un film de la liste à regarder plus tard
                    Consumer<ARegarderPlusTardProvider>(
                      builder: (context, watchlistProvider, child) {
                        return GestureDetector(
                          onTap: () async {
                            // Afficher un indicateur de progression pendant la suppression
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => const Center(child: CircularProgressIndicator()),
                            );

                            // Supprimer le film de la liste à regarder plus tard
                            await watchlistProvider.removeMovieFromWatchlist(movieId, context);

                            // Fermer la boîte de dialogue après la suppression
                            Navigator.of(context).pop();

                            // Recharger la liste des films à regarder plus tard après la suppression
                            await watchlistProvider.getWatchlistMovies(context);
                          },
                          child: Icon(
                            Icons.bookmark, // Utilisation de l'icône bookmark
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
