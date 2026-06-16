import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class YouvSpacing {
  static const double x4 = 4;
  static const double x8 = 8;
  static const double x12 = 12;
  static const double x16 = 16;
  static const double x20 = 20;
  static const double x24 = 24;
  static const double x28 = 28;
  static const double x32 = 32;
  static const double x40 = 40;
  static const double x48 = 48;
}

class YouvRadii {
  static const double s = 14;
  static const double m = 18;
  static const double l = 24;
  static const double xl = 28;
  static const double pill = 999;
}

class YouvMotion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 420);
  static const Curve curve = Curves.easeOutCubic;
}

class YouvSurfaces {
  static BoxDecoration card({
    Color? color,
    double radius = YouvRadii.l,
    BorderSide border = const BorderSide(color: AppColors.hairline, width: 1),
    List<BoxShadow> shadows = const [],
  }) {
    return BoxDecoration(
      color: color ?? Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.fromBorderSide(border),
      boxShadow: shadows,
    );
  }

  static BoxDecoration inset({
    double radius = YouvRadii.l,
  }) {
    return BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.hairline, width: 1),
    );
  }
}

class YouvText {
  static TextStyle? display(BuildContext context) =>
      Theme.of(context).textTheme.displayMedium;
  static TextStyle? title(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge;
  static TextStyle? subtitle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium;
  static TextStyle? body(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge;
  static TextStyle? meta(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium;
}

class YouvIconButton extends StatelessWidget {
  const YouvIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.semanticLabel,
    this.tone = YouvIconButtonTone.neutral,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final YouvIconButtonTone tone;

  @override
  Widget build(BuildContext context) {
    final youv = context.youv;
    final bg = tone == YouvIconButtonTone.neutral
        ? Colors.white
        : AppColors.primaryDeep;
    final fg = tone == YouvIconButtonTone.neutral ? AppColors.text : Colors.white;
    final border = tone == YouvIconButtonTone.neutral
        ? AppColors.hairline
        : Colors.white.withValues(alpha: 0.14);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(YouvRadii.s),
            border: Border.all(color: border),
            boxShadow: tone == YouvIconButtonTone.neutral ? youv.shadowSoft : const [],
          ),
          child: Icon(icon, color: fg, size: 20),
        ),
      ),
    );
  }
}

enum YouvIconButtonTone { neutral, inverse }

class YouvPrimaryButton extends StatelessWidget {
  const YouvPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.trailing,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(YouvRadii.m),
          ),
        ),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 10),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class YouvPill extends StatelessWidget {
  const YouvPill({
    super.key,
    required this.label,
    this.leading,
    this.tone = YouvPillTone.neutral,
  });

  final String label;
  final Widget? leading;
  final YouvPillTone tone;

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.surfaceMuted;
    Color fg = AppColors.text;
    Color border = AppColors.hairline;
    if (tone == YouvPillTone.ai) {
      bg = AppColors.surfaceMuted;
      fg = AppColors.text;
      border = AppColors.hairline;
    } else if (tone == YouvPillTone.gold) {
      bg = AppColors.surfaceMuted;
      fg = AppColors.text;
      border = AppColors.hairline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(YouvRadii.pill),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: YouvText.meta(context)?.copyWith(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

enum YouvPillTone { neutral, ai, gold }

class YouvAmbientGlow extends StatefulWidget {
  const YouvAmbientGlow({
    super.key,
    required this.child,
    this.intensity = 1,
  });

  final Widget child;
  final double intensity;

  @override
  State<YouvAmbientGlow> createState() => _YouvAmbientGlowState();
}

class _YouvAmbientGlowState extends State<YouvAmbientGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        final pulse = (0.5 - (t - 0.5).abs()) * 2; // 0..1
        final alpha = ((0.10 + (0.08 * pulse)) * widget.intensity)
            .clamp(0.0, 0.22)
            .toDouble();
        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(
                        lerpDouble(-0.4, 0.5, t)!,
                        lerpDouble(-0.2, 0.6, 1 - t)!,
                      ),
                      radius: 1.2,
                      colors: [
                        AppColors.aiGold.withValues(alpha: alpha),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            child ?? const SizedBox.shrink(),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class YouvGlass extends StatelessWidget {
  const YouvGlass({
    super.key,
    required this.child,
    this.radius = YouvRadii.xl,
  });

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class YouvHairline extends StatelessWidget {
  const YouvHairline({super.key, this.indent = 0, this.endIndent = 0});
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppColors.hairline,
      indent: indent,
      endIndent: endIndent,
    );
  }
}

