import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ── Brand gradient: original pink/rose palette ────────────────────────────
  static const darkMaroon = Color(0xFF4A2524); // deepest – text / dark brand
  static const deepBrick  = Color(0xFF663635); // primary brand / CTAs
  static const mediumRose = Color(0xFFC89FA1); // secondary / mid accent
  static const lightMauve = Color(0xFFEAABAD); // light highlight / chips

  // ── Core surface ──────────────────────────────────────────────────────────
  static const background  = Color(0xFFFAF5F5); // warm pink off-white
  static const surface     = Colors.white;
  static const mauveLight  = Color(0xFFF5EBEB); // very soft pink tint
  static const surfaceTint = Color(0xFFF5EBEB); // alias used in new screens
  static const border      = Color(0xFFE8DCDC); // warm mauve-gray

  // ── Text ──────────────────────────────────────────────────────────────────
  static const text    = Color(0xFF2D1F1F); // near-black maroon-tinted
  static const subText = Color(0xFF8A7070); // muted mauve-gray

  // ── Semantic ──────────────────────────────────────────────────────────────
  static const accent    = Color(0xFFD4A0A2); // warm coral
  static const success   = Color(0xFF3A7D44); // forest green
  static const goldLight = Color(0xFFFFF3CD);
  static const goldDark  = Color(0xFFB8860B);
  static const blueSoft  = Color(0xFFF5EEEB);

  // ── AI accent — kept gold so AI elements stand out from pink brand ────────
  static const aiGold    = Color(0xFFCDAE7E);
  static const primary   = deepBrick; // alias used in new screens
  static const dark      = Color(0xFF2D1F1F);

  // ── Legacy aliases ────────────────────────────────────────────────────────
  static const maroon   = deepBrick;
  static const pink     = deepBrick;
  static const roseSoft = mauveLight;
  static const pinkSoft = mauveLight;

  // ── Gradient stops ────────────────────────────────────────────────────────
  static const gradientColors = [
    Color(0xFFEAABAD),
    Color(0xFFC89FA1),
    Color(0xFF663635),
    Color(0xFF4A2524),
  ];

  // ── Brand gradient — original pink → maroon ───────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.3, 0.7, 1.0],
    colors: [
      Color(0xFFEAABAD),
      Color(0xFFC89FA1),
      Color(0xFF663635),
      Color(0xFF4A2524),
    ],
  );

  // ── AI / Gold gradient — used only for AI score elements ─────────────────
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE8CB8A),
      Color(0xFFCDAE7E),
      Color(0xFFB8956A),
    ],
  );

  // ── Hero background — deep maroon/rose for dark hero sections ─────────────
  static const LinearGradient heroBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF3D1F1F),
      Color(0xFF5A2E2E),
      Color(0xFF663635),
    ],
  );
}

class AppTheme {
  static ThemeData get light {
    final textTheme = GoogleFonts.poppinsTextTheme().copyWith(
      titleLarge: GoogleFonts.poppins(
        color: AppColors.text,
        fontWeight: FontWeight.w700,
        fontSize: 32,
        letterSpacing: -0.5,
      ),
      headlineSmall: GoogleFonts.poppins(
        color: AppColors.text,
        fontWeight: FontWeight.w600,
        fontSize: 18,
        letterSpacing: -0.2,
      ),
      bodyLarge: GoogleFonts.poppins(
        color: AppColors.text,
        fontSize: 15,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: GoogleFonts.poppins(
        color: AppColors.subText,
        fontSize: 13,
      ),
      labelLarge: GoogleFonts.poppins(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        letterSpacing: 0.3,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.deepBrick,
        primary: AppColors.deepBrick,
        secondary: AppColors.mediumRose,
        surface: AppColors.surface,
        brightness: Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          color: AppColors.text,
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 0.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.surfaceTint,
        side: const BorderSide(color: AppColors.border, width: 0.8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepBrick,
          foregroundColor: Colors.white,
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepBrick,
          side: const BorderSide(color: AppColors.deepBrick),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.surfaceTint,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 0.8),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkMaroon,
        contentTextStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: textTheme,
    );
  }
}
