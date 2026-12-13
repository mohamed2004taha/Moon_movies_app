import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../models/movie.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/chips/movie_rating_chip.dart';
import '../widgets/movie_grid.dart';
import '../widgets/states/empty_state.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({
    required this.movies,
    required this.remove,
    required this.explore,
    super.key,
  });
  final List<Movie> movies;
  final ValueChanged<Movie> remove;
  final VoidCallback explore;

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              title: 'Your watchlist is empty.',
              message: 'Save movies you want to explore later and they will appear right here.',
              icon: Icons.bookmarks_outlined,
              actionLabel: 'Explore Movies',
              onAction: explore,
            ),
          ),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: movies.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final movie = movies[index];
        final tag = posterTag('watchlist', movie);
        return Card(
          key: ValueKey(movie.id),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => openMovie(context, movie, heroTag: tag),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  SizedBox(
                    width: 76,
                    height: 114,
                    child: Hero(
                      tag: tag,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: artwork(movie.poster),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Text(
                          movie.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        MovieRatingChip(rating: movie.rating),
                        Text(
                          [movie.year, ...movie.genres.take(1)].join(' · '),
                          style: AppTypography.metadata,
                        ),
                        Text(movie.runtime, style: AppTypography.metadata),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove ${movie.title}',
                    onPressed: () => remove(movie),
                    icon: const Icon(
                      Icons.bookmark_remove_outlined,
                      color: AppColors.cyan,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
