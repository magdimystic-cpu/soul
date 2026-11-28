import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'soul_colors.dart';
import 'soul_tokens.dart';

/// Builds the SOUL [ThemeData]. Dark is the launch default; light is future-ready.
abstract final class SoulTheme {
  static ThemeData dark({required bool arabic}) =>
      _build(SoulColors.dark, Brightness.dark, arabic: arabic);

  /// Prepared for a later release — not exposed in the UI yet.
  static ThemeData light({required bool arabic}) =>
      _build(SoulColors.light, Brightness.light, arabic: arabic);

  static FontWeight _weight(int value) => switch (value) {
        >= 700 => FontWeight.w700,
        >= 600 => FontWeight.w600,
        >= 500 => FontWeight.w500,
        _ => FontWeight.w400,
      };

  static ThemeData _build(SoulColors c, Brightness brightness, {required bool arabic}) {
    final primaryFont = arabic ? SoulFonts.arabic : SoulFonts.latin;
    final fallbackFont = arabic ? SoulFonts.latin : SoulFonts.arabic;
    final onGold = brightness == Brightness.dark ? c.background : Colors.white;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.gold,
      onPrimary: onGold,
      primaryContainer: c.purple,
      onPrimaryContainer: c.textPrimary,
      secondary: c.purpleGlow,
      onSecondary: Colors.white,
      tertiary: c.success,
      onTertiary: c.background,
      error: c.error,
      onError: Colors.white,
      surface: c.background,
      onSurface: c.textPrimary,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.backgroundSecondary,
      surfaceContainer: c.card,
      surfaceContainerHigh: c.card,
      surfaceContainerHighest: c.purple,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
      outlineVariant: c.border.withValues(alpha: 0.5),
      shadow: Colors.black,
      scrim: Colors.black,
    );

    TextStyle style(SoulTypeToken t, Color color) => TextStyle(
          fontSize: t.size,
          fontWeight: _weight(t.weight),
          height: t.height,
          color: color,
        );

    final textTheme = TextTheme(
      displaySmall: style(SoulTypeScale.display, c.textPrimary),
      headlineMedium: style(SoulTypeScale.headline, c.textPrimary),
      titleLarge: style(SoulTypeScale.title, c.textPrimary),
      titleMedium: style(SoulTypeScale.label, c.textPrimary),
      bodyLarge: style(SoulTypeScale.body, c.textPrimary),
      bodyMedium: style(SoulTypeScale.bodySmall, c.textSecondary),
      labelLarge: style(SoulTypeScale.label, c.textPrimary),
      labelMedium: style(SoulTypeScale.caption, c.textSecondary),
      bodySmall: style(SoulTypeScale.caption, c.textSecondary),
    );

    final roundedLg = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SoulRadius.lg),
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(SoulRadius.md),
      borderSide: BorderSide(color: c.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: primaryFont,
      fontFamilyFallback: [fallbackFont],
      textTheme: textTheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      dividerColor: c.border,
      splashFactory: InkSparkle.splashFactory,
      extensions: [c],
      appBarTheme: AppBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: c.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: style(SoulTypeScale.title, c.textPrimary).copyWith(fontFamily: primaryFont),
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
            : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: roundedLg.copyWith(side: BorderSide(color: c.border.withValues(alpha: 0.6))),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.backgroundSecondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SoulSpacing.lg,
          vertical: SoulSpacing.md + 2,
        ),
        hintStyle: TextStyle(color: c.textSecondary),
        labelStyle: TextStyle(color: c.textSecondary),
        prefixIconColor: c.textSecondary,
        suffixIconColor: c.textSecondary,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.gold, width: 1.5)),
        errorBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.error)),
        focusedErrorBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.error, width: 1.5)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.gold,
          foregroundColor: onGold,
          minimumSize: const Size.fromHeight(52),
          shape: roundedLg,
          textStyle: style(SoulTypeScale.label, onGold).copyWith(fontFamily: primaryFont),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: c.border),
          shape: roundedLg,
          textStyle: style(SoulTypeScale.label, c.textPrimary).copyWith(fontFamily: primaryFont),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: c.gold),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.backgroundSecondary,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.purple,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? c.gold : c.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => style(SoulTypeScale.caption,
              states.contains(WidgetState.selected) ? c.textPrimary : c.textSecondary),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.backgroundSecondary,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.border,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(SoulRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SoulRadius.xl)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.card,
        contentTextStyle: TextStyle(color: c.textPrimary, fontFamily: primaryFont),
        shape: roundedLg,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.backgroundSecondary,
        side: BorderSide(color: c.border),
        labelStyle: TextStyle(color: c.textPrimary, fontFamily: primaryFont),
        shape: const StadiumBorder(),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.gold),
      dividerTheme: DividerThemeData(color: c.border.withValues(alpha: 0.6), thickness: 1),
      listTileTheme: ListTileThemeData(iconColor: c.textSecondary, textColor: c.textPrimary),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.background : c.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.gold : c.backgroundSecondary,
        ),
      ),
    );
  }
}

extension SoulThemeContext on BuildContext {
  SoulColors get soulColors => Theme.of(this).extension<SoulColors>() ?? SoulColors.dark;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
