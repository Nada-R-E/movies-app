import 'package:dio/dio.dart';

import '../../domin/entities/movie_entity.dart';

class RouteMoviesApi {
  RouteMoviesApi._();

  static const baseUrl = 'https://route-movie-apis.vercel.app/';
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  static Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      'auth/login',
      data: {'email': email.trim(), 'password': password},
    );
    final body = _asMap(response.data);
    final data = body['data'];
    final token = data is String
        ? data
        : data is Map
        ? data['token'] as String?
        : null;
    if (token == null || token.isEmpty) {
      throw const FormatException('The Route API login response had no token.');
    }
    return token;
  }

  static Future<String> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
    required int avatarId,
  }) async {
    await _dio.post(
      'auth/register',
      data: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'confirmPassword': confirmPassword,
        'phone': phone.trim(),
        'avaterId': avatarId,
      },
    );
    return login(email: email, password: password);
  }

  static Future<List<MovieEntity>> getFavorites(String token) async {
    final response = await _dio.get(
      'favorites/all',
      options: _authorized(token),
    );
    final data = _asMap(response.data)['data'];
    if (data is! List) return const [];
    return data.whereType<Map>().map((item) {
      final movie = Map<String, dynamic>.from(item);
      return MovieEntity(
        id: int.tryParse('${movie['movieId'] ?? ''}') ?? 0,
        title: movie['name'] as String? ?? '',
        imageUrl: movie['imageURL'] as String? ?? '',
        rating: (movie['rating'] as num?)?.toDouble() ?? 0,
        genres: const [],
        year: int.tryParse('${movie['year'] ?? ''}') ?? 0,
      );
    }).where((movie) => movie.id != 0).toList();
  }

  static Future<void> addFavorite(String token, MovieEntity movie) async {
    await _dio.post(
      'favorites/add',
      data: {
        'movieId': movie.id.toString(),
        'name': movie.title,
        'rating': movie.rating,
        'imageURL': movie.imageUrl,
        'year': movie.year.toString(),
      },
      options: _authorized(token),
    );
  }

  static Future<void> removeFavorite(String token, int movieId) async {
    await _dio.delete(
      'favorites/remove/$movieId',
      options: _authorized(token),
    );
  }

  static Future<bool> isFavorite(String token, int movieId) async {
    final response = await _dio.get(
      'favorites/is-favorite/$movieId',
      options: _authorized(token),
    );
    return _asMap(response.data)['data'] == true;
  }

  static Options _authorized(String token) =>
      Options(headers: {'Authorization': 'Bearer $token'});

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is! Map) {
      throw const FormatException('The Route API returned invalid data.');
    }
    return Map<String, dynamic>.from(value);
  }
}