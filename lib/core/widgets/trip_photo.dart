import 'package:flutter/material.dart';

import '../models/cover_preset.dart';
import '../theme/app_colors.dart';

/// Фото направления с локальным градиентным запасным фоном.
class TripPhoto extends StatelessWidget {
  const TripPhoto({
    required this.seed,
    required this.child,
    this.alignment = Alignment.center,
    super.key,
  });

  final String seed;
  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final preset = CoverPreset.fromId(seed);
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [preset.gradientStart, preset.gradientEnd],
        ),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        fallback,
        Image.network(
          'https://picsum.photos/seed/${preset.photoSeed}/900/1200',
          fit: BoxFit.cover,
          alignment: alignment,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return fallback;
          },
          errorBuilder: (context, error, stackTrace) => fallback,
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.imageOverlayTop,
                AppColors.imageOverlayMiddle,
                AppColors.imageOverlayBottom,
              ],
              stops: [0, 0.45, 1],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
