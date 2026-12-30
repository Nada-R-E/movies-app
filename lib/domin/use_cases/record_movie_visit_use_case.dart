import '../entities/movie_entity.dart';
import '../repositories/movie_library_repository.dart';

class RecordMovieVisitUseCase {
  final MovieLibraryRepository repository;

  RecordMovieVisitUseCase(this.repository);

  Future<void> call(MovieEntity movie) => repository.recordVisit(movie);
}
