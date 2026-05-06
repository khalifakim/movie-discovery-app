import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class BandeAnnoncePage extends StatefulWidget {
  final String trailerKey;

  const BandeAnnoncePage({super.key, required this.trailerKey});

  @override
  _BandeAnnoncePageState createState() => _BandeAnnoncePageState();
}

class _BandeAnnoncePageState extends State<BandeAnnoncePage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.trailerKey, // Utiliser la clé pour l'ID de la vidéo
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bande Annonce',
          style: TextStyle(color: Colors.white), // Couleur blanche pour le titre
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white), // Couleur blanche pour le bouton de retour
      ),
      body: Center( // Centrer le contenu de l'écran
        child: YoutubePlayer(
          controller: _controller,
          showVideoProgressIndicator: true,
          onReady: () {
            // Actions à effectuer lorsque le player est prêt
          },
        ),
      ),
    );
  }
}
