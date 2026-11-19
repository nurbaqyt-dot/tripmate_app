import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Пресет обложки поездки: фото, акцент и локальный запасной градиент.
class CoverPreset {
  const CoverPreset({
    required this.id,
    required this.name,
    required this.photoSeed,
    required this.accent,
    required this.gradientStart,
    required this.gradientEnd,
  });

  final String id;
  final String name;
  final String photoSeed;
  final Color accent;
  final Color gradientStart;
  final Color gradientEnd;

  static const List<CoverPreset> values = [
    CoverPreset(
      id: 'alps',
      name: 'Alps',
      photoSeed: 'alps',
      accent: AppColors.alps,
      gradientStart: AppColors.alps,
      gradientEnd: AppColors.darkBackground,
    ),
    CoverPreset(
      id: 'amalfi',
      name: 'Amalfi',
      photoSeed: 'amalfi',
      accent: AppColors.amalfi,
      gradientStart: AppColors.amalfi,
      gradientEnd: AppColors.darkBackground,
    ),
    CoverPreset(
      id: 'kyoto',
      name: 'Kyoto',
      photoSeed: 'kyoto',
      accent: AppColors.kyoto,
      gradientStart: AppColors.kyoto,
      gradientEnd: AppColors.darkBackground,
    ),
    CoverPreset(
      id: 'reykjavik',
      name: 'Reykjavik',
      photoSeed: 'reykjavik',
      accent: AppColors.reykjavik,
      gradientStart: AppColors.reykjavik,
      gradientEnd: AppColors.darkBackground,
    ),
    CoverPreset(
      id: 'marrakesh',
      name: 'Marrakesh',
      photoSeed: 'marrakesh',
      accent: AppColors.marrakesh,
      gradientStart: AppColors.marrakesh,
      gradientEnd: AppColors.darkBackground,
    ),
    CoverPreset(
      id: 'santorini',
      name: 'Santorini',
      photoSeed: 'santorini',
      accent: AppColors.santorini,
      gradientStart: AppColors.santorini,
      gradientEnd: AppColors.darkBackground,
    ),
    CoverPreset(
      id: 'banff',
      name: 'Banff',
      photoSeed: 'banff',
      accent: AppColors.banff,
      gradientStart: AppColors.banff,
      gradientEnd: AppColors.darkBackground,
    ),
    CoverPreset(
      id: 'tokyo',
      name: 'Tokyo',
      photoSeed: 'tokyo',
      accent: AppColors.tokyo,
      gradientStart: AppColors.tokyo,
      gradientEnd: AppColors.darkBackground,
    ),
  ];

  static CoverPreset fromId(String id) {
    return values.firstWhere(
      (preset) => preset.id == id,
      orElse: () => values.first,
    );
  }
}
