class MovieData {
  final int id;
  final String originalTitle;
  final String overview;
  final String posterPath;
  final String releaseDate;
  final String voteAverage;

  MovieData({
    required this.id,
    required this.originalTitle,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    required this.voteAverage,
  });

  // Convertir un objet `MovieData` en Map pour l'insertion dans SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'originalTitle': originalTitle,
      'overview': overview,
      'posterPath': posterPath,
      'releaseDate': releaseDate,
      'voteAverage': voteAverage,
    };
  }

  // Convertir une Map en `MovieData` (lecture depuis SQLite)
  factory MovieData.fromMap(Map<String, dynamic> map) {
    return MovieData(
      id: map['id'],
      originalTitle: map['originalTitle'],
      overview: map['overview'],
      posterPath: map['posterPath'],
      releaseDate: map['releaseDate'],
      voteAverage: map['voteAverage'],
    );
  }
}
