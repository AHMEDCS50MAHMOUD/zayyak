import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const _seed = Color(0xFF6C4DF6);

  static ThemeData light() => ThemeData(
    useMaterial3: true,
    colorSchemeSeed: _seed,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}