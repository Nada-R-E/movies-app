import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:movie_app/core/network/dio_factory.dart';
import 'package:movie_app/api/services/movies_api_service.dart';
import 'package:movie_app/api/data_sources/movies_remote_data.dart';
import 'package:movie_app/domin/repositories/movies_repository.dart';
import 'package:movie_app/data/repositories/movies_repository_impl.dart';
import 'package:movie_app/data/repositories/movie_library_repository_impl.dart';
import 'package:movie_app/data/repositories/auth_repository_impl.dart';
import 'package:movie_app/data/repositories/profile_repository_impl.dart';
import 'package:movie_app/domin/repositories/auth_repository.dart';
import 'package:movie_app/domin/repositories/profile_repository.dart';
import 'package:movie_app/domin/repositories/movie_library_repository.dart';
import 'package:movie_app/domin/use_cases/add_movie_to_watch_list_use_case.dart';
import 'package:movie_app/domin/use_cases/get_movie_library_use_case.dart';
import 'package:movie_app/domin/use_cases/register_user_use_case.dart';
import 'package:movie_app/domin/use_cases/update_profile_name_use_case.dart';
import 'package:movie_app/domin/use_cases/send_password_reset_email_use_case.dart';
import 'package:movie_app/domin/use_cases/sign_in_use_case.dart';
import 'package:movie_app/domin/use_cases/record_movie_visit_use_case.dart';
import 'package:movie_app/domin/use_cases/get_movies_use_case.dart';
import 'package:movie_app/domin/use_cases/get_movie_details_use_case.dart';
import 'package:movie_app/domin/use_cases/get_movie_suggestions_use_case.dart';
import 'package:movie_app/viewmodels/SearchCubit.dart';
import 'package:movie_app/viewmodels/explore_cubit.dart';
import 'package:movie_app/viewmodels/movies_cubit.dart';
import 'package:movie_app/viewmodels/movie_details_cubit.dart';
import 'package:movie_app/viewmodels/profile_library_view_model.dart';
import 'package:movie_app/viewmodels/register_view_model.dart';
import 'package:movie_app/viewmodels/profile_edit_view_model.dart';
import 'package:movie_app/viewmodels/password_reset_view_model.dart';
import 'package:movie_app/viewmodels/login_view_model.dart';

final sl = GetIt.instance;

Future<void> setup() async {
  sl.registerLazySingleton<Dio>(() => DioFactory.getDio());

  sl.registerLazySingleton<MoviesApiService>(() => MoviesApiService(sl()));

  sl.registerLazySingleton<MoviesRemoteDataSource>(
    () => MoviesRemoteDataSource(sl()),
  );

  sl.registerLazySingleton<MoviesRepository>(() => MoviesRepositoryImpl(sl()));
  sl.registerLazySingleton<MovieLibraryRepository>(
    () => MovieLibraryRepositoryImpl(),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(FirebaseAuth.instance),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(FirebaseAuth.instance),
  );

  sl.registerLazySingleton<GetMoviesUseCase>(() => GetMoviesUseCase(sl()));

  sl.registerLazySingleton<GetMovieDetailsUseCase>(
    () => GetMovieDetailsUseCase(sl()),
  );

  sl.registerLazySingleton<GetMovieSuggestionsUseCase>(
    () => GetMovieSuggestionsUseCase(sl()),
  );
  sl.registerLazySingleton<GetMovieLibraryUseCase>(
    () => GetMovieLibraryUseCase(sl()),
  );
  sl.registerLazySingleton<AddMovieToWatchListUseCase>(
    () => AddMovieToWatchListUseCase(sl()),
  );
  sl.registerLazySingleton<RecordMovieVisitUseCase>(
    () => RecordMovieVisitUseCase(sl()),
  );
  sl.registerLazySingleton<RegisterUserUseCase>(
    () => RegisterUserUseCase(sl()),
  );
  sl.registerLazySingleton<UpdateProfileNameUseCase>(
    () => UpdateProfileNameUseCase(sl()),
  );
  sl.registerLazySingleton<SendPasswordResetEmailUseCase>(
    () => SendPasswordResetEmailUseCase(sl()),
  );
  sl.registerLazySingleton<SignInUseCase>(() => SignInUseCase(sl()));

  sl.registerFactory<MoviesCubit>(() => MoviesCubit(sl()));

  sl.registerFactory<SearchCubit>(() => SearchCubit(sl()));

  sl.registerFactory<ExploreMoviesCubit>(() => ExploreMoviesCubit(sl()));

  sl.registerFactory<MovieDetailsCubit>(
    () => MovieDetailsCubit(sl(), sl(), sl(), sl()),
  );
  sl.registerFactory<ProfileLibraryViewModel>(
    () => ProfileLibraryViewModel(sl(), sl(), sl()),
  );
  sl.registerFactory<RegisterViewModel>(() => RegisterViewModel(sl()));
  sl.registerFactory<ProfileEditViewModel>(() => ProfileEditViewModel(sl()));
  sl.registerFactory<PasswordResetViewModel>(
    () => PasswordResetViewModel(sl()),
  );
  sl.registerFactory<LoginViewModel>(() => LoginViewModel(sl()));
}
