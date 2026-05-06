class Movie {
  int? id; // Id du film
  String? originalTitle; // Titre original du film
  String? overview; // Résumé du film
  String? posterPath; // Chemin vers l'affiche du film
  String? releaseDate; // Date de sortie du film
  double? voteAverage; // Moyenne des votes du film

  Movie({
    this.id,
    this.originalTitle,
    this.overview,
    this.posterPath,
    this.releaseDate,
    this.voteAverage,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      originalTitle: json['original_title'],
      overview: json['overview'],
      posterPath: json['poster_path'],
      releaseDate: json['release_date'],
      voteAverage: (json['vote_average'] as num?)?.toDouble(), // Convertir en double
    );
  }
}
