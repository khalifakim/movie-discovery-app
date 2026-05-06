class Genre {
  int? id; 
  String? name; 

  Genre({
    required this.id,
    required this.name,
  });

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      id: json['id'],
      name: json['name'],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Genre && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
