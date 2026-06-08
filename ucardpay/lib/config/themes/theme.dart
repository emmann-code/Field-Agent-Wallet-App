import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Brand Palette (mirrored from HTML mockup) ───────────────────────────────
const Color kPurple        = Color(0xFF7F77DD);
const Color kPurpleDark    = Color(0xFF3C3489);
const Color kPurpleMid     = Color(0xFFAFA9EC);
const Color kPurpleLight   = Color(0xFFEEEDFE);

const Color kTeal          = Color(0xFF1D9E75);
const Color kTealLight     = Color(0xFFE1F5EE);

const Color kRed           = Color(0xFFE24B4A);
const Color kRedLight      = Color(0xFFFCEBEB);

const Color kAmber         = Color(0xFFEF9F27);
const Color kAmberLight    = Color(0xFFFAEEDA);

const Color kBg            = Color(0xFFF8F7FF);
const Color kCard          = Color(0xFFFFFFFF);
const Color kText          = Color(0xFF1a1a2e);
const Color kText2         = Color(0xFF6B6B8A);
const Color kBorder        = Color(0x267F77DD); // rgba(127,119,221,0.15)

// ─── Legacy Mappings for Backward Compatibility ──────────────────────────────
const Color purplePrimary = kPurple;
const Color purplePrimaryLight = kPurpleLight;
const Color purplePrimaryDark = kPurpleDark;

const Color greenSecondary = kTeal;
const Color greenSecondaryLight = kTealLight;
const Color greenSecondaryDark = kTeal;
const Color greenTertiary = kTeal;
const Color greenTertiaryDark = kTeal;

const Color redTertiary = kRed;
const Color redTertiaryLight = kRedLight;
const Color redTertiaryDark = kRed;

const Color backgroundLight = kBg;
const Color white = kCard;

const Color black = kText;
const Color blackDark = kText;
const Color grey = kText2;
const Color darkgrey = kText2;
const Color unselected = kText2;

const Color blackOpacity20 = Color(0x14000000);
const Color blackOpacity60 = Color(0x3C000000);
const Color blackOpacity80 = Color(0x50000000);
const Color blackOpacity120 = Color(0x78000000);
const Color blackOpacity180 = Color(0xB4000000);

const Color inputFieldColor = Color(0x0C000000);

// ─── Typography & Theme Building ─────────────────────────────────────────────
// Body: DM Sans  |  Display/Heading: Sora

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: kBg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kPurple,
      primary: kPurple,
      secondary: kTeal,
      error: kRed,
      surface: kCard,
    ),
    textTheme: GoogleFonts.dmSansTextTheme(
      const TextTheme(
        displayLarge: TextStyle(color: kText),
        displayMedium: TextStyle(color: kText),
        displaySmall: TextStyle(color: kText),
        headlineLarge: TextStyle(color: kText),
        headlineMedium: TextStyle(color: kText),
        headlineSmall: TextStyle(color: kText),
        titleLarge: TextStyle(color: kText),
        titleMedium: TextStyle(color: kText),
        titleSmall: TextStyle(color: kText),
        bodyLarge: TextStyle(color: kText),
        bodyMedium: TextStyle(color: kText),
        bodySmall: TextStyle(color: kText),
        labelLarge: TextStyle(color: kText),
        labelMedium: TextStyle(color: kText),
        labelSmall: TextStyle(color: kText),
      ),
    ),
    fontFamily: GoogleFonts.dmSans().fontFamily,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: const IconThemeData(color: kText),
      titleTextStyle: GoogleFonts.sora(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: kText,
      ),
    ),
    cardTheme: CardThemeData(
      color: kCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: kBorder),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kPurple, width: 1.5),
      ),
      hintStyle: const TextStyle(color: kText2, fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: kPurple,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.sora(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: kText,
      contentTextStyle: GoogleFonts.dmSans(color: Colors.white),
    ),
  );
}
