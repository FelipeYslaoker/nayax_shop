import 'package:flutter/material.dart';

extension ThemeContextExtension on BuildContext {
  ThemeData get themeData => Theme.of(this);
}
