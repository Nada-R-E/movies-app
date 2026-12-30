import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/services/route_movies_api.dart';
import '../domin/entities/movie_entity.dart';

class MovieLibraryStore {
  MovieLibraryStore._();

  static final ValueNotifier<int> changes = ValueNotifier<int>(0);
  static const _historyPrefix = 'movie_history_';
  static const _tokenPrefix = 'route_api_token_';
  static const _watchListPrefix = 'movie_watch_list_';
  static const _hiddenWatchListPrefix = 'hidden_movie_watch_list_';

  static String get _userKey =>
      FirebaseAuth.instance.currentUser?.uid ?? 'guest';
  static String get _historyKey => '$_historyPrefix$_userKey';
  static String get _tokenKey => '$_tokenPrefix$_userKey';
  static String get _watchListKey => '$_watchListPrefix$_userKey';
  static String get _hiddenWatchListKey => '$_hiddenWatchListPrefix$_userKey';

  static Future<void> saveApiToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    changes.value++;
  }

  static Future<String?> _apiToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<List<MovieEntity>> watchList() async {
    final token = await _apiToken();
    final localMovies = await _readLocalWatchList();
    final hiddenIds = await _hiddenWatchListIds();
    if (token == null || token.isEmpty) {
      return localMovies
          .where((movie) => !hiddenIds.contains(movie.id))
          .toList();
    }
    try {
      final remoteMovies = await RouteMoviesApi.getFavorites(
        token,
      ).timeout(const Duration(seconds: 3));
      final latestLocalMovies = await _readLocalWatchList();
      final latestHiddenIds = await _hiddenWatchListIds();
      return _mergeMovies(
        remoteMovies,
        latestLocalMovies,
      ).where((movie) => !latestHiddenIds.contains(movie.id)).toList();
    } catch (_) {
      final latestLocalMovies = await _readLocalWatchList();
      final latestHiddenIds = await _hiddenWatchListIds();
      if (latestLocalMovies.isNotEmpty) {
        return latestLocalMovies
            .where((movie) => !latestHiddenIds.contains(movie.id))
            .toList();
      }
      rethrow;
    }
  }

  static Future<bool> isSaved(int movieId) async {
    final movies = await watchList();
    return movies.any((movie) => movie.id == movieId);
  }

  static Future<void> toggleWatchList(MovieEntity movie) async {
    if (await isSaved(movie.id)) {
      await removeFromWatchList(movie.id);
    } else {
      await addToWatchList(movie);
    }
  }

  static Future<void> addToWatchList(MovieEntity movie) async {
    final localMovies = await _readLocalWatchList();
    localMovies.removeWhere((savedMovie) => savedMovie.id == movie.id);
    localMovies.insert(0, movie);
    await _saveLocalWatchList(localMovies);
    final hiddenIds = await _hiddenWatchListIds();
    hiddenIds.remove(movie.id);
    await _saveHiddenWatchListIds(hiddenIds);

    final token = await _apiToken();
    if (token != null && token.isNotEmpty) {
      unawaited(_syncFavorite(token, movie));
    }
    changes.value++;
  }

  static Future<void> removeFromWatchList(int movieId) async {
    final localMovies = await _readLocalWatchList();
    localMovies.removeWhere((movie) => movie.id == movieId);
    await _saveLocalWatchList(localMovies);
    final hiddenIds = await _hiddenWatchListIds();
    hiddenIds.add(movieId);
    await _saveHiddenWatchListIds(hiddenIds);

    final token = await _apiToken();
    if (token != null && token.isNotEmpty) {
      unawaited(_syncFavoriteRemoval(token, movieId));
    }
    changes.value++;
  }

  static Future<List<MovieEntity>> history() => _readHistory();

  static Future<void> recordVisit(MovieEntity movie) async {
    final movies = await _readHistory();
    movies.removeWhere((item) => item.id == movie.id);
    movies.insert(0, movie);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _historyKey,
      movies.take(30).map((item) => jsonEncode(item.toJson())).toList(),
    );
    changes.value++;
  }

  static Future<List<MovieEntity>> _readHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final rows = prefs.getStringList(_historyKey) ?? const <String>[];
    return rows
        .map(
          (row) =>
              MovieEntity.fromJson(jsonDecode(row) as Map<String, dynamic>),
        )
        .toList();
  }

  static Future<List<MovieEntity>> _readLocalWatchList() async {
    final prefs = await SharedPreferences.getInstance();
    final rows = prefs.getStringList(_watchListKey) ?? const <String>[];
    return rows
        .map(
          (row) =>
              MovieEntity.fromJson(jsonDecode(row) as Map<String, dynamic>),
        )
        .toList();
  }

  static Future<void> _saveLocalWatchList(List<MovieEntity> movies) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _watchListKey,
      movies.map((movie) => jsonEncode(movie.toJson())).toList(),
    );
  }

  static Future<Set<int>> _hiddenWatchListIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_hiddenWatchListKey) ?? const <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
  }

  static Future<void> _saveHiddenWatchListIds(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _hiddenWatchListKey,
      ids.map((id) => id.toString()).toList(),
    );
  }

  static List<MovieEntity> _mergeMovies(
    List<MovieEntity> remoteMovies,
    List<MovieEntity> localMovies,
  ) {
    final moviesById = <int, MovieEntity>{};
    for (final movie in [...remoteMovies, ...localMovies]) {
      moviesById[movie.id] = movie;
    }
    return moviesById.values.toList();
  }

  static Future<void> _syncFavorite(String token, MovieEntity movie) async {
    try {
      final savedMovies = await RouteMoviesApi.getFavorites(token);
      if (!savedMovies.any((savedMovie) => savedMovie.id == movie.id)) {
        await RouteMoviesApi.addFavorite(token, movie);
      }
    } catch (_) {
      // The local copy remains available if the API is unavailable.
    }
  }

  static Future<void> _syncFavoriteRemoval(String token, int movieId) async {
    try {
      await RouteMoviesApi.removeFavorite(token, movieId);
      final hiddenIds = await _hiddenWatchListIds();
      hiddenIds.remove(movieId);
      await _saveHiddenWatchListIds(hiddenIds);
    } catch (_) {
      // Keep the movie hidden locally until the remote delete succeeds.
    }
  }
}
