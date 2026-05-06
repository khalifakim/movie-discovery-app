import 'package:flutter/material.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:movie/api/api.dart';
import 'package:movie/api/constants.dart';
import 'package:movie/models/movie.dart';
import 'package:movie/providers/connection_provider.dart';
import 'package:movie/screens/accueil/detail_movie.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Api api = Api(); // Instanciation de la classe Api pour récupérer les films

  @override
  Widget build(BuildContext context) {

    // Obtention du provider de connexion pour accéder à l'état de la connexion Internet
    final connectionProvider = Provider.of<ConnectionProvider>(context);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vérifier la connexion avant d'afficher les films
            if (!connectionProvider.isConnected)
              const Center(
                child: Text(
                  'Erreur : Vérifiez votre connexion internet',
                  style: TextStyle(color: Colors.grey, fontSize: 13), // Style du message
                ),
              )
            else ...[
              // Section pour afficher les films à découvrir
              FutureBuilder<List<Movie>>(
                future: api.getUpComingMovie(), // Appel à l'API pour récupérer les films à découvrir
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator()); // Affichage d'un loader si en attente
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Erreur: ${snapshot.error}')); // Gestion des erreurs
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('Aucun film trouvé')); // Message si aucun film trouvé
                  } else {
                    return _buildSwiper(snapshot.data!); // Construction du Swiper avec les films
                  }
                },
              ),

              // Section pour afficher les films en tendance
              FutureBuilder<List<Movie>>(
                future: api.getTrendingMovie(), // Appel à l'API pour récupérer les films en tendance
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Erreur: ${snapshot.error}')); // Gestion des erreurs
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('Aucun film trouvé')); // Message si aucun film trouvé
                  } else {
                    return _buildTrendingSection(snapshot.data!); // Construction de la section des films en tendance
                  }
                },
              ),

              // Section pour afficher les films populaires
              FutureBuilder<List<Movie>>(
                future: api.getPopularMovie(), // Appel à l'API pour récupérer les films populaires
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Erreur: ${snapshot.error}')); // Gestion des erreurs
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('Aucun film trouvé')); // Message si aucun film trouvé
                  } else {
                    return _buildPopularSection(snapshot.data!); // Construction de la section des films populaires
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Méthode pour construire le Swiper avec les films à découvrir
  Widget _buildSwiper(List<Movie> movies) {
    return SizedBox(
      height: 280, // Hauteur du Swiper
      child: Swiper(
        itemCount: movies.length, // Nombre de films à afficher
        itemBuilder: (BuildContext context, int index) {
          return _buildLargeFilmItem(movies[index], context); // Construction de chaque item du Swiper
        },
        control: const SwiperControl(), // Contrôles pour naviguer dans le Swiper
        viewportFraction: 0.8, // Réduction de la taille des items voisins
        scale: 0.9, // Effet de zoom sur l'élément central
      ),
    );
  }

  // Méthode pour construire la section des films en tendance
  Widget _buildTrendingSection(List<Movie> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Alignement des éléments à gauche
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0), // Marge autour du texte
          child: Text(
            'En tendances', // Titre de la section
            style: TextStyle(color: Colors.white, fontSize: 24), // Style du texte
          ),
        ),
        SizedBox(
          height: 220, // Hauteur de la liste horizontale
          child: ListView.builder(
            scrollDirection: Axis.horizontal, // Défilement horizontal
            itemCount: movies.length, // Nombre de films à afficher
            itemBuilder: (context, index) {
              return _buildFilmItem(movies[index], context); // Construction de chaque item
            },
          ),
        ),
      ],
    );
  }

  // Méthode pour construire la section des films populaires
  Widget _buildPopularSection(List<Movie> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Alignement des éléments à gauche
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0), // Marge autour du texte
          child: Text(
            'Populaires', // Titre de la section
            style: TextStyle(color: Colors.white, fontSize: 24), // Style du texte
          ),
        ),
        SizedBox(
          height: 220, // Hauteur de la liste horizontale
          child: ListView.builder(
            scrollDirection: Axis.horizontal, // Défilement horizontal
            itemCount: movies.length, // Nombre de films à afficher
            itemBuilder: (context, index) {
              return _buildFilmItem(movies[index], context); // Construction de chaque item
            },
          ),
        ),
      ],
    );
  }

  // Méthode pour construire un élément de film agrandi avec une image
  Widget _buildLargeFilmItem(Movie movie, BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigation vers la page des détails du film lorsqu'un film est cliqué
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMovie(
              id: movie.id ?? 0, // Utiliser l'ID du film, en tant qu'int
              originalTitle: movie.originalTitle ?? '', // Titre original du film
              overview: movie.overview ?? '', // Synopsis du film
              posterPath: '${Constants.imagePath}${movie.posterPath ?? ''}', // Chemin de l'image du film
              releaseDate: movie.releaseDate ?? '', // Date de sortie du film
              voteAverage: movie.voteAverage?.toString() ?? '0.0', // Note du film
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(8), // Marge autour de chaque film
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8), // Bordures arrondies
          image: DecorationImage(
            image: NetworkImage('${Constants.imagePath}${movie.posterPath}'), // Image du film
            fit: BoxFit.cover, // Ajustement de l'image pour couvrir toute la zone
          ),
        ),
      ),
    );
  }

  // Méthode pour construire un élément de film avec une petite image
  Widget _buildFilmItem(Movie movie, BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigation vers la page des détails du film lorsqu'un film est cliqué
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMovie(
              id: movie.id ?? 0, // Utiliser l'ID du film, en tant qu'int
              originalTitle: movie.originalTitle ?? '', // Titre original du film
              overview: movie.overview ?? '', // Synopsis du film
              posterPath: '${Constants.imagePath}${movie.posterPath ?? ''}', // Chemin de l'image du film
              releaseDate: movie.releaseDate ?? '', // Date de sortie du film
              voteAverage: movie.voteAverage?.toString() ?? '0.0', // Note du film
            ),
          ),
        );
      },
      child: Container(
        width: 120, // Largeur de l'élément de film
        margin: const EdgeInsets.all(8), // Marge autour de chaque film
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8), // Bordures arrondies
              child: Image.network(
                '${Constants.imagePath}${movie.posterPath}', // Image du film
                fit: BoxFit.cover, // Ajustement de l'image pour couvrir toute la zone
                height: 160, // Hauteur de l'image
              ),
            ),
            const SizedBox(height: 8), // Espacement entre l'image et le titre
            // Affichage du titre avec troncature si nécessaire
            Text(
              movie.originalTitle ?? '', // Titre original du film
              style: const TextStyle(color: Colors.white, fontSize: 13), // Style du texte
              maxLines: 1, // Limite à une ligne
              overflow: TextOverflow.ellipsis, // Tronque si le texte est trop long
              textAlign: TextAlign.center, // Centre le texte
            ),
          ],
        ),
      ),
    );
  }
}
