import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/errors/error_handler.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/domin/use_cases/get_movies_use_case.dart';
import 'movies_state.dart';

class MoviesCubit extends Cubit<MoviesState> {
  final GetMoviesUseCase useCase;
  MoviesCubit(this.useCase) : super(MoviesInitial());

  List<MovieEntity> _allMovies = [];
  String selectedGenre = 'All';
  String searchText = '';
  bool _isLoaded = false;

  Future<void> getMovies() async {
    if (_isLoaded) {
      _emitSuccess();
      return;
    }
    emit(MoviesLoading());
    try {
      _allMovies = await useCase.call();
      _isLoaded = true;
      _emitSuccess();
    } catch (error) {
      emit(MoviesError(ErrorHandler.handle(error).message));
    }
  }

  void changeGenre(String genre) {
    selectedGenre = genre;
    _emitSuccess();
  }

  void searchMovies(String text) {
    searchText = text;
    _emitSuccess();
  }

  void _emitSuccess() {
    emit(
      MoviesSuccess(
        movies: filteredMovies,
        genres: ['All', ..._extractGenres(_allMovies)],
        selectedGenre: selectedGenre,
      ),
    );
  }

  List<MovieEntity> get filteredMovies {
    var filtered = _allMovies;
    if (selectedGenre != 'All') {
      filtered = filtered
          .where((movie) => movie.genres.contains(selectedGenre))
          .toList();
    }
    if (searchText.isNotEmpty) {
      filtered = filtered
          .where(
            (movie) =>
                movie.title.toLowerCase().contains(searchText.toLowerCase()),
          )
          .toList();
    }
    return filtered;
  }

  List<String> _extractGenres(List<MovieEntity> movies) {
    return movies.expand((movie) => movie.genres).toSet().toList();
  }
}
