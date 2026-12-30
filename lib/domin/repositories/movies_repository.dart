import 'package:movie_app/domin/entities/movie_details_entity.dart';
import '../entities/movie_entity.dart';

abstract class MoviesRepository {
  Future<List<MovieEntity>> getMovies({String? queryTerm});
  Future<MovieDetailsEntity> getMovieDetails(int id);
  Future<List<MovieEntity>> getSuggestions(int id);
}
