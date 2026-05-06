import 'package:flutter/material.dart';
import 'package:movie/api/constants.dart';
import 'package:movie/screens/home.dart';
import 'package:movie/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Importation de la bibliothèque pour stocker des données persistantes
import 'package:http/http.dart' as http; // Pour les requêtes HTTP
import 'dart:convert'; // Pour la manipulation JSON

class LoginLogoutProvider with ChangeNotifier {
  bool _isAuthenticated = false; // État d'authentification
  bool _isLoading = false; // État de chargement

  bool get isAuthenticated => _isAuthenticated; // Getter pour l'état d'authentification
  bool get isLoading => _isLoading; // Getter pour l'état de chargement

  Future<void> checkAuthentication() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionId = prefs.getString('session_id');
    _isAuthenticated = sessionId != null; // Met à jour l'état d'authentification
    notifyListeners(); // Notifie les listeners du changement d'état
  }

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('session_id'); // Supprimer l'identifiant de session de SharedPreferences
    await prefs.remove('account_id'); // Supprimer l'identifiant de compte de SharedPreferences
    _isAuthenticated = false; // Met à jour l'état d'authentification
    notifyListeners(); // Notifie les listeners du changement d'état

    // Rediriger l'utilisateur vers l'écran de connexion après la déconnexion
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  Future<bool> login(String username, String password, BuildContext context) async {
    _isLoading = true; // Démarrer le chargement
    notifyListeners(); // Notifier les listeners

    try {
      // Étape 1: Créer un token de demande
      final tokenResponse = await http.get(Uri.parse(
        'https://api.themoviedb.org/3/authentication/token/new?api_key=${Constants.apiKey}',
      ));

      if (tokenResponse.statusCode == 200) {
        final tokenData = jsonDecode(tokenResponse.body);
        final requestToken = tokenData['request_token'];

        // Étape 2: Valider le token avec le username/password
        final validationResponse = await http.post(
          Uri.parse('https://api.themoviedb.org/3/authentication/token/validate_with_login?api_key=${Constants.apiKey}'),
          body: jsonEncode({
            "username": username,
            "password": password,
            "request_token": requestToken
          }),
          headers: {'Content-Type': 'application/json'},
        );

        if (validationResponse.statusCode == 200) {
          // Étape 3: Créer une session
          final sessionResponse = await http.post(
            Uri.parse('https://api.themoviedb.org/3/authentication/session/new?api_key=${Constants.apiKey}'),
            body: jsonEncode({"request_token": requestToken}),
            headers: {'Content-Type': 'application/json'},
          );

          if (sessionResponse.statusCode == 200) {
            final sessionData = jsonDecode(sessionResponse.body);
            final sessionId = sessionData['session_id'];

            // Étape 4: Récupérer le account_id
            final accountResponse = await http.get(Uri.parse(
              'https://api.themoviedb.org/3/account?api_key=${Constants.apiKey}&session_id=$sessionId',
            ));

            if (accountResponse.statusCode == 200) {
              final accountData = jsonDecode(accountResponse.body);
              final accountId = accountData['id'];

              // Stocker le session_id et le account_id avec SharedPreferences
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('session_id', sessionId);
              await prefs.setInt('account_id', accountId);

              _isAuthenticated = true; // Met à jour l'état d'authentification
              notifyListeners(); // Notifie les listeners du changement d'état

              // Rediriger vers la page d'accueil après une connexion réussie
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => Home()),
              );

              return true; // Connexion réussie
            } else {
              return false; // Échec de la récupération du compte
            }
          } else {
            return false; // Échec de la création de la session
          }
        } else {
          return false; // Nom d'utilisateur ou mot de passe incorrect
        }
      } else {
        return false; // Échec de la création du token
      }
    } catch (e) {
      print("Erreur : $e"); // Afficher l'erreur dans la console
      return false; // Erreur lors de la connexion
    } finally {
      _isLoading = false; // Arrêter le chargement
      notifyListeners(); // Notifier les listeners
    }
  }
}
