import 'package:flutter/material.dart';
import 'package:movie/providers/login_logout_provider.dart'; // Provider pour gérer la déconnexion
import 'package:movie/providers/navigation_provider.dart'; // Provider pour gérer la navigation
import 'package:movie/screens/accueil/home_page.dart'; // Page d'accueil
import 'package:movie/screens/mes_films/mes_films_page.dart'; // Page des films favoris
import 'package:movie/screens/recherche/type_search_page.dart'; // Page de recherche
import 'package:provider/provider.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    // Accéder au provider pour gérer l'index sélectionné de la navigation
    final navigationProvider = Provider.of<NavigationProvider>(context);
    // Accéder au provider pour gérer la déconnexion
    final loginLogoutProvider = Provider.of<LoginLogoutProvider>(context);

    // Liste des pages disponibles
    final List<Widget> pages = [
      HomePage(), // Page d'accueil
      TypeSearchPage(), // Page de recherche
      MesFilmsPage(), // Page des films favoris
    ];

    return Scaffold(
      appBar: AppBar(
        // Centrer le texte de l'AppBar
        title: const Center(
          child: Text(
            'M O V I E !',
            style: TextStyle(
              color: Colors.yellow, // Couleur du texte
              fontFamily: 'WrongDelivery', // Police personnalisée
              fontSize: 24, // Taille du texte
            ),
          ),
        ),
        backgroundColor: Colors.black, // Couleur de fond de l'AppBar
      ),
      body: Container(
        // Afficher la page correspondant à l'index sélectionné dans la barre de navigation
        child: pages[navigationProvider.selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Utiliser un type fixe pour la barre de navigation
        elevation: 0, // Supprimer l'élévation pour éviter l'ombre
        backgroundColor: Colors.transparent, // Rendre la couleur de fond transparente
        currentIndex: navigationProvider.selectedIndex, // Index de la page actuellement sélectionnée
        onTap: (index) {
          if (index < 3) {
            // Ignore l'index pour le bouton de déconnexion
            navigationProvider.setIndex(index);
          } else {
            // Appeler la méthode de déconnexion
            loginLogoutProvider.logout(context);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Recherche',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_collection_rounded),
            label: 'Mes films',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            label: 'Déconnecter',
          ),
        ],
        selectedItemColor: Colors.yellow, // Couleur de l'élément sélectionné
        unselectedItemColor: Colors.white, // Couleur des éléments non sélectionnés
      ),
    );
  }
}
