import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color backgroundColorLight = Color(0xFFF5F7FA);
  static const Color backgroundColorDark = Color(0xFF1E1E2C);
  static const Color surfaceColorLight = Colors.white;
  static const Color surfaceColorDark = Color(0xFF2D2D44);
  
  static final TextTheme textTheme = GoogleFonts.poppinsTextTheme();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      surface: backgroundColorLight,
    ),
    scaffoldBackgroundColor: backgroundColorLight,
    cardTheme: const CardThemeData(
      color: surfaceColorLight,
      elevation: 4,
    ),
    textTheme: textTheme.apply(bodyColor: Colors.black87),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black87),
      titleTextStyle: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.dark,
      surface: backgroundColorDark,
    ),
    scaffoldBackgroundColor: backgroundColorDark,
    cardTheme: const CardThemeData(
      color: surfaceColorDark,
      elevation: 4,
    ),
    textTheme: textTheme.apply(bodyColor: Colors.white70),
     appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white70),
      titleTextStyle: TextStyle(color: Colors.white70, fontSize: 20, fontWeight: FontWeight.bold),
    ),
  );
}
