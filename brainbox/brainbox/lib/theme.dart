import 'package:flutter/material.dart';

/// Figma дизайнындағы түстер.
class C {
  static const bg = Color(0xFFF4F2E9);
  static const green = Color(0xFF2A6F54);
  static const greenDark = Color(0xFF1B4A39);
  static const soft = Color(0xFFD8E5DC);
  static const text = Color(0xFF1B2A22);
  static const sub = Color(0xFF7A867F);
  static const line = Color(0xFFE0E3D9);
  static const red = Color(0xFFC0463E);
}

ThemeData appTheme() {
  OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c),
      );
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.green,
      primary: C.green,
      surface: C.bg,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: C.text,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: C.text,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      hintStyle: const TextStyle(color: C.sub, fontSize: 14),
      border: border(C.line),
      enabledBorder: border(C.line),
      focusedBorder: border(C.green),
      errorBorder: border(C.red),
      focusedErrorBorder: border(C.red),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: C.soft,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      ),
    ),
  );
}
