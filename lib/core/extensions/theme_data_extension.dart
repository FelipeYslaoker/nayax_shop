import 'package:flutter/material.dart';
import 'package:nayax_shop/core/theme/app_radius.dart';
import 'package:nayax_shop/core/theme/app_spacing.dart';

extension ThemeDataExtension on ThemeData {
  AppSpacing get spacing => const AppSpacing();

  AppRadius get radius => const AppRadius();

  ColorScheme get colors => colorScheme;
}
