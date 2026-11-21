import 'package:flutter/material.dart';

/// Accent progress line shared by trip cards and trip details.
class ProgressLine extends StatelessWidget {
  const ProgressLine({
    required this.value,
    required this.color,
    this.backgroundColor,
    this.height = 5,
    super.key,
  });

  final double value;
  final Color color;
  final Color? backgroundColor;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: height,
      backgroundColor: backgroundColor ?? Theme.of(context).dividerColor,
      valueColor: AlwaysStoppedAnimation<Color>(color),
    ),
  );
}
