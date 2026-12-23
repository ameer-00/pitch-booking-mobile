import 'package:flutter/material.dart';

abstract final class AppColors {
  static const turf = Color(0xFF0B5D3B);
  static const turfLine = Color(0xFF6FA78C);
  static const emptySpot = Color(0xFFA9CDBB);
  static const bib = Color(0xFFFFC72C);
  static const ground = Color(0xFFEDF2EE);
  static const ink = Color(0xFF12281D);
  static const muted = Color(0xFF4A5F54);
  static const border = Color(0xFFC5D2CA);
  static const danger = Color(0xFFB3261E);
}

const displayFont = 'Changa';

/// Times and screen titles.
TextStyle displayStyle(double size, {Color color = AppColors.ink}) => TextStyle(
      fontFamily: displayFont,
      fontWeight: FontWeight.w700,
      fontSize: size,
      height: 1.3,
      color: color,
    );

const mutedStyle = TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.turf,
    primary: AppColors.turf,
    onPrimary: Colors.white,
    error: AppColors.danger,
    surface: AppColors.ground,
    onSurface: AppColors.ink,
  );
  const buttonText = TextStyle(
    fontFamily: 'ReadexPro',
    fontWeight: FontWeight.w600,
    fontSize: 16,
  );
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

  OutlineInputBorder inputBorder(Color color, [double width = 1.5]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'ReadexPro',
    scaffoldBackgroundColor: AppColors.ground,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.bib,
        foregroundColor: AppColors.ink,
        minimumSize: const Size.fromHeight(54),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.turf,
        backgroundColor: Colors.white,
        minimumSize: const Size(64, 48),
        side: const BorderSide(color: AppColors.turf, width: 1.5),
        shape: buttonShape,
        textStyle: buttonText.copyWith(fontSize: 14),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      enabledBorder: inputBorder(const Color(0xFF8CA196)),
      focusedBorder: inputBorder(AppColors.turf, 2),
      errorBorder: inputBorder(AppColors.danger),
      focusedErrorBorder: inputBorder(AppColors.danger, 2),
      disabledBorder: inputBorder(AppColors.border),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFDDE9E2),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
