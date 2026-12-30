import 'package:flutter/foundation.dart';

import '../entities/movie_entity.dart';

abstract class MovieLibraryRepository {
  ValueListenable<int> get changes;
  Future<List<MovieEntity>> watchList();
  Future<List<MovieEntity>> history();
  Future<void> addToWatchList(MovieEntity movie);
  Future<void> removeFromWatchList(int movieId);
  Future<void> recordVisit(MovieEntity movie);
}
