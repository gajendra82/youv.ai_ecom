import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ── Brand palette ─────────────────────────────────────────────────────────
  static const lightPink = Color(0xFFFDEDED);
  static const primaryPink = Color(0xFFD79096);
  static const darkRose = Color(0xFF7A3F47);
  static const gold = Color(0xFFF5C36A);
  static const bronze = Color(0xFFA6553F);
  static const whiteOverlay = Color(0x99FFFFFF);
  static const darkBgStart = Color(0xFF0F0A0A);
  static const darkBgEnd = Color(0xFF241618);

  // ── Mapped tokens ─────────────────────────────────────────────────────────
  static const primary = primaryPink;
  static const primaryDeep = darkRose;
  static const sidebar = darkRose;

  static const background = lightPink;
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = lightPink;

  static const border = bronze;
  static const hairline = Color(0x66A6553F);
  static const tint = Color(0xFFF8E8EA);
  static const hover = Color(0xFFF5E0E2);

  static const text = darkRose;
  static const subText = Color(0xFF9B5A63);
  static const dark = darkRose;

  static const success = Color(0xFF5BA87A);
  static const warning = gold;
  static const danger = Color(0xFFC44D4D);
  static const error = Color(0xFFC44D4D);
  static const aiGold = gold;

  // ── Legacy aliases ──────────────────────────────────────────────────────────
  static const darkMaroon = darkRose;
  static const deepBrick = bronze;
  static const mediumRose = primaryPink;
  static const lightMauve = tint;
  static const mauveLight = tint;
  static const accent = gold;
  static const goldLight = Color(0xFFFBE8C3);
  static const goldDark = gold;
  static const blueSoft = tint;
  static const maroon = darkRose;
  static const pink = primaryPink;
  static const roseSoft = tint;
  static const pinkSoft = lightPink;
  static const pinkTint = tint;
  static const pinkLight = lightPink;
  static const pinkMedium = primaryPink;

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const gradientColors = [
    darkBgStart,
    darkBgEnd,
    darkRose,
  ];

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPink, darkRose],
  );

  static const LinearGradient heroBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkBgStart, darkBgEnd],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, bronze],
  );

  static const LinearGradient softPinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lightPink, Color(0xFFFFFFFF)],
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
        color: Color(0x1A7A3F47),
        blurRadius: 18,
        offset: Offset(0, 8),
      ),
    ],
    shadowLift: [
      BoxShadow(
        color: Color(0x287A3F47),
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
      hairline: BorderSide.lerp(hairline, other.hairline, t) ?? hairline,
      hairlineBold:
          BorderSide.lerp(hairlineBold, other.hairlineBold, t) ?? hairlineBold,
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

    final colorScheme = ColorScheme.light(
      primary: AppColors.primaryDeep,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.darkRose,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      error: AppColors.error,
      onError: Colors.white,
      outline: AppColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: colorScheme,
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
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.text,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryDeep,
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
          foregroundColor: AppColors.primaryDeep,
          side: const BorderSide(color: AppColors.border, width: 1),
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
        backgroundColor: AppColors.darkBgEnd,
        contentTextStyle:
            GoogleFonts.inter(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primaryPink, width: 1.5),
        ),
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
