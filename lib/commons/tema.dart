import 'package:flutter/material.dart';

const corCafe = Color(0xFF6D4C41);
const corRosa = Color(0xFFD9778F);
const corPronto = Color(0xFF2E7D32);
const corAlerta = Color(0xFFE65100);

ThemeData temaCafe() {
  final esquema = ColorScheme.fromSeed(seedColor: corCafe, secondary: corRosa, surface: const Color(0xFFFFFBF7));
  return ThemeData(
    colorScheme: esquema,
    useMaterial3: true,
    appBarTheme: AppBarTheme(backgroundColor: corCafe, foregroundColor: Colors.white, centerTitle: true),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(120, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(120, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
  );
}
