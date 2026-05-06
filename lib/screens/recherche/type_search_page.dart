import 'package:flutter/material.dart';
import 'package:movie/screens/recherche/page_recherche/cast_crew_search_page.dart';
import 'package:movie/screens/recherche/page_recherche/genre_year_search_page.dart';
import 'package:movie/screens/recherche/page_recherche/title_search_page.dart';

class TypeSearchPage extends StatefulWidget {
  const TypeSearchPage({super.key});

  @override
  State<TypeSearchPage> createState() => _TypeSearchPageState();
}

class _TypeSearchPageState extends State<TypeSearchPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0), // Ajout d'une marge autour du contenu
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Centre verticalement le contenu
          children: [
            // Bouton "Rechercher par titre du film"
            _buildOptionButton(
              icon: Icons.search,
              text: 'Par titre du film',
              onTap: () {
                // Navigation vers la page 'telechargement.dart'
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TitleSearchPage()),
                );
              },
            ),
            const SizedBox(height: 20), // Espacement vertical entre les boutons
            // Bouton "Rechercher par acteur ou réalisateur"
            _buildOptionButton(
              icon: Icons.search,
              text: 'Par acteur ou réalisateur',
              onTap: () {
                // Navigation vers la page 'AregarderPlustard'
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CastCrewSearchPage()),
                );
              },
            ),
            const SizedBox(height: 20), // Espacement vertical entre les boutons
            // Bouton "Rechercher par genre ou année"
            _buildOptionButton(
              icon: Icons.search,
              text: 'Par genre ou année',
              onTap: () {
                // Navigation vers la page 'AregarderPlustard'
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GenreYearSearchPage()),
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
