import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({
    super.key,
    required this.available,
    this.onDark = false,
  });

  final bool available;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = available ? AppColors.primaryDark : AppColors.danger;
    final background = onDark
        ? Colors.white.withValues(alpha: 0.92)
        : (available ? AppColors.primaryLight : const Color(0xFFFDECEC));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
        border: onDark
            ? null
            : Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            available ? 'Tersedia' : 'Sedang Disewa',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
