import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 14,
    this.showValue = false,
    this.valueColor = AppColors.textSecondary,
  });

  final double rating;
  final double size;
  final bool showValue;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final fullStars = rating.floor();
    final hasHalf = rating - fullStars >= 0.25;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(
            i < fullStars
                ? Icons.star_rounded
                : (i == fullStars && hasHalf
                      ? Icons.star_half_rounded
                      : Icons.star_border_rounded),
            size: size,
            color: AppColors.amber,
          ),
        if (showValue) ...[
          const SizedBox(width: 5),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: size - 1,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ],
    );
  }
}
