import 'package:flutter/material.dart';

import 'app_color_scheme.dart';
import 'app_spacing.dart';
import 'app_radius.dart';

abstract final class AppTheme {
  static const _spacing = AppSpacing();
  static const _radius = AppRadius();

  static final light = _buildThemeData(AppColorScheme.light);
  static final dark = _buildThemeData(AppColorScheme.dark);

  static ThemeData _buildThemeData(ColorScheme colors) {
    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,

      appBarTheme: _appBarTheme(colors),
      filledButtonTheme: _filledButtonTheme(),
      outlinedButtonTheme: _outlinedButtonTheme(colors),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colors.onPrimaryContainer),
      ),
      inputDecorationTheme: _inputDecorationTheme(colors),
      cardTheme: _cardTheme(colors),
      snackBarTheme: _snackBarTheme(colors),
      bottomSheetTheme: _bottomSheetTheme(colors),
      drawerTheme: DrawerThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) &&
                  !states.contains(WidgetState.disabled)
              ? colors.onPrimaryContainer
              : null,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        strokeWidth: 2,
      ),
    );
  }

  static AppBarThemeData _appBarTheme(ColorScheme colors) {
    return AppBarThemeData(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    );
  }

  static FilledButtonThemeData _filledButtonTheme() {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: EdgeInsets.symmetric(horizontal: _spacing.lg),
        shape: const StadiumBorder(),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButtonTheme(ColorScheme colors) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.onSurface,
        minimumSize: const Size(0, 44),
        padding: EdgeInsets.symmetric(horizontal: _spacing.lg),
        shape: const StadiumBorder(),
      ),
    );
  }

  static InputDecorationThemeData _inputDecorationTheme(ColorScheme colors) {
    final borderRadius = BorderRadius.circular(_radius.sm);

    return InputDecorationThemeData(
      filled: false,
      contentPadding: EdgeInsets.all(_spacing.md),

      border: OutlineInputBorder(borderRadius: borderRadius),

      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: colors.outline),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(
          color: colors.brightness == Brightness.dark
              ? colors.primary
              : colors.onPrimaryContainer,
          width: 2,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: colors.error),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: colors.error, width: 2),
      ),

      prefixIconColor: colors.onSurfaceVariant,
      suffixIconColor: colors.onSurfaceVariant,
    );
  }

  static CardThemeData _cardTheme(ColorScheme colors) {
    return CardThemeData(
      color: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius.md),
        side: BorderSide(color: colors.outlineVariant),
      ),
    );
  }

  static SnackBarThemeData _snackBarTheme(ColorScheme colors) {
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.surfaceContainer,
      actionTextColor: colors.inversePrimary,
      contentTextStyle: TextStyle(color: colors.onSurface, fontSize: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius.sm),
      ),
    );
  }

  static BottomSheetThemeData _bottomSheetTheme(ColorScheme colors) {
    return BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerLow,
      modalBackgroundColor: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_radius.lg)),
      ),
    );
  }
}
