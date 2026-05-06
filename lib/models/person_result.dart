import 'package:movie/models/movie.dart';

class PersonResult {
  int? id; // Id de la personne
  String? name; // Nom de l'acteur ou réalisateur
  List<Movie>? knownFor; // Films associés à cette personne

  PersonResult({this.id, this.name, this.knownFor});

  factory PersonResult.fromJson(Map<String, dynamic> json) {
    return PersonResult(
      id: json['id'],
      name: json['name'],
      knownFor: (json['known_for'] as List)
          .map((item) => Movie.fromJson(item))
          .toList(),
    );
  }
}
