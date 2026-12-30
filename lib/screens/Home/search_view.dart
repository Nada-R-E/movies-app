import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/injection_container.dart';
import 'package:movie_app/screens/Home/movie_details.dart';
import 'package:movie_app/viewmodels/movie_details_cubit.dart';
import 'package:movie_app/viewmodels/SearchCubit.dart';
import 'package:movie_app/viewmodels/search_state.dart';
import 'package:movie_app/utiles/appAssets.dart';
import 'package:movie_app/utiles/appColors.dart';
import 'package:movie_app/widgets/movie_item.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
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
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<SearchCubit>().getMovies();
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: Appcolors.blackColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.035,
            vertical: 14,
          ),
          child: BlocBuilder<SearchCubit, SearchState>(
            builder: (context, state) {
              final movies = state is SearchSuccess ? state.movies : const [];
              return Column(
                children: [
                  TextField(
                    style: const TextStyle(color: Appcolors.whiteColor),
                    onChanged: context.read<SearchCubit>().searchMovies,
                    decoration: InputDecoration(
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(Appassets.search_icon),
                      ),
                      filled: true,
                      fillColor: Appcolors.grayColor,
                      hintText: 'Search movies',
                      hintStyle: const TextStyle(color: Appcolors.whiteColor),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Appcolors.yellowColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        if (state is SearchLoading || state is SearchInitial) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Appcolors.yellowColor,
                            ),
                          );
                        }
                        if (state is SearchError) {
                          return Center(
                            child: Text(
                              state.message,
                              style: const TextStyle(
                                color: Appcolors.whiteColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        if (movies.isEmpty) {
                          return const Center(
                            child: Text(
                              'No movies found',
                              style: TextStyle(color: Appcolors.whiteColor),
                            ),
                          );
                        }
                        return GridView.builder(
                          padding: const EdgeInsets.only(bottom: 96),
                          itemCount: movies.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: width * 0.025,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.68,
                              ),
                          itemBuilder: (context, index) => MovieItem(
                            image: movies[index].imageUrl,
                            rating: movies[index].rating,
                            w: (value) => width * value,
                            onTap: () => _openDetails(movies[index]),
                          ),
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
