import 'package:flutter/material.dart';

final lightTheme = ThemeData(
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
  scaffoldBackgroundColor: const Color(0xFFF7F7FB),
  useMaterial3: true,
  visualDensity: VisualDensity.adaptivePlatformDensity,
);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.tealAccent, brightness: Brightness.dark),
  scaffoldBackgroundColor: const Color(0xFF0F1115),
  useMaterial3: true,
  visualDensity: VisualDensity.adaptivePlatformDensity,
);
