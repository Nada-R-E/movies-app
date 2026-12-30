import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/injection_container.dart';
import 'package:movie_app/screens/Home/movie_details.dart';
import 'package:movie_app/viewmodels/explore_cubit.dart';
import 'package:movie_app/viewmodels/movie_details_cubit.dart';
import 'package:movie_app/viewmodels/movies_state.dart';
import 'package:movie_app/utiles/appColors.dart';
import 'package:movie_app/widgets/explore_button.dart';
import 'package:movie_app/widgets/movie_card.dart';

class ExploreView extends StatefulWidget {
  const ExploreView({super.key});

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ExploreMoviesCubit>().getMovies();
    });
  }

  Future<void> _openDetails(MovieEntity movie) async {
    final detailsViewModel = sl<MovieDetailsCubit>();
    await detailsViewModel.recordVisit(movie);
    if (!mounted) {
      await detailsViewModel.close();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => detailsViewModel..loadMovieDetails(movie.id),
          child: MovieDetails(movie: movie),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.blackColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: BlocBuilder<ExploreMoviesCubit, MoviesState>(
            builder: (context, state) {
              if (state is MoviesLoading || state is MoviesInitial) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Appcolors.yellowColor,
                  ),
                );
              }
              if (state is MoviesError) {
                return Center(
                  child: Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Appcolors.whiteColor),
                  ),
                );
              }
              if (state is! MoviesSuccess) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Genres',
                      style: TextStyle(
                        color: Appcolors.whiteColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.genres.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final genre = state.genres[index];
                        return GestureDetector(
                          onTap: () => context
                              .read<ExploreMoviesCubit>()
                              .changeGenre(genre),
                          child: buildGenreChip(
                            genre,
                            state.selectedGenre == genre,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: state.movies.isEmpty
                        ? const Center(
                            child: Text(
                              'No movies in this genre yet',
                              style: TextStyle(color: Appcolors.whiteGrayColor),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.only(bottom: 96),
                            itemCount: state.movies.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.68,
                                ),
                            itemBuilder: (context, index) {
                              final movie = state.movies[index];
                              return MovieCard(
                                movie.imageUrl,
                                movie.rating,
                                context,
                                onTap: () => _openDetails(movie),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
