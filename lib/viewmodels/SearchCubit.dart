import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/errors/error_handler.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/domin/use_cases/get_movies_use_case.dart';
import 'package:movie_app/viewmodels/search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final GetMoviesUseCase useCase;
  SearchCubit(this.useCase) : super(SearchInitial());

  List<MovieEntity> allMovies = [];
  Timer? _debounce;
  int _requestId = 0;

  Future<void> getMovies() async {
    if (allMovies.isNotEmpty) {
      emit(SearchSuccess(allMovies));
      return;
    }
    final requestId = ++_requestId;
    emit(SearchLoading());
    try {
      final movies = await useCase.call();
      if (isClosed || requestId != _requestId) return;
      allMovies = movies;
      emit(SearchSuccess(movies));
    } catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(SearchError(ErrorHandler.handle(error).message));
    }
  }

  void searchMovies(String text) {
    _debounce?.cancel();
    final query = text.trim();
    if (query.isEmpty) {
      ++_requestId;
      if (allMovies.isNotEmpty) {
        emit(SearchSuccess(allMovies));
      } else {
        getMovies();
      }
      return;
    }

    final requestId = ++_requestId;
    emit(SearchLoading());
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final movies = await useCase.call(queryTerm: query);
        if (isClosed || requestId != _requestId) return;
        emit(SearchSuccess(movies));
      } catch (error) {
        if (isClosed || requestId != _requestId) return;
        emit(SearchError(ErrorHandler.handle(error).message));
      }
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
