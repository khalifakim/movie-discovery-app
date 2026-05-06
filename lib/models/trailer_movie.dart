class TrailerMovie {
  final String id;
  final String key;
  final String name;
  final String type;
  final bool official;

  TrailerMovie({
    required this.id,
    required this.key,
    required this.name,
    required this.type,
    required this.official,
  });

  factory TrailerMovie.fromJson(Map<String, dynamic> json) {
    return TrailerMovie(
      id: json['id'],
      key: json['key'],
      name: json['name'],
      type: json['type'],
      official: json['official'],
    );
  }
}