import 'package:flutter/material.dart';

import '../models/cover_preset.dart';
import '../theme/app_colors.dart';
import 'trip_photo.dart';

/// Фото-плитка пресета с акцентом и видимым состоянием выбора.
class CoverPresetTile extends StatelessWidget {
  const CoverPresetTile({
    required this.preset,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final CoverPreset preset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${preset.name} cover${isSelected ? ', selected' : ''}',
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 180,
              child: TripPhoto(
                seed: preset.id,
                child: Stack(
                  children: [
                    Positioned(
                      left: 16,
                      bottom: 16,
                      child: Text(
                        preset.name,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: AppColors.imageForeground),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? preset.accent
                              : AppColors.darkBackground.withValues(
                                  alpha: 0.35,
                                ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.imageForeground,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.imageForeground,
                                size: 19,
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
