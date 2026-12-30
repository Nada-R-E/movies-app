class MovieEntity {
  final int id;
  final String title;
  final String imageUrl;
  final double rating;
  final List<String> genres;
  final int year;

  MovieEntity({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.rating,
    required this.genres,
    this.year = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'imageUrl': imageUrl,
    'rating': rating,
    'genres': genres,
    'year': year,
  };

  factory MovieEntity.fromJson(Map<String, dynamic> json) => MovieEntity(
    id: json['id'] as int,
    title: json['title'] as String? ?? '',
    imageUrl: json['imageUrl'] as String? ?? '',
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    genres: (json['genres'] as List<dynamic>? ?? const []).cast<String>(),
    year: (json['year'] as num?)?.toInt() ?? 0,
  );
}