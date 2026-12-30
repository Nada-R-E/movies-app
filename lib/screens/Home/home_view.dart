import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/injection_container.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/viewmodels/movies_cubit.dart';
import 'package:movie_app/viewmodels/movies_state.dart';
import 'package:movie_app/viewmodels/movie_details_cubit.dart';
import 'package:movie_app/viewmodels/explore_cubit.dart';
import 'package:movie_app/screens/Home/movie_details.dart';
import 'package:movie_app/screens/Home/explore_view.dart';
import 'package:movie_app/widgets/movie_item.dart';
import 'package:movie_app/widgets/movie_stack.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int currentMovieIndex = 0;
  final PageController _movieController = PageController(viewportFraction: 0.6);

  late double width;
  late double Function(double) w;

  Future<void> goToDetails(MovieEntity movie) async {
    final detailsViewModel = sl<MovieDetailsCubit>();
    await detailsViewModel.recordVisit(movie);
    if (!mounted) {
      await detailsViewModel.close();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => detailsViewModel..loadMovieDetails(movie.id),
          child: MovieDetails(movie: movie),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;
      context.read<MoviesCubit>().getMovies();
    });
  }

  @override
  void dispose() {
    _movieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    w = (v) => width * v;

    return Scaffold(
      backgroundColor: const Color(0xFF121312),
      extendBody: true,

      body: BlocBuilder<MoviesCubit, MoviesState>(
        builder: (context, state) {
          if (state is MoviesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MoviesError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          if (state is MoviesSuccess) {
            final movies = state.movies;

            if (movies.isEmpty) {
              return const Center(
                child: Text(
                  "No Movies Found",
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            final safeIndex = currentMovieIndex.clamp(0, movies.length - 1);
            final actionMovies = movies
                .where((movie) => movie.genres.contains('Action'))
                .toList();
            final sectionMovies = actionMovies.isEmpty ? movies : actionMovies;

            return Stack(
              children: [
                Positioned.fill(
                  child: Column(
                    children: [
                      Expanded(
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Image.network(
                            movies[safeIndex].imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const ColoredBox(color: Color(0xFF282A28)),
                          ),
                        ),
                      ),
                      Container(
                        height: w(0.25),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0xFF121312)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Container(color: Colors.black.withValues(alpha: 0.25)),

                SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: w(0.18)),
                    child: Column(
                      children: [
                        SizedBox(height: w(0.02)),

                        SizedBox(
                          width: w(0.62),
                          height: w(0.22),
                          child: Image.asset(
                            "assets/images/available_now.png",
                            fit: BoxFit.contain,
                          ),
                        ),

                        SizedBox(height: w(0.04)),

                        MovieStack(
                          movies: movies.map((e) => e.imageUrl).toList(),
                          ratings: movies.map((e) => e.rating).toList(),
                          currentIndex: safeIndex,
                          controller: _movieController,
                          w: w,
                          onChanged: (index) {
                            setState(() {
                              currentMovieIndex = index;
                            });
                          },
                          onTap: () => goToDetails(movies[safeIndex]),
                        ),

                        SizedBox(height: w(0.03)),

                        SizedBox(
                          width: w(0.85),
                          height: w(0.35),
                          child: Image.asset(
                            "assets/images/watch_now.png",
                            fit: BoxFit.contain,
                          ),
                        ),

                        SizedBox(height: w(0.04)),

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: w(0.04)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                actionMovies.isEmpty ? 'Popular' : 'Action',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  context
                                      .read<ExploreMoviesCubit>()
                                      .changeGenre(
                                        actionMovies.isEmpty ? 'All' : 'Action',
                                      );
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const ExploreView(),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      "See More",
                                      style: TextStyle(
                                        color: const Color(0xFFFFBB3B),
                                        fontSize: w(0.04),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_outlined,
                                      size: 14,
                                      color: Color(0xFFFFBB3B),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: w(0.03)),

                        SizedBox(
                          height: w(0.55),
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: sectionMovies.length,
                            itemBuilder: (context, index) {
                              return MovieItem(
                                image: sectionMovies[index].imageUrl,
                                rating: sectionMovies[index].rating,
                                w: w,
                                onTap: () => goToDetails(sectionMovies[index]),
                              );
                            },
                          ),
                        ),

                        SizedBox(height: w(0.12)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFFFBB3B)),
          );
        },
      ),
    );
  }
}

//لسا سشكن الافلام اللى تحت هيتعدل
