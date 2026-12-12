import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/chips/genre_chip.dart';
import '../widgets/chips/movie_rating_chip.dart';
import '../widgets/movie_grid.dart';

class MovieDetailsScreen extends StatefulWidget {
  const MovieDetailsScreen({
    required this.movie,
    required this.saved,
    required this.favorite,
    required this.onSave,
    required this.onFavorite,
    required this.viewList,
    super.key,
  });
  final Movie movie;
  final bool saved, favorite;
  final ValueChanged<bool> onSave, onFavorite;
  final VoidCallback viewList;
  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  late bool saved = widget.saved;
  late bool favorite = widget.favorite;

  void toggleSaved() {
    setState(() => saved = !saved);
    widget.onSave(saved);
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  saved ? 'Added to My Watchlist' : 'Removed from My Watchlist',
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'View',
            onPressed: () {
              if (mounted) widget.viewList();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final type = Theme.of(context).textTheme;
    final facts = {
      'Release Date': movie.releaseDate,
      'Original Language': movie.language,
      'Vote Count': movie.votes,
      'Status': movie.status,
    };
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 256,
                    width: double.infinity,
                    child: artwork(movie.coverImage),
                  ),
                  const SizedBox(
                    height: 256,
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black38,
                            Colors.transparent,
                            AppColors.background,
                          ],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const BackButton(),
                          IconButton(
                            tooltip: favorite
                                ? 'Remove favorite'
                                : 'Add favorite',
                            onPressed: () {
                              setState(() => favorite = !favorite);
                              widget.onFavorite(favorite);
                            },
                            icon: Icon(
                              favorite ? Icons.favorite : Icons.favorite_border,
                              color: favorite ? AppColors.cyan : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 200, 16, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: 112,
                          height: 168,
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: artwork(movie.poster),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10,
                            children: [
                              Text(movie.title, style: type.headlineLarge),
                              MovieRatingChip(rating: movie.rating),
                              Text(
                                movie.yearAndRuntime,
                                style: AppTypography.metadata,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final g in movie.genres) GenreChip(label: g),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text('Overview', style: type.titleLarge),
                    const SizedBox(height: 8),
                    Text(movie.overview, style: type.bodyLarge),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, box) => Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final entry in facts.entries)
                            SizedBox(
                              width: (box.maxWidth - 12) / 2,
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(entry.key, style: type.bodySmall),
                                      const SizedBox(height: 4),
                                      Text(
                                        entry.value,
                                        style: type.titleMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 688),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: saved
                      ? FilledButton.styleFrom(
                          backgroundColor: AppColors.elevatedSurface,
                          side: const BorderSide(color: AppColors.success),
                        )
                      : null,
                  onPressed: toggleSaved,
                  icon: Icon(
                    saved ? Icons.bookmark_added : Icons.bookmark_add_outlined,
                  ),
                  label: Text(saved ? 'In Watchlist' : 'Add to Watchlist'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
