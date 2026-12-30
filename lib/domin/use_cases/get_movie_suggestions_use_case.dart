import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/domin/repositories/movies_repository.dart';

class GetMovieSuggestionsUseCase {
  final MoviesRepository repo;

  GetMovieSuggestionsUseCase(this.repo);

  Future<List<MovieEntity>> call(int id) => repo.getSuggestions(id);
}
