import 'package:dio/dio.dart';
import '../../core/network/EndPoints.dart';

class MoviesApiService {
  final Dio dio;

  MoviesApiService(this.dio);

  Future<Response> getMovies({String? queryTerm, int limit = 50}) {
    final query = <String, dynamic>{'limit': limit};
    if (queryTerm != null && queryTerm.trim().isNotEmpty) {
      query['query_term'] = queryTerm.trim();
    }
    return dio.get(EndPoints.movies, queryParameters: query);
  }

  Future<Response> getMovieDetails(int id) {
    return dio.get(
      EndPoints.movieDetails,
      queryParameters: {'movie_id': id, 'with_images': true, 'with_cast': true},
    );
  }

  Future<Response> getSuggestions(int id) {
    return dio.get(EndPoints.suggestions, queryParameters: {'movie_id': id});
  }
}
