import '../entities/movie_entity.dart';
import '../repositories/movie_library_repository.dart';

class GetMovieLibraryUseCase {
  final MovieLibraryRepository repository;

  GetMovieLibraryUseCase(this.repository);

  Future<({List<MovieEntity> watchList, List<MovieEntity> history})>
  call() async {
    final results = await Future.wait([
      repository.watchList(),
      repository.history(),
    ]);
    return (watchList: results[0], history: results[1]);
  }
}
