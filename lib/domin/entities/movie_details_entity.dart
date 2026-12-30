class MovieDetailsEntity {
  final int id;
  final String title;
  final String imageUrl;
  final double rating;
  final String description;
  final int year;
  final int runtime;
  final List<String> genres;
  final String posterUrl;
  final List<String> screenshotUrls;
  final List<String> castNames;

  MovieDetailsEntity({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.rating,
    required this.description,
    required this.year,
    required this.runtime,
    required this.genres,
    required this.posterUrl,
    required this.screenshotUrls,
    required this.castNames,
  });
}
