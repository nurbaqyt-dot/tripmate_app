import 'package:flutter/material.dart';

/// Цветовые токены TripMate для обеих системных тем и карточек направлений.
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFFF5F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFECEFF7);
  static const Color border = Color(0xFFE1E5F0);
  static const Color textPrimary = Color(0xFF14173B);
  static const Color textSecondary = Color(0xFF5B6079);
  static const Color textMuted = Color(0xFF8A8FA8);
  static const Color brand = Color(0xFF2D50F5);
  static const Color brandPressed = Color(0xFF2441D6);
  static const Color brandTint = Color(0xFFE8EDFF);
  static const Color sun = Color(0xFFFFC53D);
  static const Color success = Color(0xFF1F9D6B);
  static const Color error = Color(0xFFE5484D);
  static const Color warning = Color(0xFFF59E0B);

  static const Color darkBackground = Color(0xFF0D0F24);
  static const Color darkSurface = Color(0xFF171A38);
  static const Color darkSurfaceRaised = Color(0xFF1F2347);
  static const Color darkBorder = Color(0xFF2A2F5A);
  static const Color darkTextPrimary = Color(0xFFF2F3FA);
  static const Color darkTextSecondary = Color(0xFFA5AACB);
  static const Color darkBrand = Color(0xFF7C93FF);
  static const Color alps = Color(0xFF3A7BD5);
  static const Color amalfi = Color(0xFFF2994A);
  static const Color kyoto = Color(0xFFE4577A);
  static const Color reykjavik = Color(0xFF2BB3A3);
  static const Color marrakesh = Color(0xFFD9822B);
  static const Color santorini = Color(0xFF2D9CDB);
  static const Color banff = Color(0xFF2F9E6E);
  static const Color tokyo = Color(0xFF8B5CF6);
  static const Color imageForeground = Color(0xFFFFFFFF);
  static const Color imageGlass = Color(0x2EFFFFFF);
  static const Color imageGlassBorder = Color(0x3DFFFFFF);
  static const Color imagePill = Color(0x30FFFFFF);
  static const Color imageProgressTrack = Color(0x52FFFFFF);
  static const Color imageUnselectedSegment = Color(0x59FFFFFF);
  static const Color imageSecondaryText = Color(0xEBFFFFFF);
  static const Color imageOverlayTop = Color(0x08090F2A);
  static const Color imageOverlayMiddle = Color(0x1A090F2A);
  static const Color imageOverlayBottom = Color(0xD9090F2A);

  static const Map<String, Color> coverAccents = {
    'alps': alps,
    'amalfi': amalfi,
    'kyoto': kyoto,
    'reykjavik': reykjavik,
    'marrakesh': marrakesh,
    'santorini': santorini,
    'banff': banff,
    'tokyo': tokyo,
  };

  static Color coverAccent(String id) => coverAccents[id] ?? brand;
}
