import 'package:flutter/material.dart';

/// Compact progress ring for a trip's completed packing items.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    required this.value,
    required this.color,
    this.size = 52,
    this.strokeWidth = 4,
    this.textColor,
    this.trackColor,
    super.key,
  });

  final double value;
  final Color color;
  final double size;
  final double strokeWidth;
  final Color? textColor;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final progress = value.clamp(0.0, 1.0);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      label: 'Packing ${(progress * 100).round()} percent complete',
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
              builder: (context, animatedProgress, _) => Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: animatedProgress,
                    strokeWidth: strokeWidth,
                    backgroundColor:
                        trackColor ??
                        Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                  Text(
                    '${(animatedProgress * 100).round()}%',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color:
                          textColor ?? Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
