import 'package:flutter/foundation.dart';

import '../../domin/entities/movie_entity.dart';
import '../../domin/repositories/movie_library_repository.dart';
import '../movie_library_store.dart';

class MovieLibraryRepositoryImpl implements MovieLibraryRepository {
  @override
  ValueListenable<int> get changes => MovieLibraryStore.changes;

  @override
  Future<List<MovieEntity>> watchList() => MovieLibraryStore.watchList();

  @override
  Future<List<MovieEntity>> history() => MovieLibraryStore.history();

  @override
  Future<void> addToWatchList(MovieEntity movie) =>
      MovieLibraryStore.addToWatchList(movie);

  @override
  Future<void> removeFromWatchList(int movieId) =>
      MovieLibraryStore.removeFromWatchList(movieId);

  @override
  Future<void> recordVisit(MovieEntity movie) =>
      MovieLibraryStore.recordVisit(movie);
}
