class CastCrewMovie {
  String? nameCast; // Nom de l'acteur
  String? profilePathCast; // Chemin vers le profil de l'acteur
  String? nameCrew; // Nom de l'équipe
  String? profilePathCrew; // Chemin vers le profil de l'équipe

  CastCrewMovie({
    this.nameCast,
    this.nameCrew,
    this.profilePathCast,
    this.profilePathCrew,
  });

  factory CastCrewMovie.fromJson(Map<String, dynamic> json) {
    return CastCrewMovie(
      nameCast: json['cast'] ['name'],
      profilePathCast: json['cast'] ['profile_path'],
      nameCrew: json['crew'] ['name'],
      profilePathCrew: json['crew'] ['profile_path'],
    );
  }
}
