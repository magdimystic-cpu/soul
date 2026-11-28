// GENERATED FILE — do not edit. Source: packages/shared-config/tokens/soul.tokens.json
// ignore_for_file: public_member_api_docs

import 'package:flutter/painting.dart';

abstract final class SoulDarkPalette {
  static const Color primaryBackground = Color(0xFF100D20);
  static const Color secondaryBackground = Color(0xFF171326);
  static const Color cardBackground = Color(0xFF211A32);
  static const Color primaryPurple = Color(0xFF302052);
  static const Color accentGold = Color(0xFFE6C77A);
  static const Color primaryText = Color(0xFFF4F0FA);
  static const Color secondaryText = Color(0xFFAFA5C5);
  static const Color border = Color(0xFF45365D);
  static const Color success = Color(0xFF55C99A);
  static const Color error = Color(0xFFEF6B78);
  static const Color purpleGlow = Color(0xFF6B4FA8);
  static const Color goldDeep = Color(0xFFB8934A);
  static const Color overlay = Color(0xFF0A0814);
}

abstract final class SoulLightPalette {
  static const Color primaryBackground = Color(0xFFF7F4FC);
  static const Color secondaryBackground = Color(0xFFEFEAF8);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color primaryPurple = Color(0xFF302052);
  static const Color accentGold = Color(0xFF9A7426);
  static const Color primaryText = Color(0xFF1A1430);
  static const Color secondaryText = Color(0xFF5E5478);
  static const Color border = Color(0xFFD9D0EA);
  static const Color success = Color(0xFF1F8A5F);
  static const Color error = Color(0xFFC23847);
  static const Color purpleGlow = Color(0xFF6B4FA8);
  static const Color goldDeep = Color(0xFF7A5A1A);
  static const Color overlay = Color(0xFF1A1430);
}

abstract final class SoulGradients {
  static const List<Color> brand = [Color(0xFF302052), Color(0xFF6B4FA8)];
  static const List<Color> night = [Color(0xFF100D20), Color(0xFF211A32)];
  static const List<Color> gold = [Color(0xFFE6C77A), Color(0xFFB8934A)];
}

abstract final class SoulSpacing {
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;
}

abstract final class SoulRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double pill = 999.0;
}

abstract final class SoulMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}

abstract final class SoulFonts {
  static const String arabic = 'Cairo';
  static const String latin = 'Inter';
}

class SoulTypeToken {
  const SoulTypeToken({required this.size, required this.weight, required this.height});
  final double size;
  final int weight;
  final double height;
}

abstract final class SoulTypeScale {
  static const SoulTypeToken display = SoulTypeToken(size: 32.0, weight: 700, height: 1.25);
  static const SoulTypeToken headline = SoulTypeToken(size: 24.0, weight: 700, height: 1.3);
  static const SoulTypeToken title = SoulTypeToken(size: 18.0, weight: 600, height: 1.35);
  static const SoulTypeToken body = SoulTypeToken(size: 15.0, weight: 400, height: 1.55);
  static const SoulTypeToken bodySmall = SoulTypeToken(size: 13.0, weight: 400, height: 1.5);
  static const SoulTypeToken label = SoulTypeToken(size: 14.0, weight: 600, height: 1.3);
  static const SoulTypeToken caption = SoulTypeToken(size: 12.0, weight: 500, height: 1.4);
}
