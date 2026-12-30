import 'package:movie_app/domin/entities/movie_details_entity.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';

abstract class MovieDetailsState {}

class MovieDetailsInitial extends MovieDetailsState {}

class MovieDetailsLoading extends MovieDetailsState {}

class MovieDetailsSuccess extends MovieDetailsState {
  final MovieDetailsEntity movie;
  final List<MovieEntity> suggestions;

  MovieDetailsSuccess(this.movie, this.suggestions);
}

class MovieDetailsError extends MovieDetailsState {
  final String message;

  MovieDetailsError(this.message);
}
