import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../services/movie_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/cards/movie_poster_card.dart';
import '../widgets/chips/movie_rating_chip.dart';
import '../widgets/movie_grid.dart';
import '../widgets/states/error_state.dart';
import '../widgets/states/loading_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.repository,
    required this.open,
    required this.seeAll,
    super.key,
  });
  final MovieRepository repository;
  final ValueChanged<Movie> open;
  final ValueChanged<MovieCollection> seeAll;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<MovieFeed>? feed;

  Widget heading(String title, MovieCollection collection) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      TextButton(
        onPressed: () => widget.seeAll(collection),
        child: const Text('See All', style: TextStyle(color: AppColors.cyan)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: feed ??= Future.sync(widget.repository.discover),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return SingleChildScrollView(
          child: ErrorState(
            title: 'Unable to load movies',
            message: 'Check your internet connection and try again.',
            onRetry: () => setState(() {
              feed = null;
            }),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const LoadingState(title: 'Loading movies...');
      }
      final data = snapshot.requireData;
      final featured = data.featured;
      final type = Theme.of(context).textTheme;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => widget.open(featured),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        artwork(featured.coverImage),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              'Featured',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: MovieRatingChip(rating: featured.rating),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(featured.title, style: type.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          featured.yearAndRuntime,
                          style: AppTypography.metadata,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          featured.summary ?? featured.overview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => widget.open(featured),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(Icons.arrow_forward, size: 20),
                            label: const Text('View Details'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          heading('Trending Now', MovieCollection.trending),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 12,
              children: [
                for (final movie in data.trending)
                  SizedBox(
                    width: 144,
                    child: MoviePosterCard(
                      title: movie.title,
                      rating: movie.rating,
                      releaseYear: movie.year,
                      posterImage: movieImage(movie.poster),
                      onTap: () => widget.open(movie),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          heading('Popular Movies', MovieCollection.popular),
          MovieGrid(data.popular, widget.open, showGenre: true),
        ],
      );
    },
  );
}
