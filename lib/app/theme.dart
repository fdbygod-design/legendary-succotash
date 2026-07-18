import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Brutalist Swiss design tokens for Folio Studio.
///
/// Chrome typography is Inter (high-contrast grotesque); screenplay rendering
/// uses Courier Prime. Colors are referenced by role from widgets via
/// [Theme.of] or [AppTheme] constants — never inlined as raw hex elsewhere.
class AppTheme {
  AppTheme._();

  // Brand palette (see brand identity).
  static const Color primary = Color(0xFF1C1C1E);
  static const Color secondary = Color(0xFF636366);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF2F2F7);
  static const Color text = Color(0xFF1C1C1E);
  static const Color accent = Color(0xFF000000);
  static const Color error = Color(0xFFB00020);
  static const Color divider = Color(0xFFE5E5EA);
  static const Color skeleton = Color(0xFFEDEDF0);

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final interText = GoogleFonts.interTextTheme(base.textTheme);

    return base.copyWith(
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: secondary,
        surface: surface,
        error: error,
        onPrimary: background,
        onSecondary: background,
        onSurface: text,
      ),
      scaffoldBackgroundColor: background,
      textTheme: interText,
      primaryTextTheme: GoogleFonts.interTextTheme(base.primaryTextTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: text,
        ),
      ),
      dividerColor: divider,
      inputDecorationTheme: _inputDecorationTheme,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: background,
          minimumSize: const Size.fromHeight(56),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: text, width: 2),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: background,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: text, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: background,
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: text,
        ),
        side: const BorderSide(color: text, width: 1.5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: primary,
        contentTextStyle: GoogleFonts.inter(
          color: background,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
      ),
    );
  }

  static const InputDecorationTheme _inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: surface,
    labelStyle: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: secondary,
      letterSpacing: 0.4,
    ),
    hintStyle: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: secondary,
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: text, width: 2),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: text, width: 2),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: accent, width: 2.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: error, width: 2),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: error, width: 2.5),
    ),
  );

  /// Screenplay body text (Courier Prime).
  static TextStyle screenplayBody({Color? color}) => GoogleFonts.courierPrime(
        fontSize: 14,
        height: 1.55,
        color: color ?? text,
      );

  /// Centered character cue (Courier Prime, bold).
  static TextStyle screenplayCue({Color? color}) => GoogleFonts.courierPrime(
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: color ?? text,
      );

  /// Action / scene direction block (Courier Prime, full width).
  static TextStyle screenplayAction({Color? color}) => GoogleFonts.courierPrime(
        fontSize: 13.5,
        height: 1.5,
        color: color ?? secondary,
      );
}
