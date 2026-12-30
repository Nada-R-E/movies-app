import 'package:flutter/material.dart';

import '../domin/entities/movie_entity.dart';
import '../utiles/appAssets.dart';
import '../utiles/appColors.dart';
import '../viewmodels/profile_library_state.dart';

class ProfileSummaryCard extends StatelessWidget {
  final String name;
  final int savedCount;
  final int historyCount;
  final VoidCallback onEdit;
  final VoidCallback onSignOut;

  const ProfileSummaryCard({
    super.key,
    required this.name,
    required this.savedCount,
    required this.historyCount,
    required this.onEdit,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFF242523),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
    ),
    child: Column(
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Appcolors.blackColor,
              backgroundImage: const AssetImage(Appassets.profile_avatar),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome back',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onEdit,
              tooltip: 'Edit profile',
              icon: const Icon(
                Icons.edit_outlined,
                color: Appcolors.yellowColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _SummaryCount(label: 'Saved movies', count: savedCount),
            ),
            Container(width: 1, height: 34, color: Colors.white12),
            Expanded(
              child: _SummaryCount(label: 'History', count: historyCount),
            ),
          ],
        ),
        const SizedBox(height: 15),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: OutlinedButton.icon(
            onPressed: onSignOut,
            icon: const Icon(Icons.logout, size: 17),
            label: const Text('Sign out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _SummaryCount extends StatelessWidget {
  final String label;
  final int count;
  const _SummaryCount({required this.label, required this.count});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 3),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
    ],
  );
}

class ProfileLibraryTabs extends StatelessWidget {
  final bool showHistory;
  final int savedCount;
  final int historyCount;
  final ValueChanged<bool> onSelect;
  const ProfileLibraryTabs({
    super.key,
    required this.showHistory,
    required this.savedCount,
    required this.historyCount,
    required this.onSelect,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: const Color(0xFF20211F),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      children: [
        Expanded(
          child: _LibraryTab(
            label: 'Watch List',
            count: savedCount,
            icon: Icons.bookmark_outline,
            selected: !showHistory,
            onTap: () => onSelect(false),
          ),
        ),
        Expanded(
          child: _LibraryTab(
            label: 'History',
            count: historyCount,
            icon: Icons.history,
            selected: showHistory,
            onTap: () => onSelect(true),
          ),
        ),
      ],
    ),
  );
}

class _LibraryTab extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _LibraryTab({
    required this.label,
    required this.count,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    decoration: BoxDecoration(
      color: selected ? const Color(0xFF363734) : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 7),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? Appcolors.yellowColor : Colors.white70,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.white70,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '$count',
              style: TextStyle(
                color: selected ? Appcolors.yellowColor : Colors.white54,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ProfileLibraryBody extends StatelessWidget {
  final ProfileLibraryState state;
  final bool showHistory;
  final int columns;
  final ValueChanged<MovieEntity> onRemove;
  final VoidCallback onRetry;
  const ProfileLibraryBody({
    super.key,
    required this.state,
    required this.showHistory,
    required this.columns,
    required this.onRemove,
    required this.onRetry,
  });
  @override
  Widget build(BuildContext context) {
    if (state.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(36),
        child: Center(
          child: CircularProgressIndicator(color: Appcolors.yellowColor),
        ),
      );
    }
    if (!showHistory && state.watchListError != null) {
      return _LibraryMessage(
        icon: Icons.cloud_off_outlined,
        title: 'Watch list could not load',
        detail: state.watchListError!,
        action: 'Try again',
        onAction: onRetry,
      );
    }
    final movies = showHistory ? state.history : state.watchList;
    if (movies.isEmpty) {
      return _LibraryMessage(
        icon: showHistory ? Icons.history : Icons.bookmark_border,
        title: showHistory ? 'Nothing watched yet' : 'Your watch list is empty',
        detail: showHistory
            ? 'Movies you open will show up here.'
            : 'Save a movie with Watch It to find it here.',
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: movies.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 14,
        childAspectRatio: 0.64,
      ),
      itemBuilder: (context, index) => _MoviePoster(
        movie: movies[index],
        canRemove: !showHistory,
        onRemove: () => onRemove(movies[index]),
      ),
    );
  }
}

class _MoviePoster extends StatelessWidget {
  final MovieEntity movie;
  final bool canRemove;
  final VoidCallback onRemove;
  const _MoviePoster({
    required this.movie,
    required this.canRemove,
    required this.onRemove,
  });
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(13),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          movie.imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const ColoredBox(
            color: Appcolors.grayColor,
            child: Icon(Icons.movie_outlined, color: Colors.white38),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0xCC000000)],
            ),
          ),
        ),
        if (canRemove)
          Positioned(
            top: 3,
            right: 3,
            child: IconButton.filledTonal(
              tooltip: 'Remove from watch list',
              onPressed: onRemove,
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.65),
                foregroundColor: Appcolors.yellowColor,
              ),
              icon: const Icon(Icons.bookmark_remove_outlined, size: 19),
            ),
          ),
        Positioned(
          left: 9,
          right: 9,
          bottom: 9,
          child: Text(
            movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _LibraryMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final String? action;
  final VoidCallback? onAction;
  const _LibraryMessage({
    required this.icon,
    required this.title,
    required this.detail,
    this.action,
    this.onAction,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
    child: Column(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: const BoxDecoration(
            color: Color(0xFF20211F),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 38, color: Appcolors.yellowColor),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          detail,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white60, fontSize: 13),
        ),
        if (action != null)
          TextButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.refresh),
            label: Text(action!),
          ),
      ],
    ),
  );
}
