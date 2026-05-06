import 'dart:io'; // Import pour utiliser File
import 'package:flutter/material.dart';
import 'package:movie/providers/telechargements_provider.dart';
import 'package:movie/screens/mes_films/telechargements_detail.dart';
import 'package:provider/provider.dart';

class TelechargesPage extends StatefulWidget {
  const TelechargesPage({super.key});

  @override
  State<TelechargesPage> createState() => _TelechargesPageState();
}

class _TelechargesPageState extends State<TelechargesPage> {
  @override
  void initState() {
    super.initState();
    Provider.of<TelechargementsProvider>(context, listen: false).getFilmsTelecharges();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Téléchargements',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<TelechargementsProvider>(
        builder: (context, telechargementsProvider, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: telechargementsProvider.filmsTelecharges.isEmpty
                ? const Center(child: Text("Aucun film téléchargé"))
                : ListView.builder(
                    itemCount: telechargementsProvider.filmsTelecharges.length,
                    itemBuilder: (context, index) {
                      final movie = telechargementsProvider.filmsTelecharges[index];
                      return _buildMovieRow(
                        context,
                        movie.id,
                        movie.posterPath, // Chemin local de l'image
                        movie.originalTitle,
                        movie.releaseDate,
                        movie.overview,
                        movie.voteAverage.toString(),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }

  Widget _buildMovieRow(
      BuildContext context,
      int movieId,
      String imagePath, // Chemin local de l'image
      String title,
      String releaseDate,
      String synopsis,
      String voteAverage) {
    String year = releaseDate.split('-')[0];

    return GestureDetector(
      onTap: () {
        // Navigation vers TelechargementsDetail en passant les informations du film
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TelechargementsDetail(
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.file(
                  File(imagePath), // Utilisation de File pour charger l'image locale
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.broken_image,
                      color: Colors.grey,
                      size: 80,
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
                      style: const TextStyle(color: Colors.white, fontSize: 20),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      year,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () async {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => const Center(child: CircularProgressIndicator()),
                        );

                        await Provider.of<TelechargementsProvider>(context, listen: false).removeFilmTelecharge(movieId);
                        Navigator.of(context).pop();
                        await Provider.of<TelechargementsProvider>(context, listen: false).getFilmsTelecharges();
                      },
                      child: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 24,
                      ),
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
