import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../chips/movie_rating_chip.dart';

class MoviePosterCard extends StatelessWidget {
  const MoviePosterCard({
    required this.title,
    required this.rating,
    required this.releaseYear,
    this.genre,
    this.posterImage,
    this.heroTag,
    this.onTap,
    super.key,
  });

  final String title;
  final double rating;
  final String releaseYear;
  final String? genre;
  final ImageProvider<Object>? posterImage;

  /// Wraps the poster in a Hero with this tag when set.
  final String? heroTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '$title, rated ${rating.toStringAsFixed(1)} out of 10',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 2 / 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (heroTag == null)
                      _PosterImage(image: posterImage)
                    else
                      Hero(
                        tag: heroTag!,
                        child: _PosterImage(image: posterImage),
                      ),
                    Positioned(
                      top: AppSpacing.small,
                      right: AppSpacing.small,
                      child: MovieRatingChip(rating: rating),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.medium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.extraSmall),
                    Text(
                      genre == null ? releaseYear : '$releaseYear · $genre',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metadata,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterImage extends StatelessWidget {
  const _PosterImage({required this.image});

  final ImageProvider<Object>? image;

  @override
  Widget build(BuildContext context) {
    if (image == null) {
      return const _PosterPlaceholder();
    }

    return Image(
      image: image!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const _PosterPlaceholder(),
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.elevatedSurface,
      child: Center(
        child: Icon(Icons.movie_outlined, color: AppColors.mutedText, size: 42),
      ),
    );
  }
}
