import '../services/movies_api_service.dart';

class MoviesRemoteDataSource {
  final MoviesApiService api;

  MoviesRemoteDataSource(this.api);

  Future<dynamic> getMovies({String? queryTerm}) async {
    final response = await api.getMovies(queryTerm: queryTerm);
    return response.data;
  }

  Future<dynamic> getMovieDetails(int id) async {
    final response = await api.getMovieDetails(id);
    return response.data;
  }

  Future<dynamic> getSuggestions(int id) async {
    final response = await api.getSuggestions(id);
    return response.data;
  }
}
