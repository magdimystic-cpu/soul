import 'package:material_ui/material_ui.dart';

import 'soul_tokens.dart';

/// Brand colors that Material's [ColorScheme] has no slot for.
/// Read with `context.soulColors` (see `soul_theme.dart`).
@immutable
class SoulColors extends ThemeExtension<SoulColors> {
  const SoulColors({
    required this.background,
    required this.backgroundSecondary,
    required this.card,
    required this.purple,
    required this.purpleGlow,
    required this.gold,
    required this.goldDeep,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.error,
  });

  static const dark = SoulColors(
    background: SoulDarkPalette.primaryBackground,
    backgroundSecondary: SoulDarkPalette.secondaryBackground,
    card: SoulDarkPalette.cardBackground,
    purple: SoulDarkPalette.primaryPurple,
    purpleGlow: SoulDarkPalette.purpleGlow,
    gold: SoulDarkPalette.accentGold,
    goldDeep: SoulDarkPalette.goldDeep,
    textPrimary: SoulDarkPalette.primaryText,
    textSecondary: SoulDarkPalette.secondaryText,
    border: SoulDarkPalette.border,
    success: SoulDarkPalette.success,
    error: SoulDarkPalette.error,
  );

  /// Future-ready light palette (not enabled at launch).
  static const light = SoulColors(
    background: SoulLightPalette.primaryBackground,
    backgroundSecondary: SoulLightPalette.secondaryBackground,
    card: SoulLightPalette.cardBackground,
    purple: SoulLightPalette.primaryPurple,
    purpleGlow: SoulLightPalette.purpleGlow,
    gold: SoulLightPalette.accentGold,
    goldDeep: SoulLightPalette.goldDeep,
    textPrimary: SoulLightPalette.primaryText,
    textSecondary: SoulLightPalette.secondaryText,
    border: SoulLightPalette.border,
    success: SoulLightPalette.success,
    error: SoulLightPalette.error,
  );

  final Color background;
  final Color backgroundSecondary;
  final Color card;
  final Color purple;
  final Color purpleGlow;
  final Color gold;
  final Color goldDeep;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color error;

  LinearGradient get brandGradient => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [purple, purpleGlow],
      );

  LinearGradient get goldGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [gold, goldDeep],
      );

  LinearGradient get backgroundGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [backgroundSecondary, background],
      );

  @override
  SoulColors copyWith({
    Color? background,
    Color? backgroundSecondary,
    Color? card,
    Color? purple,
    Color? purpleGlow,
    Color? gold,
    Color? goldDeep,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? error,
  }) {
    return SoulColors(
      background: background ?? this.background,
      backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
      card: card ?? this.card,
      purple: purple ?? this.purple,
      purpleGlow: purpleGlow ?? this.purpleGlow,
      gold: gold ?? this.gold,
      goldDeep: goldDeep ?? this.goldDeep,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      error: error ?? this.error,
    );
  }

  @override
  SoulColors lerp(ThemeExtension<SoulColors>? other, double t) {
    if (other is! SoulColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return SoulColors(
      background: mix(background, other.background),
      backgroundSecondary: mix(backgroundSecondary, other.backgroundSecondary),
      card: mix(card, other.card),
      purple: mix(purple, other.purple),
      purpleGlow: mix(purpleGlow, other.purpleGlow),
      gold: mix(gold, other.gold),
      goldDeep: mix(goldDeep, other.goldDeep),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      border: mix(border, other.border),
      success: mix(success, other.success),
      error: mix(error, other.error),
    );
  }
}
