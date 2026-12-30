import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/domin/entities/movie_details_entity.dart';
import 'package:movie_app/domin/entities/movie_entity.dart';
import 'package:movie_app/data/movie_library_store.dart';
import 'package:movie_app/viewmodels/movie_details_cubit.dart';
import 'package:movie_app/viewmodels/movie_details_state.dart';
import 'package:movie_app/utiles/appColors.dart';

class MovieDetails extends StatelessWidget {
  final MovieEntity movie;

  const MovieDetails({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.blackColor,
      body: BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
        builder: (context, state) {
          final details = state is MovieDetailsSuccess ? state.movie : null;
          final imageUrl = details?.imageUrl.isNotEmpty == true
              ? details!.imageUrl
              : movie.imageUrl;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _MovieHero(
                  movie: movie,
                  details: details,
                  imageUrl: imageUrl,
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MovieStats(movie: movie, details: details),
                      const SizedBox(height: 22),
                      if (state is MovieDetailsLoading ||
                          state is MovieDetailsInitial) ...[
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(
                              color: Appcolors.yellowColor,
                            ),
                          ),
                        ),
                      ] else if (state is MovieDetailsError) ...[
                        Text(
                          'Could not load movie details.',
                          style: TextStyle(color: Appcolors.whiteGrayColor),
                        ),
                      ] else if (details != null) ...[
                        if (details.screenshotUrls.isNotEmpty) ...[
                          _SectionTitle('Screenshots'),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 112,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: details.screenshotUrls.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) => ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: _NetworkImage(
                                    details.screenshotUrls[index],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        if (state is MovieDetailsSuccess &&
                            state.suggestions.isNotEmpty) ...[
                          const _SectionTitle('Similar'),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 205,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: state.suggestions.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final suggestion = state.suggestions[index];
                                return SizedBox(
                                  width: 126,
                                  child: _SuggestionPoster(movie: suggestion),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        const _SectionTitle('Summary'),
                        const SizedBox(height: 8),
                        Text(
                          details.description.isEmpty
                              ? 'No summary available.'
                              : details.description,
                          style: const TextStyle(
                            color: Appcolors.whiteGrayColor,
                            fontSize: 14,
                            height: 1.55,
                          ),
                        ),
                        if (details.castNames.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          const _SectionTitle('Cast'),
                          const SizedBox(height: 12),
                          ...details.castNames
                              .take(8)
                              .map((name) => _CastRow(name: name)),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MovieHero extends StatelessWidget {
  final MovieEntity movie;
  final MovieDetailsEntity? details;
  final String imageUrl;

  const _MovieHero({
    required this.movie,
    required this.details,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return SizedBox(
      height: size.height * 0.52,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _NetworkImage(imageUrl),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x44000000),
                  Color(0x33000000),
                  Appcolors.blackColor,
                ],
                stops: [0, 0.48, 1],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Appcolors.whiteColor,
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await MovieLibraryStore.toggleWatchList(movie);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Watch list updated.')),
                        );
                      },
                      icon: const Icon(
                        Icons.bookmark_border,
                        color: Appcolors.whiteColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                color: Appcolors.yellowColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow, color: Appcolors.blackColor),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Appcolors.whiteColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (details != null && details!.genres.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: details!.genres
                        .take(3)
                        .map((genre) => _GenreChip(label: genre))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieStats extends StatelessWidget {
  final MovieEntity movie;
  final MovieDetailsEntity? details;

  const _MovieStats({required this.movie, required this.details});

  @override
  Widget build(BuildContext context) {
    final values = <(IconData, String)>[
      (Icons.star, movie.rating.toStringAsFixed(1)),
      if ((details?.year ?? 0) > 0) (Icons.calendar_today, '${details!.year}'),
      if ((details?.runtime ?? 0) > 0)
        (Icons.schedule, '${details!.runtime} min'),
    ];

    return Row(
      children: [
        for (var i = 0; i < values.length; i++) ...[
          if (i > 0) const SizedBox(width: 18),
          Icon(values[i].$1, size: 16, color: Appcolors.yellowColor),
          const SizedBox(width: 5),
          Text(
            values[i].$2,
            style: const TextStyle(color: Appcolors.whiteColor, fontSize: 13),
          ),
        ],
        const Spacer(),
        SizedBox(
          height: 40,
          child: ElevatedButton(
            onPressed: () async {
              try {
                await context.read<MovieDetailsCubit>().addToWatchList(movie);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added to your watch list.')),
                );
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(error.toString())));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Appcolors.yellowColor,
              foregroundColor: Appcolors.blackColor,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Watch It'),
          ),
        ),
      ],
    );
  }
}

class _SuggestionPoster extends StatelessWidget {
  final MovieEntity movie;

  const _SuggestionPoster({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _NetworkImage(movie.imageUrl),
                Positioned(
                  top: 7,
                  left: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Appcolors.blackColor.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          size: 13,
                          color: Appcolors.yellowColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          movie.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Appcolors.whiteColor,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          movie.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Appcolors.whiteColor, fontSize: 12),
        ),
      ],
    );
  }
}

class _CastRow extends StatelessWidget {
  final String name;

  const _CastRow({required this.name});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Appcolors.grayColor,
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: const TextStyle(color: Appcolors.yellowColor),
            ),
          ),
          const SizedBox(width: 10),
          Text(name, style: const TextStyle(color: Appcolors.whiteColor)),
        ],
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  final String label;

  const _GenreChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Appcolors.grayColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Appcolors.whiteColor, fontSize: 11),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Appcolors.whiteColor,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _NetworkImage extends StatelessWidget {
  final String url;

  const _NetworkImage(this.url);

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const ColoredBox(color: Appcolors.grayColor);
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(color: Appcolors.grayColor),
    );
  }
}
