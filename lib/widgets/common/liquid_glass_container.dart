import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:utopia_music/theme/app_theme.dart';

/// Real optical Liquid Glass surface powered by `liquid_glass_renderer`.
///
/// Uses Impeller refraction shaders via [LiquidGlass.withOwnLayer] when
/// [ui.ImageFilter.isShaderFilterSupported] is true, and gracefully falls back
/// to [LiquidGlass.withOwnLayer(fake: true)] on Skia/desktop software backends.
class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? blurSigma;
  final Color? tintColor;
  final double? width;
  final double? height;
  final BoxShadow? shadow;
  final double refractionStrength;
  final double bezelWidth;
  final double chromaticAberration;
  final double highlightStrength;
  final bool highContrastScrim;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding,
    this.margin,
    this.blurSigma,
    this.tintColor,
    this.width,
    this.height,
    this.shadow,
    this.refractionStrength = 22.0,
    this.bezelWidth = 18.0,
    this.chromaticAberration = 1.6,
    this.highlightStrength = 0.72,
    this.highContrastScrim = false,
  });

  double _resolveRadius() {
    final candidates = [
      borderRadius.topLeft.x,
      borderRadius.topRight.x,
      borderRadius.bottomLeft.x,
      borderRadius.bottomRight.x,
    ];
    return candidates.reduce(math.max);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bool supportsShader = ui.ImageFilter.isShaderFilterSupported;

    final Color resolvedTint =
        tintColor ??
        (highContrastScrim
            ? (isDark
                  ? const Color(0xFF141A26).withValues(alpha: 0.72)
                  : const Color(0xFFF6F9FF).withValues(alpha: 0.72))
            : (isDark
                  ? const Color(0xFF192030).withValues(alpha: 0.34)
                  : Colors.white.withValues(alpha: 0.28)));

    final double resolvedBlur =
        blurSigma ?? (highContrastScrim ? 12.0 : 4.5);
    final double resolvedThickness = (refractionStrength * 0.9).clamp(
      10.0,
      36.0,
    );
    final double resolvedRefractiveIndex = (1.12 + refractionStrength * 0.008)
        .clamp(1.10, 1.42);
    final double resolvedAberration = (chromaticAberration * 0.02).clamp(
      0.0,
      0.10,
    );
    final double resolvedLightIntensity = (highlightStrength * 0.8).clamp(
      0.2,
      0.95,
    );

    final settings = LiquidGlassSettings(
      blur: resolvedBlur,
      thickness: resolvedThickness,
      refractiveIndex: resolvedRefractiveIndex,
      chromaticAberration: resolvedAberration,
      lightAngle: 0.25 * math.pi,
      lightIntensity: resolvedLightIntensity,
      ambientStrength: isDark ? 0.38 : 0.55,
      saturation: 1.25,
      glassColor: resolvedTint,
    );

    final Widget innerChild = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    Widget glassWidget = LiquidGlass.withOwnLayer(
      settings: settings,
      fake: !supportsShader,
      glassContainsChild: false,
      shape: LiquidRoundedSuperellipse(borderRadius: _resolveRadius()),
      child: GlassGlowLayer(
        child: GlassGlow(
          glowColor: isDark ? Colors.white12 : Colors.white24,
          child: innerChild,
        ),
      ),
    );

    if (shadow != null || margin != null || width != null || height != null) {
      glassWidget = Container(
        width: width,
        height: height,
        margin: margin,
        decoration: shadow != null
            ? BoxDecoration(
                borderRadius: borderRadius,
                boxShadow: [shadow!],
              )
            : null,
        child: glassWidget,
      );
    }

    return glassWidget;
  }
}

/// Ambient backdrop with subtle theme-tinted luminosity orbs so Liquid Glass
/// surfaces visibly refract color and depth as content scrolls underneath.
class LiquidGlassBackdrop extends StatelessWidget {
  final Widget child;

  const LiquidGlassBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final tertiary = theme.colorScheme.tertiary;

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF090C14),
                        Color.alphaBlend(
                          primary.withValues(alpha: 0.16),
                          const Color(0xFF0E1424),
                        ),
                        Color.alphaBlend(
                          tertiary.withValues(alpha: 0.12),
                          const Color(0xFF080B11),
                        ),
                      ]
                    : [
                        const Color(0xFFF1F6FE),
                        Color.alphaBlend(
                          primary.withValues(alpha: 0.10),
                          const Color(0xFFE8F0FC),
                        ),
                        Color.alphaBlend(
                          tertiary.withValues(alpha: 0.08),
                          const Color(0xFFF5F8FD),
                        ),
                      ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -60,
          child: IgnorePointer(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    primary.withValues(alpha: isDark ? 0.18 : 0.14),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -60,
          left: -60,
          child: IgnorePointer(
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    tertiary.withValues(alpha: isDark ? 0.14 : 0.11),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Lightweight sculpted glass surface for high-FPS scrolling list and grid items.
///
/// Mirrors [LiquidGlassContainer] sheen and rim highlights without spawning
/// expensive per-cell shader passes inside scrollable lists.
class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? fallbackColor;
  final Border? fallbackBorder;
  final List<BoxShadow>? fallbackShadow;

  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.margin,
    this.padding,
    this.fallbackColor,
    this.fallbackBorder,
    this.fallbackShadow,
  });

  static BoxDecoration glassDecoration(
    BuildContext context, {
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(14)),
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glass = AppTheme.glassOf(context);
    final Color topTint = isDark
        ? const Color(0xFF21293B).withValues(alpha: 0.68)
        : Colors.white.withValues(alpha: 0.72);
    final Color bottomTint = isDark
        ? const Color(0xFF171D2A).withValues(alpha: 0.56)
        : const Color(0xFFEEF4FC).withValues(alpha: 0.58);
    final Color borderColor = glass.enabled
        ? glass.borderColor.withValues(alpha: isDark ? 0.28 : 0.88)
        : Colors.white.withValues(alpha: isDark ? 0.24 : 0.84);

    return BoxDecoration(
      borderRadius: borderRadius,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topTint, bottomTint],
      ),
      border: Border.all(color: borderColor, width: 1.0),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.26 : 0.06),
          blurRadius: 14,
          spreadRadius: -2,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLiquidGlass = AppTheme.isLiquidGlass(context);
    final BoxDecoration decoration = isLiquidGlass
        ? glassDecoration(context, borderRadius: borderRadius)
        : BoxDecoration(
            color:
                fallbackColor ?? Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: borderRadius,
            border: fallbackBorder,
            boxShadow: fallbackShadow,
          );

    return Container(
      margin: margin,
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: borderRadius,
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );
  }
}

/// Optical translucent Liquid Glass wrapper for modals, dialogs, and bottom sheets.
class LiquidGlassSheetSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final Color? fallbackColor;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  const LiquidGlassSheetSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(24)),
    this.fallbackColor,
    this.padding,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLiquidGlass = AppTheme.isLiquidGlass(context);
    final Color resolvedFallback =
        fallbackColor ?? Theme.of(context).colorScheme.surface;

    if (!isLiquidGlass) {
      return Material(
        color: resolvedFallback,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: width,
          height: height,
          child: padding != null ? Padding(padding: padding!, child: child) : child,
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: LiquidGlassContainer(
        width: width,
        height: height,
        padding: padding,
        borderRadius: borderRadius,
        highContrastScrim: true,
        refractionStrength: 18.0,
        blurSigma: 14.0,
        chromaticAberration: 1.2,
        highlightStrength: 0.78,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: borderRadius,
          child: child,
        ),
      ),
    );
  }
}
