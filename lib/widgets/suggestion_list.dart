import 'package:material_ui/material_ui.dart';

import '../models/suggestion.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'chips/movie_rating_chip.dart';
import 'movie_grid.dart';

/// The dropdown shown under the search field while typing.
class SuggestionList extends StatelessWidget {
  const SuggestionList({
    required this.suggestions,
    required this.query,
    required this.highlighted,
    required this.onSelected,
    super.key,
  });

  final List<MovieSuggestion> suggestions;
  final String query;
  final int highlighted;
  final ValueChanged<MovieSuggestion> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.primarySurface,
    elevation: 8,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppColors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 360),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        shrinkWrap: true,
        itemCount: suggestions.length,
        itemBuilder: (context, index) => _SuggestionTile(
          suggestion: suggestions[index],
          query: query,
          highlighted: index == highlighted,
          onTap: () => onSelected(suggestions[index]),
        ),
      ),
    ),
  );
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.suggestion,
    required this.query,
    required this.highlighted,
    required this.onTap,
  });

  final MovieSuggestion suggestion;
  final String query;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: highlighted,
    child: InkWell(
      onTap: onTap,
      child: Container(
        color: highlighted ? AppColors.elevatedSurface : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            _Thumbnail(suggestion.poster),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    highlightMatch(suggestion.title, query),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                    ),
                  ),
                  if (suggestion.year != null)
                    Text('${suggestion.year}', style: AppTypography.metadata),
                ],
              ),
            ),
            const SizedBox(width: 8),
            MovieRatingChip(rating: suggestion.rating),
          ],
        ),
      ),
    ),
  );
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail(this.poster);
  final String? poster;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: SizedBox(
      width: 34,
      height: 50,
      child: ColoredBox(
        color: AppColors.elevatedSurface,
        child: poster == null
            ? const Icon(Icons.movie_outlined, size: 18)
            : artwork(poster!),
      ),
    ),
  );
}

/// Splits [title] so the first case-insensitive match of [query] stands out.
TextSpan highlightMatch(String title, String query) {
  final needle = query.trim().toLowerCase();
  final start = needle.isEmpty ? -1 : title.toLowerCase().indexOf(needle);
  if (start < 0) return TextSpan(text: title);
  final end = start + needle.length;
  return TextSpan(
    children: [
      TextSpan(text: title.substring(0, start)),
      TextSpan(
        text: title.substring(start, end),
        style: const TextStyle(
          color: AppColors.cyan,
          fontWeight: FontWeight.w700,
        ),
      ),
      TextSpan(text: title.substring(end)),
    ],
  );
}
