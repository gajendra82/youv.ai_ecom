import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ── Luxury neutral palette (derived from reference) ───────────────────────
  static const background = Color(0xFFF3ECE3); // warm porcelain
  static const surface = Color(0xFFFFFFFF); // pure surface for material quality
  static const surfaceMuted = Color(0xFFF8F2EA); // warm paper

  // Accent is restrained: used for AI, CTAs, and “premium” highlights.
  static const primary = Color(0xFF1E1D1B); // rich charcoal (Apple-like)
  static const primaryDeep = Color(0xFF141312);
  static const aiGold = Color(0xFFB79A5F); // muted gold accent

  // Warm neutrals for structure
  static const border = Color(0xFFE6DDD2); // hairline on warm bg
  static const hairline = Color(0xFFF0E8DE);
  static const tint = Color(0xFFEEE6DD); // gentle selection tint
  // Legacy soft-pink tokens remapped to neutrals (kept for compatibility)
  static const pinkTint = Color(0xFFEEE6DD);
  static const pinkLight = Color(0xFFF8F2EA);
  static const pinkMedium = Color(0xFFB79A5F);

  // Text
  static const text = Color(0xFF1C1B1A);
  static const subText = Color(0xFF6F6A65);

  // Semantic
  static const success = Color(0xFF2F6E52);
  static const danger = Color(0xFFB42318);
  static const dark = Color(0xFF1C1B1A);

  // ── Legacy aliases — every existing screen compiles unchanged ─────────────
  static const darkMaroon = primaryDeep;
  static const deepBrick = aiGold;
  static const mediumRose = aiGold;
  static const lightMauve = tint;
  static const mauveLight = tint;
  static const accent = aiGold;
  static const goldLight = Color(0xFFF4E8D3);
  static const goldDark = aiGold;
  static const blueSoft = tint;
  static const maroon = primary;
  static const pink = aiGold;
  static const roseSoft = tint;
  static const pinkSoft = tint;

  // ── Gradient stops ────────────────────────────────────────────────────────
  static const gradientColors = [
    Color(0xFF1E1D1B),
    Color(0xFF1E1D1B),
    Color(0xFF1E1D1B),
  ];

  // ── Brand gradient (kept for legacy code paths; intentionally subtle) ─────
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E1D1B), Color(0xFF1E1D1B)],
  );

  // ── Hero gradient — charcoal with warm depth ──────────────────────────────
  static const LinearGradient heroBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF141312), Color(0xFF1E1D1B)],
  );

  // ── AI / Gold gradient — restrained, premium ─────────────────────────────
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD9C39A), Color(0xFFB79A5F)],
  );

  // ── Soft card wash ────────────────────────────────────────────────────────
  static const LinearGradient softPinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF8F2EA), Color(0xFFF3ECE3)],
  );
}

@immutable
class YouvTheme extends ThemeExtension<YouvTheme> {
  const YouvTheme({
    required this.hairline,
    required this.hairlineBold,
    required this.shadowSoft,
    required this.shadowLift,
    required this.motionFast,
    required this.motionBase,
    required this.motionSlow,
    required this.motionCurve,
  });

  final BorderSide hairline;
  final BorderSide hairlineBold;
  final List<BoxShadow> shadowSoft;
  final List<BoxShadow> shadowLift;
  final Duration motionFast;
  final Duration motionBase;
  final Duration motionSlow;
  final Curve motionCurve;

  static const light = YouvTheme(
    hairline: BorderSide(color: AppColors.hairline, width: 1),
    hairlineBold: BorderSide(color: AppColors.border, width: 1),
    shadowSoft: [
      BoxShadow(
        color: Color(0x12000000),
        blurRadius: 18,
        offset: Offset(0, 8),
      ),
    ],
    shadowLift: [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 28,
        offset: Offset(0, 14),
      ),
    ],
    motionFast: Duration(milliseconds: 160),
    motionBase: Duration(milliseconds: 220),
    motionSlow: Duration(milliseconds: 420),
    motionCurve: Curves.easeOutCubic,
  );

  @override
  YouvTheme copyWith({
    BorderSide? hairline,
    BorderSide? hairlineBold,
    List<BoxShadow>? shadowSoft,
    List<BoxShadow>? shadowLift,
    Duration? motionFast,
    Duration? motionBase,
    Duration? motionSlow,
    Curve? motionCurve,
  }) {
    return YouvTheme(
      hairline: hairline ?? this.hairline,
      hairlineBold: hairlineBold ?? this.hairlineBold,
      shadowSoft: shadowSoft ?? this.shadowSoft,
      shadowLift: shadowLift ?? this.shadowLift,
      motionFast: motionFast ?? this.motionFast,
      motionBase: motionBase ?? this.motionBase,
      motionSlow: motionSlow ?? this.motionSlow,
      motionCurve: motionCurve ?? this.motionCurve,
    );
  }

  @override
  YouvTheme lerp(ThemeExtension<YouvTheme>? other, double t) {
    if (other is! YouvTheme) return this;
    return YouvTheme(
      hairline: BorderSide.lerp(hairline, other.hairline, t)!,
      hairlineBold: BorderSide.lerp(hairlineBold, other.hairlineBold, t)!,
      shadowSoft: t < 0.5 ? shadowSoft : other.shadowSoft,
      shadowLift: t < 0.5 ? shadowLift : other.shadowLift,
      motionFast: t < 0.5 ? motionFast : other.motionFast,
      motionBase: t < 0.5 ? motionBase : other.motionBase,
      motionSlow: t < 0.5 ? motionSlow : other.motionSlow,
      motionCurve: t < 0.5 ? motionCurve : other.motionCurve,
    );
  }
}

extension YouvThemeX on BuildContext {
  YouvTheme get youv => Theme.of(this).extension<YouvTheme>() ?? YouvTheme.light;
}

class AppTheme {
  static ThemeData get light {
    final textTheme = GoogleFonts.interTextTheme().copyWith(
      displayLarge: GoogleFonts.playfairDisplay(
        color: AppColors.text,
        fontWeight: FontWeight.w600,
        fontSize: 38,
        height: 1.04,
        letterSpacing: -1.2,
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        color: AppColors.text,
        fontWeight: FontWeight.w600,
        fontSize: 32,
        height: 1.06,
        letterSpacing: -1.0,
      ),
      titleLarge: GoogleFonts.inter(
        color: AppColors.text,
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 1.18,
        letterSpacing: -0.8,
      ),
      titleMedium: GoogleFonts.inter(
        color: AppColors.text,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.22,
        letterSpacing: -0.2,
      ),
      bodyLarge: GoogleFonts.inter(
        color: AppColors.text,
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: GoogleFonts.inter(
        color: AppColors.subText,
        fontSize: 12,
        height: 1.55,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: GoogleFonts.inter(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        letterSpacing: 0.2,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.aiGold,
        primary: AppColors.primary,
        secondary: AppColors.aiGold,
        surface: AppColors.surface,
        brightness: Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.inter(
          color: AppColors.text,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.hairline, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.tint,
        side: const BorderSide(color: AppColors.hairline, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle:
            GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          textStyle:
              GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.hairline, width: 1),
          textStyle:
              GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.tint,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
      dividerTheme:
          const DividerThemeData(color: AppColors.hairline, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.primaryDeep,
        contentTextStyle:
            GoogleFonts.inter(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      extensions: const [
        YouvTheme.light,
      ],
      textTheme: textTheme,
    );
  }
}
