import 'package:flutter/material.dart';
import 'package:movie/screens/mes_films/aregarder_plustard.dart';
import 'package:movie/screens/mes_films/films_favoris.dart';
import 'package:movie/screens/mes_films/telechargements.dart';

class MesFilmsPage extends StatefulWidget {
  const MesFilmsPage({super.key});

  @override
  State<MesFilmsPage> createState() => _MesFilmsPageState();
}

class _MesFilmsPageState extends State<MesFilmsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0), // Ajout d'une marge autour du contenu
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Centre verticalement le contenu
          children: [
            // Bouton "Films favoris"
            _buildOptionButton(
              icon: Icons.favorite,
              text: 'Films favoris',
              onTap: () {
                // Navigation vers la page 'film_favoris.dart'
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FilmsFavorisPage()),
                );
              },
            ),
            const SizedBox(height: 20), // Espacement vertical entre les boutons
            // Bouton "À regarde plus tard"
            _buildOptionButton(
              icon: Icons.bookmark,
              text: 'À regarder plus tard',
              onTap: () {
                // Navigation vers la page 'aregarder_plustard.dart'
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ARegarderPlusTardPage()),
                );
              },
            ),
            const SizedBox(height: 20), // Espacement vertical entre les boutons
            // Bouton "Téléchargements"
            _buildOptionButton(
              icon: Icons.download,
              text: 'Téléchargements',
              onTap: () {
                // Navigation vers la page 'telechargements.dart'
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TelechargesPage()),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Méthode pour construire un bouton d'option avec un icône et un texte
  Widget _buildOptionButton({required IconData icon, required String text, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity, // Le bouton occupe toute la largeur disponible
      child: ElevatedButton(
        onPressed: onTap, // Gère le clic
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.yellow, // Couleur de fond jaune
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15), // Ajout de padding
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start, // Alignement à gauche du contenu du bouton
          children: [
            Icon(icon, color: Colors.black), // Icône
            const SizedBox(width: 10), // Espacement horizontal
            Expanded( // Utilisez Expanded pour ajuster le texte
              child: Text(
                text,
                style: const TextStyle(color: Colors.black, fontSize: 18), // Style du texte
                overflow: TextOverflow.ellipsis, // Évite le débordement
                maxLines: 1, // Limite le texte à une seule ligne
              ),
            ),
          ],
        ),
      ),
    );
  }
}
