import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:soul/core/theme/soul_tokens.dart';

/// WCAG 2.1 relative luminance / contrast ratio.
double _luminance(Color c) {
  double channel(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  final hi = math.max(la, lb), lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('official brand colors match the specification', () {
    expect(SoulDarkPalette.primaryBackground, const Color(0xFF100D20));
    expect(SoulDarkPalette.secondaryBackground, const Color(0xFF171326));
    expect(SoulDarkPalette.cardBackground, const Color(0xFF211A32));
    expect(SoulDarkPalette.primaryPurple, const Color(0xFF302052));
    expect(SoulDarkPalette.accentGold, const Color(0xFFE6C77A));
    expect(SoulDarkPalette.primaryText, const Color(0xFFF4F0FA));
    expect(SoulDarkPalette.secondaryText, const Color(0xFFAFA5C5));
    expect(SoulDarkPalette.border, const Color(0xFF45365D));
    expect(SoulDarkPalette.success, const Color(0xFF55C99A));
    expect(SoulDarkPalette.error, const Color(0xFFEF6B78));
  });

  test('text colors meet WCAG AA (4.5:1) on every dark surface', () {
    const surfaces = [
      SoulDarkPalette.primaryBackground,
      SoulDarkPalette.secondaryBackground,
      SoulDarkPalette.cardBackground,
    ];
    for (final surface in surfaces) {
      expect(contrast(SoulDarkPalette.primaryText, surface), greaterThanOrEqualTo(4.5));
      expect(contrast(SoulDarkPalette.secondaryText, surface), greaterThanOrEqualTo(4.5));
      expect(contrast(SoulDarkPalette.accentGold, surface), greaterThanOrEqualTo(4.5));
    }
  });

  test('dark text on the gold primary button is readable', () {
    expect(contrast(SoulDarkPalette.primaryBackground, SoulDarkPalette.accentGold), greaterThanOrEqualTo(4.5));
  });
}
