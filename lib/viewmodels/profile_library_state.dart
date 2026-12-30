import '../domin/entities/movie_entity.dart';

class ProfileLibraryState {
  final bool isLoading;
  final List<MovieEntity> watchList;
  final List<MovieEntity> history;
  final String? watchListError;

  const ProfileLibraryState({
    this.isLoading = true,
    this.watchList = const [],
    this.history = const [],
    this.watchListError,
  });
}
