import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

class MovieRatingChip extends StatelessWidget {
  const MovieRatingChip({required this.rating, super.key});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final value = rating.toStringAsFixed(1);

    return Semantics(
      label: 'Rating $value out of 10',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.9),
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: AppColors.cyan, size: 14),
            const SizedBox(width: 4),
            Text(
              value,
              style: AppTypography.metadata.copyWith(color: AppColors.white),
            ),
          ],
        ),
      ),
    );
  }
}
