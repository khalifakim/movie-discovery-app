class Comment {
  final int filmId; // ID du film
  final String text; // Texte du commentaire

  Comment({required this.filmId, required this.text});

  // Convertir un commentaire en map pour l'insertion dans la base de données
  Map<String, dynamic> toMap() {
    return {
      'filmId': filmId,
      'text': text,
    };
  }
}
