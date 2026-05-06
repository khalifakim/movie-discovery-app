import 'package:flutter/material.dart';
import 'package:movie/api/api.dart';
import 'package:movie/api/constants.dart';
import 'package:movie/db/db_helper_critiques.dart';
import 'package:movie/models/comment.dart';
import 'package:movie/models/trailer_movie.dart';
import 'package:movie/providers/aregarder_plustard_provider.dart';
import 'package:movie/providers/favorite_provider.dart';
import 'package:movie/providers/telechargements_provider.dart';
import 'package:movie/screens/accueil/bande_annonce.dart';
import 'package:movie/models/cast_crew_movie.dart';
import 'package:provider/provider.dart';

// Classe StatefulWidget pour la page de détails du film
class DetailMovie extends StatefulWidget {
  final int id; // Id du film
  final String originalTitle; // Titre du film
  final String overview; // Synopsis du film
  final String posterPath; // Chemin de l'image du film
  final String releaseDate; // Date de sortie du film
  final String voteAverage; // Note du film

  // Constructeur de la classe avec les paramètres requis
  DetailMovie({
    required this.id,
    required this.originalTitle,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    required this.voteAverage,
  });

  @override
  State<DetailMovie> createState() => _DetailMovieState();
}

class _DetailMovieState extends State<DetailMovie> {
  late Future<List<CastCrewMovie>> castCrewMovieFuture; // Future pour les crédits du film
  late Future<List<TrailerMovie>> trailerMovieFuture; // Future pour les bandes annonces

  final TextEditingController _commentController = TextEditingController(); // Contrôleur pour le champ de saisie
  final DBHelperCritiques _databaseHelper = DBHelperCritiques(); // Instance de DBHelperCritiques
  List<Comment> _comments = []; // Liste pour stocker les commentaires

  @override
  void initState() {
    super.initState();
    // Charger les crédits et les critiques du film en utilisant l'API
    castCrewMovieFuture = Api().getCastCrewMovie(widget.id);
    trailerMovieFuture = Api().getTrailerMovie(widget.id); // Charger les bandes annonces ici
    _loadComments(); // Charger les commentaires lors de l'initialisation
  }

  // Méthode pour charger les commentaires depuis la base de données
  Future<void> _loadComments() async {
    _comments = await _databaseHelper.getComments(widget.id);
    setState(() {}); // Mettre à jour l'état pour afficher les commentaires
  }

  // Méthode pour enregistrer le commentaire
  Future<void> _addComment() async {
    if (_commentController.text.isNotEmpty) {
      final newComment = Comment(filmId: widget.id, text: _commentController.text);
      await _databaseHelper.insertComment(newComment);
      _commentController.clear(); // Effacer le champ de saisie
      _loadComments(); // Recharger les commentaires
    }
  }

