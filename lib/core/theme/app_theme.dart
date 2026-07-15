import 'package:flutter/material.dart';

class CloakScanColors {
  static const Color primary = Color(0xFF00FF66);
  static const Color background = Color(0xFF0E0E10);
  static const Color surface = Color(0xFF1A1A1E);
  static const Color secondary = Color(0xFF121214);
  static const Color text = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF9A9A9F);
  static const Color danger = Color(0xFFFF4D4D);
}

class CloakScanTheme {
  static const String monoFont = 'JetBrainsMono';
  static const String sansFont = 'Inter';

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: CloakScanColors.background,
        colorScheme: const ColorScheme.dark(
          primary: CloakScanColors.primary,
          onPrimary: CloakScanColors.secondary,
          surface: CloakScanColors.surface,
          onSurface: CloakScanColors.text,
          error: CloakScanColors.danger,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: CloakScanColors.background,
          foregroundColor: CloakScanColors.text,
          elevation: 0,
          centerTitle: false,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: CloakScanColors.primary,
          foregroundColor: CloakScanColors.secondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: CloakScanColors.surface,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            borderSide: BorderSide(color: CloakScanColors.primary, width: 1.5),
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            borderSide: BorderSide(color: CloakScanColors.primary, width: 1.5),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
            borderSide: BorderSide(color: CloakScanColors.primary, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          hintStyle: const TextStyle(color: CloakScanColors.textMuted),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: CloakScanColors.primary,
            foregroundColor: CloakScanColors.secondary,
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: CloakScanColors.primary,
          ),
        ),
        cardTheme: const CardThemeData(
          color: CloakScanColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: CloakScanColors.surface,
          thickness: 1,
        ),
        fontFamily: 'Inter',
      );

  static TextStyle get mono => const TextStyle(
        fontFamily: 'JetBrainsMono',
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      );

  static TextStyle get monoLabel => const TextStyle(
        fontFamily: 'JetBrainsMono',
        fontWeight: FontWeight.w500,
        fontSize: 11,
        letterSpacing: 1.2,
        color: CloakScanColors.textMuted,
      );
}
