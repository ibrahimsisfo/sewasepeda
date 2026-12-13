import 'package:material_ui/material_ui.dart';

import '../models/bike.dart';
import '../theme/app_theme.dart';

class BikeImage extends StatelessWidget {
  const BikeImage({
    super.key,
    required this.bike,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  final Bike bike;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        bike.imageAsset,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryLight, AppColors.primarySoft],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.pedal_bike_rounded,
          size: 48,
          color: AppColors.primaryDark.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