  // Méthode principale pour construire l'interface utilisateur
  @override
  Widget build(BuildContext context) {

    final telechargementsProvider = Provider.of<TelechargementsProvider>(context, listen: false);
    
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.originalTitle,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); // Bouton pour revenir à l'écran précédent
          },
        ),
        actions: <Widget>[
          // Affichage de l'icône favoris avec couleur selon l'état
          Consumer<FavoriteProvider>(
            builder: (context, favoriteProvider, child) {
              return FutureBuilder<bool>(
                future: favoriteProvider.isMovieFavorited(widget.id, context), // Appel asynchrone
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    // Afficher un indicateur de chargement pendant que le Future est en cours
                    return CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    // Gérer les erreurs
                    return Icon(Icons.error); // Ou tout autre widget d'erreur
                  } else {
                    // On obtient la valeur booléenne
                    final isFavorited = snapshot.data ?? false; // Valeur par défaut en cas de null

                    return IconButton(
                      icon: Icon(
                        isFavorited ? Icons.favorite : Icons.favorite_border,
                        color: isFavorited ? Colors.yellow : Colors.white,
                      ),
                      onPressed: () async {
                        // Ajouter ou retirer le film des favoris ici
                        await favoriteProvider.toggleMovieFavorited(widget.id, context);
                      },
                    );
                  }
                },
              );
            },
          ),
          // Gestion de l'icône à regarder plus tard
          Consumer<ARegarderPlusTardProvider>(
            builder: (context, aRegarderPlusTardProvider, child) {
              return FutureBuilder<bool>(
                future: aRegarderPlusTardProvider.isMovieInWatchlist(widget.id, context),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Icon(Icons.error);
                  } else {
                    final isToWatchLater = snapshot.data ?? false;

                    return IconButton(
                      icon: Icon(
                        isToWatchLater ? Icons.bookmark : Icons.bookmark_border,
                        color: isToWatchLater ? Colors.yellow : Colors.white,
                      ),
                      onPressed: () async {
                        await aRegarderPlusTardProvider.toggleMovieWatchlist(widget.id, context);
                      },
                    );
                  }
                },
              );
            },
          ),
          // Icône téléchargement
          IconButton(
            icon: const Icon(Icons.download_rounded, color: Colors.white),
            onPressed: () {
              telechargementsProvider.telechargerFilm(
                context,
                widget.id,
                widget.originalTitle,
                widget.overview,
                widget.posterPath,
                widget.releaseDate,
                widget.voteAverage,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Affichage de l'image du film
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: Image.network(
                    '${Constants.imagePath}/${widget.posterPath}', // URL de l'image provenant de l'API
                    width: MediaQuery.of(context).size.width,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Note du film et étoiles
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.voteAverage, // Affichage de la note du film
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  const SizedBox(width: 5),
                  const Icon(Icons.star, color: Colors.yellow, size: 24), // Icône étoile
                ],
              ),
              const SizedBox(height: 10),

              Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.yellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextButton.icon(
                    onPressed: () async {
                      List<TrailerMovie> trailers = await trailerMovieFuture; // Attendre la liste des bandes annonces
                      if (trailers.isNotEmpty) {
                        // Vérifier si des bandes annonces existent
                        String trailerKey = trailers.first.key; // Obtenir la clé de la première bande annonce
                        // Naviguer vers la page de la bande annonce
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BandeAnnoncePage(trailerKey: trailerKey), // Passer la clé à la page de bande annonce
                          ),
                        );
                      } else {
                        // Gérer le cas où il n'y a pas de bande annonce
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Aucune bande annonce disponible')),
                        );
                      }
                    },
                    icon: const Icon(Icons.play_circle_filled, color: Colors.black),
                    label: const Text(
                      "Bande Annonce",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),

              // Affichage du titre du film
              Center(
                child: Text(
                  widget.originalTitle,
                  style: const TextStyle(
                    color: Colors.yellow,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Affichage de l'année
              Text(
                "Année : ${widget.releaseDate}",
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 10),

              // Affichage du synopsis
              Container(
                width: MediaQuery.of(context).size.width,
                child: Text(
                  widget.overview,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
              const SizedBox(height: 30),

              // Section pour le casting
              const SizedBox(height: 20),
              const Text(
                "Cast",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              FutureBuilder<List<CastCrewMovie>>(
                future: castCrewMovieFuture, // Future pour obtenir les crédits
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator(); // Indicateur de chargement
                  } else if (snapshot.hasError) {
                    return Text('Erreur: ${snapshot.error}'); // Affichage d'une erreur
                  } else if (snapshot.hasData) {
                    List<CastCrewMovie> castCrewMovies = snapshot.data!;
                    List<Widget> castWidgets = castCrewMovies
                        .where((person) => person.nameCast != null)
                        .map((actor) => _buildCard(
                            actor.nameCast ?? 'Nom indisponible',
                            actor.profilePathCast ?? ''))
                        .toList();

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0), // Espace ajouté
                        child: Row(
                          children: castWidgets.map((widget) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0), // Espace entre les cartes
                              child: widget,
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  } else {
                    return const Text("Aucun acteur disponible."); // Message si aucun casting
                  }
                },
              ),
              const SizedBox(height: 10),

              // Section pour l'équipe de réalisation
              const Text(
                "Crew",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              FutureBuilder<List<CastCrewMovie>>(
                future: castCrewMovieFuture, // Utilisation du même Future pour obtenir l'équipe
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator(); // Indicateur de chargement
                  } else if (snapshot.hasError) {
                    return Text('Erreur: ${snapshot.error}'); // Affichage d'une erreur
                  } else if (snapshot.hasData) {
                    List<CastCrewMovie> crewMovies = snapshot.data!;
                    List<Widget> crewWidgets = crewMovies
                        .where((person) => person.nameCrew != null)
                        .map((crew) => _buildCard(
                            crew.nameCrew ?? 'Nom indisponible',
                            crew.profilePathCrew ?? ''))
                        .toList();

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0), // Espace ajouté
                        child: Row(
                          children: crewWidgets.map((widget) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0), // Espace entre les cartes
                              child: widget,
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  } else {
                    return const Text("Aucune équipe disponible."); // Message si aucune équipe
                  }
                },
              ),
              const SizedBox(height: 30),

              // Ligne de séparation
              Container(
                height: 1,
                color: Colors.white,
                margin: const EdgeInsets.symmetric(vertical: 20),
              ),

              // Section des commentaires
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Critiques",
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      // Appeler la méthode pour supprimer tous les commentaires
                      await _deleteAllComments();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Affichage des commentaires
              for (var comment in _comments)
                _buildComment(comment.text), // Affichage du commentaire
              const SizedBox(height: 10),

              // Champ de saisie de commentaire
              Container(
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                child: TextField(
                  controller: _commentController, // Contrôleur du champ de saisie
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Écrivez vos critiques ici...",
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Bouton pour enregistrer le commentaire
              Center(
                child: Container(
                  decoration: BoxDecoration(color: Colors.yellow, borderRadius: BorderRadius.circular(10)),
                  child: TextButton.icon(
                    onPressed: _addComment, // Appel de la méthode pour ajouter un commentaire
                    icon: const Icon(Icons.comment, color: Colors.black),
                    label: const Text("Enregistrer", style: TextStyle(color: Colors.black)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Méthode pour supprimer tous les commentaires associés à l'ID du film
  Future<void> _deleteAllComments() async {
    await _databaseHelper.deleteAllComments(widget.id); // Méthode pour supprimer les commentaires
    _loadComments(); // Recharger les commentaires pour mettre à jour l'affichage
  }

  // Méthode pour construire une carte pour les acteurs et l'équipe
  Widget _buildCard(String name, String profilePath) {
    return Container(
      width: 100, // Largeur de la carte
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Image.network(
              // Essayer de charger l'image depuis le réseau
              '${Constants.imagePath}/$profilePath',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              // Si l'image ne peut pas être chargée, afficher l'image par défaut
              errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                return Image.asset(
                  'assets/images/default_profile.jpg', // Image par défaut si l'image réseau échoue
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                );
              },
            ),
          ),
          const SizedBox(height: 5),
          // Affichage du nom de l'acteur ou du membre de l'équipe avec un style tronqué
          Container(
            child: Text(
              name,
              style: const TextStyle(color: Colors.white, fontSize: 10),
              maxLines: 1, // Limite à une ligne
              overflow: TextOverflow.ellipsis, // Tronque si le texte est trop long
            ),
          ),
        ],
      ),
    );
  }

  // Méthode pour construire un widget de commentaire
  Widget _buildComment(String comment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(comment, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}
