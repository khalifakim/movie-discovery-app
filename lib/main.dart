import 'package:flutter/material.dart'; // Importation de la bibliothèque Flutter pour créer l'interface utilisateur
import 'package:movie/providers/aregarder_plustard_provider.dart';
import 'package:movie/providers/connection_provider.dart';
import 'package:movie/providers/favorite_provider.dart'; // Importation du provider pour gérer les films favoris
import 'package:movie/providers/navigation_provider.dart'; // Importation du provider pour gérer la navigation entre les écrans
import 'package:movie/providers/search_provider.dart'; // Importation du provider pour gérer les fonctionnalités de recherche
import 'package:movie/providers/login_logout_provider.dart'; // Importation du provider pour gérer l'authentification
import 'package:movie/providers/telechargements_provider.dart';
import 'package:provider/provider.dart'; // Importation de la bibliothèque Provider pour la gestion de l'état de l'application
import 'screens/home.dart'; // Importation de l'écran principal de l'application (Home)
import 'screens/login_screen.dart'; // Importation de l'écran de connexion

void main() {
  // Fonction principale qui démarre l'application
  runApp(
    MultiProvider(
      // Utilisation de MultiProvider pour gérer plusieurs fournisseurs d'état
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationProvider()), // Création du fournisseur pour la navigation
        ChangeNotifierProvider(create: (_) => SearchProvider()), // Création du fournisseur pour la recherche
        ChangeNotifierProvider(create: (_) => LoginLogoutProvider()), // Création du fournisseur pour la gestion de l'authentification
        ChangeNotifierProvider(create: (_) => FavoriteProvider()), // Création du fournisseur pour les films favoris
        ChangeNotifierProvider(create: (_) => ARegarderPlusTardProvider()), // Création du fournisseur pour les films à regarder plus tard
        ChangeNotifierProvider(create: (_) => TelechargementsProvider()), // Création du fournisseur pour le téléchargement des films
        ChangeNotifierProvider(create: (_) => ConnectionProvider()), // Création du fournisseur pour la vérification de la connexion internet
      ],
      child: const MyApp(), // Lancement de l'application avec MyApp comme widget racine
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key}); // Constructeur de MyApp avec une clé optionnelle

  @override
  _MyAppState createState() => _MyAppState(); // Créer l'état de MyApp
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Appeler checkAuthentication lors de l'initialisation
    Future.delayed(Duration.zero, () {
      Provider.of<LoginLogoutProvider>(context, listen: false).checkAuthentication();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Méthode de construction de l'interface utilisateur
    return MaterialApp(
      title: 'MOVIE !',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.yellow,
        fontFamily: 'Harabara',
      ),
      home: Consumer<LoginLogoutProvider>(
        builder: (context, loginLogoutProvider, child) {
          return loginLogoutProvider.isAuthenticated ? const Home() : LoginScreen();
        },
      ),
    );
  }
}
