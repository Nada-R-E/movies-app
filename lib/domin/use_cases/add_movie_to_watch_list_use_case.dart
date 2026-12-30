import '../entities/movie_entity.dart';
import '../repositories/movie_library_repository.dart';

class AddMovieToWatchListUseCase {
  final MovieLibraryRepository repository;

  AddMovieToWatchListUseCase(this.repository);

  Future<void> call(MovieEntity movie) => repository.addToWatchList(movie);
}
