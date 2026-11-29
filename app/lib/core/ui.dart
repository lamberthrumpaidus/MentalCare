import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MC {
  static const background = Color(0xFFEAF5FF);
  static const teal = Color(0xFF14B8A6);
  static const deepTeal = Color(0xFF0D9488);
  static const ink = Color(0xFF20324A);
  static const muted = Color(0xFF637991);
  static const line = Color(0xFFD5E8F4);
  static const mint = Color(0xFFEAFBF5);
  static const white = Colors.white;

  static ThemeData get theme {
    final scheme = ColorScheme.fromSeed(
      seedColor: teal,
      brightness: Brightness.light,
      primary: teal,
      onPrimary: Colors.white,
      surface: white,
      onSurface: ink,
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarThemeData(
        backgroundColor: background,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(19),
          side: const BorderSide(color: line),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: teal, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: teal,
          foregroundColor: white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          foregroundColor: deepTeal,
          side: const BorderSide(color: line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: white,
        indicatorColor: mint,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w600),
        ),
        height: 74,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(color: ink, fontSize: 26, fontWeight: FontWeight.w800),
        headlineSmall: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w800),
        titleLarge: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w700),
        bodyMedium: TextStyle(color: ink, fontSize: 13.5),
        bodySmall: TextStyle(color: muted, fontSize: 12),
      ),
      dividerTheme: const DividerThemeData(color: line),
    );
    return theme.copyWith(textTheme: GoogleFonts.interTextTheme(theme.textTheme));
  }
}

String txt(Map<String, Object?> row, String key, [String fallback = '']) =>
    row[key]?.toString() ?? fallback;

int number(Map<String, Object?> row, String key) {
  final value = row[key];
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

String rupiah(int value) {
  final digits = value.toString();
  final result = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i != 0 && (digits.length - i) % 3 == 0) result.write('.');
    result.write(digits[i]);
  }
  return 'Rp$result';
}

String shortDate(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  final day = d.day.toString().padLeft(2, '0');
  final month = d.month.toString().padLeft(2, '0');
  return '$day/$month/${d.year}';
}
