import 'package:flutter/material.dart';
import 'package:movie/providers/login_logout_provider.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController(); // Contrôleur pour le champ de texte pour le nom d'utilisateur
  final TextEditingController _passwordController = TextEditingController(); // Contrôleur pour le champ de texte pour le mot de passe

  void _showError(String message) {
    // Affiche un message d'erreur en utilisant SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _login() async {
    // Fonction pour gérer la connexion
    final provider = Provider.of<LoginLogoutProvider>(context, listen: false); // Accéder au provider sans écouter les changements

    // Appel à la méthode login du provider
    final success = await provider.login(
      _usernameController.text,
      _passwordController.text,
      context,
    );

    if (!success) {
      _showError("Échec de la connexion."); // Affiche un message d'erreur si la connexion échoue
    }
  }

  // Méthode pour construire les champs de texte
  Widget _buildTextField(TextEditingController controller, String label, String hint, IconData icon, {bool isObscured = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextField(
        controller: controller,
        obscureText: isObscured, // Cacher le texte si nécessaire
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.black),
          hintStyle: const TextStyle(color: Colors.grey),
        ),
        style: const TextStyle(color: Colors.black), // Couleur du texte des champs
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0), // Ajoute des marges autour du contenu
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Centre le contenu verticalement
          children: [
            // Champ de texte pour le nom d'utilisateur
            _buildTextField(_usernameController, 'Nom d\'utilisateur', 'Entrez votre nom d\'utilisateur', Icons.person, isObscured: false),
            SizedBox(height: 20), // Espace entre les champs
            // Champ de texte pour le mot de passe
            _buildTextField(_passwordController, 'Mot de passe', 'Entrez votre mot de passe', Icons.lock, isObscured: true),
            SizedBox(height: 20), // Espace entre les champs et le bouton
            // Bouton de connexion
            Consumer<LoginLogoutProvider>(
              builder: (context, provider, child) {
                return provider.isLoading
                    ? CircularProgressIndicator() // Indicateur de chargement
                    : ElevatedButton(
                        onPressed: _login, // Appel de la méthode de connexion
                        child: Text('Se connecter', style: TextStyle(color: Colors.black)), // Texte du bouton
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow, // Couleur de fond du bouton
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.0), // Arrondi des coins
                          ),
                          padding: EdgeInsets.symmetric(vertical: 15.0), // Espacement interne
                          minimumSize: Size(double.infinity, 50), // Largeur minimum
                        ),
                      );
              },
            ),
          ],
        ),
      ),
    );
  }
}
