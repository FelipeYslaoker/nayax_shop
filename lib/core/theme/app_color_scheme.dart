import 'package:flutter/material.dart';

abstract final class AppColorScheme {
  static const _seed = Color(0xFFFFDB19);

  static final light =
      ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: Brightness.light,
      ).copyWith(
        primary: _seed,
        onPrimary: const Color(0xFF202124),

        primaryContainer: const Color(0xFFF8EAA6),
        onPrimaryContainer: const Color(0xFF382E00),

        surface: const Color(0xFFFCFCF8),
        surfaceContainerLowest: const Color(0xFFFFFFFF),
        surfaceContainerLow: const Color(0xFFF6F7F2),
        surfaceContainer: const Color(0xFFF0F1EC),
        surfaceContainerHigh: const Color(0xFFE9EBE3),
        surfaceContainerHighest: const Color(0xFFE1E3DA),

        onSurface: const Color(0xFF202124),
        onSurfaceVariant: const Color(0xFF62665D),

        outline: const Color(0xFF8F9387),
        outlineVariant: const Color(0xFFD9DCD2),

        error: const Color(0xFFBA1A1A),

        inverseSurface: const Color(0xFF30332C),
        onInverseSurface: const Color(0xFFF1F2EB),
        inversePrimary: _seed,
      );

  static final dark =
      ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: Brightness.dark,
      ).copyWith(
        primary: _seed,
        onPrimary: const Color(0xFF202124),

        primaryContainer: const Color(0xFF514600),
        onPrimaryContainer: const Color(0xFFF8EAA6),

        surface: const Color(0xFF171915),
        surfaceContainerLowest: const Color(0xFF11130F),
        surfaceContainerLow: const Color(0xFF1D201A),
        surfaceContainer: const Color(0xFF252820),
        surfaceContainerHigh: const Color(0xFF30342C),
        surfaceContainerHighest: const Color(0xFF393D34),

        onSurface: const Color(0xFFF1F2EB),
        onSurfaceVariant: const Color(0xFFB0B3A7),

        outline: const Color(0xFF8F9387),
        outlineVariant: const Color(0xFF3D4138),

        error: const Color(0xFFFFB4AB),

        inverseSurface: const Color(0xFFF1F2EB),
        onInverseSurface: const Color(0xFF30332C),
        inversePrimary: const Color(0xFF665500),
      );
}
