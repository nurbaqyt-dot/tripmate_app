import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Круглая полупрозрачная кнопка для фото-обложек.
class GlassButton extends StatelessWidget {
  const GlassButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: AppColors.imageGlass,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(icon, color: AppColors.imageForeground, size: 22),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
