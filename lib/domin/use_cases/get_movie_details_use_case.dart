import 'package:movie_app/domin/entities/movie_details_entity.dart';
import 'package:movie_app/domin/repositories/movies_repository.dart';

class GetMovieDetailsUseCase {
  final MoviesRepository repo;

  GetMovieDetailsUseCase(this.repo);

  Future<MovieDetailsEntity> call(int id) {
    return repo.getMovieDetails(id);
  }
}
