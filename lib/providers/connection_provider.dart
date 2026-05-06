import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectionProvider with ChangeNotifier {
  bool _isConnected = true;

  bool get isConnected => _isConnected;

  ConnectionProvider() {
    _checkConnection();
    // Écoutez les changements de connexion
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      // Vous pouvez obtenir le résultat de la première connexion
      _isConnected = results.isNotEmpty && results.first != ConnectivityResult.none;
      notifyListeners(); // Notifier les auditeurs du changement
    });
  }

  Future<void> _checkConnection() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    _isConnected = connectivityResult != ConnectivityResult.none;
    notifyListeners(); // Notifier les auditeurs
  }
}
