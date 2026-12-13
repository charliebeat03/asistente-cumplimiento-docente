import 'package:flutter/material.dart';

/// Tema inicial compartido. Los módulos deben reutilizar este tema.
abstract final class AppTheme {
  static ThemeData light() {
    const seedColor = Color(0xFF245B8F);
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      scaffoldBackgroundColor: const Color(0xFFF7F9FC),
      appBarTheme: const AppBarTheme(centerTitle: false),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
