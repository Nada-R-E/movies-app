import 'package:flutter_bloc/flutter_bloc.dart';

import '../domin/entities/movie_entity.dart';
import '../domin/repositories/profile_repository.dart';
import '../domin/repositories/movie_library_repository.dart';
import '../domin/use_cases/get_movie_library_use_case.dart';
import 'profile_library_state.dart';

class ProfileLibraryViewModel extends Cubit<ProfileLibraryState> {
  final MovieLibraryRepository repository;
  final GetMovieLibraryUseCase getLibrary;
  final ProfileRepository accountRepository;
  int _loadRequestId = 0;

  ProfileLibraryViewModel(
    this.repository,
    this.getLibrary,
    this.accountRepository,
  ) : super(const ProfileLibraryState()) {
    repository.changes.addListener(load);
  }

  Future<void> load() async {
    final requestId = ++_loadRequestId;
    emit(
      ProfileLibraryState(
        isLoading: true,
        watchList: state.watchList,
        history: state.history,
      ),
    );
    try {
      final library = await getLibrary();
      if (isClosed || requestId != _loadRequestId) return;
      emit(
        ProfileLibraryState(
          isLoading: false,
          watchList: library.watchList,
          history: library.history,
        ),
      );
    } catch (error) {
      final history = await repository.history();
      if (isClosed || requestId != _loadRequestId) return;
      emit(
        ProfileLibraryState(
          isLoading: false,
          history: history,
          watchListError: error.toString(),
        ),
      );
    }
  }

  Future<void> remove(MovieEntity movie) async {
    await repository.removeFromWatchList(movie.id);
    await load();
  }

  String get userName {
    final name = accountRepository.currentName.trim();
    return name.isNotEmpty
        ? name
        : (accountRepository.currentEmail.split('@').first.isNotEmpty
              ? accountRepository.currentEmail.split('@').first
              : 'Movie Lover');
  }

  Future<void> signOut() => accountRepository.signOut();

  @override
  Future<void> close() {
    repository.changes.removeListener(load);
    return super.close();
  }
}
