import 'package:movie_app/api/data_sources/movies_remote_data.dart';

import 'package:movie_app/domin/entities/movie_details_entity.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/domin/repositories/movies_repository.dart';

class MoviesRepositoryImpl implements MoviesRepository {
  final MoviesRemoteDataSource remote;

  MoviesRepositoryImpl(this.remote);

  static const _cacheDuration = Duration(minutes: 2);
  List<MovieEntity>? _cachedMovies;
  DateTime? _cacheTime;
  Future<List<MovieEntity>>? _pendingMovies;

  @override
  Future<List<MovieEntity>> getMovies({String? queryTerm}) async {
    final query = queryTerm?.trim();
    if (query != null && query.isNotEmpty) {
      final response = await remote.getMovies(queryTerm: query);
      return _moviesFromResponse(response);
    }

    final cached = _cachedMovies;
    final cachedAt = _cacheTime;
    if (cached != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt) < _cacheDuration) {
      return List.unmodifiable(cached);
    }
    final pending = _pendingMovies;
    if (pending != null) return pending;

    final request = _fetchMovies();
    _pendingMovies = request;
    try {
      final movies = await request;
      _cachedMovies = movies;
      _cacheTime = DateTime.now();
      return movies;
    } finally {
      _pendingMovies = null;
    }
  }

  Future<List<MovieEntity>> _fetchMovies() async {
    final response = await remote.getMovies();
    return _moviesFromResponse(response);
  }

  @override
  Future<MovieDetailsEntity> getMovieDetails(int id) async {
    final response = await remote.getMovieDetails(id);
    final data = _dataFromResponse(response);
    final rawMovie = data['movie'];
    if (rawMovie is! Map) {
      throw const FormatException(
        'Movie details were missing from the response.',
      );
    }
    final movie = Map<String, dynamic>.from(rawMovie);
    final cast = movie['cast'];

    return MovieDetailsEntity(
      id: (movie['id'] as num?)?.toInt() ?? id,
      title: movie['title'] as String? ?? '',
      imageUrl:
          movie['background_image_original'] as String? ??
          movie['background_image'] as String? ??
          movie['medium_cover_image'] as String? ??
          '',
      rating: (movie['rating'] as num?)?.toDouble() ?? 0,
      description:
          movie['description_full'] as String? ??
          movie['description_intro'] as String? ??
          '',
      year: (movie['year'] as num?)?.toInt() ?? 0,
      runtime: (movie['runtime'] as num?)?.toInt() ?? 0,
      genres: _stringList(movie['genres']),
      posterUrl:
          movie['large_cover_image'] as String? ??
          movie['medium_cover_image'] as String? ??
          '',
      screenshotUrls: [
        movie['large_screenshot_image1'],
        movie['large_screenshot_image2'],
        movie['large_screenshot_image3'],
      ].whereType<String>().where((url) => url.isNotEmpty).toList(),
      castNames: cast is List
          ? cast
                .whereType<Map>()
                .map((person) => person['name'])
                .whereType<String>()
                .where((name) => name.isNotEmpty)
                .toList()
          : const [],
    );
  }

  @override
  Future<List<MovieEntity>> getSuggestions(int id) async {
    final response = await remote.getSuggestions(id);
    return _moviesFromResponse(response);
  }

  List<MovieEntity> _moviesFromResponse(dynamic response) {
    final rawMovies = _dataFromResponse(response)['movies'];
    if (rawMovies != null && rawMovies is! List) {
      throw const FormatException(
        'The movie list response had an invalid format.',
      );
    }
    final movies = rawMovies as List? ?? const [];
    return movies.map((item) {
      if (item is! Map) {
        throw const FormatException('A movie item had an invalid format.');
      }
      final movie = Map<String, dynamic>.from(item);
      return MovieEntity(
        id: (movie['id'] as num?)?.toInt() ?? 0,
        title: movie['title'] as String? ?? '',
        imageUrl:
            movie['large_cover_image'] as String? ??
            movie['medium_cover_image'] as String? ??
            '',
        rating: (movie['rating'] as num?)?.toDouble() ?? 0,
        genres: _stringList(movie['genres']),
        year: (movie['year'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value.whereType<String>().toList();
  }

  Map<String, dynamic> _dataFromResponse(dynamic response) {
    if (response is! Map) {
      throw const FormatException(
        'The movie service returned an invalid response.',
      );
    }
    final root = Map<String, dynamic>.from(response);
    if (root['status'] != 'ok') {
      throw FormatException(
        root['status_message'] as String? ??
            'The movie service returned an error.',
      );
    }
    final data = root['data'];
    if (data is! Map) {
      throw const FormatException(
        'The movie service response was missing data.',
      );
    }
    return Map<String, dynamic>.from(data);
  }
}
