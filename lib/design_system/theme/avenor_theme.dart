import 'package:flutter/material.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// Builds AVENOR light and dark [ThemeData] directly from [KColors] and
/// [KTypography] without `ColorScheme.fromSeed`.
abstract final class AvenorTheme {
  static ThemeData light() => _build(Brightness.light, KColors.light);

  static ThemeData dark() => _build(Brightness.dark, KColors.dark);

  static ThemeData _build(Brightness brightness, KColors colors) {
    final type = KTypography.fromColors(
      colors.textPrimary,
      colors.textSecondary,
    );
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primaryAction,
      onPrimary: colors.onPrimaryAction,
      secondary: colors.structural,
      onSecondary: isDark ? colors.background : colors.surface,
      error: colors.dangerText,
      onError: isDark ? colors.background : colors.surface,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      surfaceContainerHighest: colors.surfaceSecondary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.controlBorder,
      outlineVariant: colors.divider,
      scrim: colors.scrim,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: KTypography.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.surface,
      dividerColor: colors.divider,
      extensions: [colors, type],
      textTheme: TextTheme(
        displaySmall: type.display,
        headlineMedium: type.h1,
        headlineSmall: type.h2,
        titleLarge: type.h3,
        bodyLarge: type.bodyLarge,
        bodyMedium: type.body,
        labelLarge: type.label,
        bodySmall: type.caption,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: colors.background,
        titleTextStyle: type.h1,
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: KSpacing.s16,
          vertical: KSpacing.s16,
        ),
        border: OutlineInputBorder(
          borderRadius: KRadii.smAll,
          borderSide: BorderSide(color: colors.controlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: KRadii.smAll,
          borderSide: BorderSide(color: colors.controlBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: KRadii.smAll,
          borderSide: BorderSide(color: colors.focusRing, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: KRadii.smAll,
          borderSide: BorderSide(color: colors.dangerText, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: KRadii.smAll,
          borderSide: BorderSide(color: colors.dangerText, width: 2),
        ),
        hintStyle: type.body.copyWith(color: colors.textSecondary),
        errorStyle: type.caption.copyWith(color: colors.dangerText),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? colors.surfaceElevated : colors.surface,
        shape: const RoundedRectangleBorder(borderRadius: KRadii.lgTop),
        showDragHandle: true,
        dragHandleColor: colors.divider,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.structural,
        contentTextStyle: type.body.copyWith(
          color: isDark ? colors.background : colors.surface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: KRadii.smAll),
      ),
    );
  }
}
