class ReviewsMovie {
  String? name; // Nom de l'auteur
  String? content; // Contenu de sa critique

  ReviewsMovie({
    this.name,
    this.content,
  });

  factory ReviewsMovie.fromJson(Map<String, dynamic> json) {
    return ReviewsMovie(
      name: json['results'] ['author'],
      content: json['results'] ['content'],
    );
  }
}
