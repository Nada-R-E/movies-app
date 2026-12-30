import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/errors/error_handler.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/domin/use_cases/add_movie_to_watch_list_use_case.dart';
import 'package:movie_app/domin/use_cases/record_movie_visit_use_case.dart';
import 'package:movie_app/domin/use_cases/get_movie_details_use_case.dart';
import 'package:movie_app/domin/use_cases/get_movie_suggestions_use_case.dart';
import 'movie_details_state.dart';

class MovieDetailsCubit extends Cubit<MovieDetailsState> {
  final GetMovieDetailsUseCase getMovieDetails;
  final GetMovieSuggestionsUseCase getSuggestions;
  final AddMovieToWatchListUseCase addMovieToWatchList;
  final RecordMovieVisitUseCase recordMovieVisit;

  MovieDetailsCubit(
    this.getMovieDetails,
    this.getSuggestions,
    this.addMovieToWatchList,
    this.recordMovieVisit,
  ) : super(MovieDetailsInitial());

  Future<void> addToWatchList(MovieEntity movie) => addMovieToWatchList(movie);

  Future<void> recordVisit(MovieEntity movie) => recordMovieVisit(movie);

  Future<void> loadMovieDetails(int id) async {
    emit(MovieDetailsLoading());
    try {
      final movie = await getMovieDetails.call(id);
      var suggestions = <MovieEntity>[];
      try {
        suggestions = await getSuggestions.call(id);
      } catch (_) {
        // Suggestions are optional; keep the details screen available if they fail.
      }
      emit(MovieDetailsSuccess(movie, suggestions));
    } catch (error) {
      emit(MovieDetailsError(ErrorHandler.handle(error).message));
    }
  }
}
