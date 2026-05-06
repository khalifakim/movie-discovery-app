import 'dart:io';

import 'package:flutter/material.dart';

// Classe StatefulWidget pour la page de détails du film
class TelechargementsDetail extends StatefulWidget {
  final int id; // Id du film
  final String originalTitle; // Titre du film
  final String overview; // Synopsis du film
  final String posterPath; // Chemin de l'image du film
  final String releaseDate; // Date de sortie du film
  final String voteAverage; // Note du film

  // Constructeur de la classe avec les paramètres requis
  TelechargementsDetail({
    required this.id,
    required this.originalTitle,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    required this.voteAverage,
  });

  @override
  State<TelechargementsDetail> createState() => _TelechargementsDetailState();
}

class _TelechargementsDetailState extends State<TelechargementsDetail> {

  // Méthode principale pour construire l'interface utilisateur
  @override
  Widget build(BuildContext context) {
    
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
                  child: Image.file(
                    File(widget.posterPath), // Chargement de l'image locale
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
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
