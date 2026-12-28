import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';

/// Optical Liquid Glass container powered by `liquid_glass_easy`.
///
/// Uses [lge.LiquidGlassLens] with neutral translucent tinting so it never
/// overrides or distorts the app's user-chosen theme color or Monet scheme.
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
  final bool elevated;
  final bool liteGlass;
  final lge.LiquidGlassTouch? touch;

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
    this.bezelWidth = 16.0,
    this.chromaticAberration = 2.0,
    this.highlightStrength = 1.0,
    this.highContrastScrim = false,
    this.elevated = false,
    this.liteGlass = false,
    this.touch,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final LiquidGlassQuality quality = AppTheme.liquidGlassQualityOf(context);
    final bool isLowPower = quality == LiquidGlassQuality.lowPower;
    final bool isHigh = quality == LiquidGlassQuality.high;

    final Color resolvedTint =
        tintColor ??
        AppTheme.frostedGlassBase(context, highContrast: highContrastScrim);

    final double resolvedBlur;
    final double resolvedRefractionIndex;
    final double resolvedRefractionWidth;
    final double resolvedDispersion;
    final double resolvedHighlight;
    final bool effectiveLiteGlass;

    switch (quality) {
      case LiquidGlassQuality.lowPower:
        effectiveLiteGlass = true;
        resolvedBlur = math.min(
          blurSigma ?? (highContrastScrim ? 1.5 : 0.0),
          1.5,
        );
        resolvedRefractionIndex =
            (1.0 + (refractionStrength / 180.0)).clamp(1.01, 1.12);
        resolvedRefractionWidth = bezelWidth.clamp(4.0, 10.0);
        resolvedDispersion = 0.0;
        resolvedHighlight = highlightStrength * 0.65;
        break;
      case LiquidGlassQuality.balanced:
        effectiveLiteGlass = liteGlass;
        resolvedBlur = (blurSigma ?? (highContrastScrim ? 7.5 : 5.0)).clamp(
          2.0,
          9.0,
        );
        resolvedRefractionIndex =
            (1.0 + ((refractionStrength * 0.52) / 100.0)).clamp(1.02, 1.13);
        resolvedRefractionWidth = (bezelWidth * 0.72).clamp(6.0, 15.0);
        resolvedDispersion = 0.0;
        resolvedHighlight = highlightStrength * 0.72;
        break;
      case LiquidGlassQuality.high:
        effectiveLiteGlass = liteGlass;
        resolvedBlur = (blurSigma ?? (highContrastScrim ? 14.0 : 8.5)).clamp(
          3.5,
          18.0,
        );
        resolvedRefractionIndex =
            (1.0 + ((refractionStrength * 1.08) / 100.0)).clamp(1.04, 1.32);
        resolvedRefractionWidth = bezelWidth.clamp(10.0, 26.0);
        resolvedDispersion = (chromaticAberration * 1.2).clamp(1.2, 5.0);
        resolvedHighlight = highlightStrength * 1.05;
        break;
    }

    final Widget innerChild = Material(
      type: MaterialType.transparency,
      borderRadius: borderRadius,
      child: padding != null ? Padding(padding: padding!, child: child) : child,
    );

    final double cornerRadius = _resolveRadius();
    final lge.LiquidGlassShadow? glassShadow = isLowPower
        ? (elevated
              ? lge.LiquidGlassShadow(
                  blur: 10.0,
                  opacity: isDark ? 0.24 : 0.08,
                  color: Colors.black,
                  cornerRadius: cornerRadius,
                )
              : null)
        : (shadow != null
              ? lge.LiquidGlassShadow(
                  blur: (shadow!.blurRadius * (isHigh ? 0.65 : 0.45)).clamp(
                    2.0,
                    18.0,
                  ),
                  opacity: shadow!.color.a.clamp(0.05, 0.35),
                  color: shadow!.color,
                  cornerRadius: cornerRadius,
                )
              : (elevated
                    ? lge.LiquidGlassShadow(
                        blur: isHigh ? 16.0 : 12.0,
                        opacity: isDark ? 0.30 : 0.10,
                        color: Colors.black,
                        cornerRadius: cornerRadius,
                      )
                    : null));

    // LiquidGlassLens wraps `touch` in LayoutBuilder + SizedBox.fromSize(constraints.biggest),
    // which expands unsized containers to fill loose parents like ListTile.trailing.
    // Restrict spring touch tickers to High Quality mode to minimize idle/tap overhead.
    final lge.LiquidGlassTouch? effectiveTouch =
        (isHigh && width != null && height != null) ? touch : null;

    Widget glassWidget = lge.LiquidGlassLens(
      touch: effectiveTouch,
      style: lge.LiquidGlassStyle(
        shape: lge.LiquidGlassShape.continuousRoundedRectangle(
          cornerRadius: cornerRadius,
        ),
        specular: lge.LiquidGlassLight.specular(
          angle: 39,
          thickness: isHigh ? 2.6 : 1.8,
          intensity: (resolvedHighlight * (isDark ? 0.42 : 0.68)).clamp(
            0.12,
            0.95,
          ),
          color: Colors.white.withValues(alpha: isDark ? 0.28 : 0.72),
        ),
        glow: lge.LiquidGlassLight.glow(
          angle: 129,
          thickness: isHigh ? 5.0 : 3.5,
          intensity: (resolvedHighlight * (isDark ? 0.18 : 0.30)).clamp(
            0.05,
            0.55,
          ),
          color: Colors.white.withValues(alpha: isDark ? 0.10 : 0.26),
        ),
        color: resolvedTint,
        blur: resolvedBlur,
        refractionIndex: resolvedRefractionIndex,
        refractionWidth: resolvedRefractionWidth,
        dispersion: resolvedDispersion,
        saturation: isHigh ? 1.32 : (isLowPower ? 1.08 : 1.16),
        shadow: glassShadow,
        liteGlass: effectiveLiteGlass,
      ),
      child: innerChild,
    );

    if (margin != null || width != null || height != null) {
      glassWidget = Container(
        width: width,
        height: height,
        margin: margin,
        child: glassWidget,
      );
    }

    return glassWidget;
  }
}

/// Circular or pill Liquid Glass icon button for single action icons.
///
/// Renders as an individual refractive glass orb when Liquid Glass is active
/// on mobile, and falls back cleanly to a standard [IconButton] otherwise.
class LiquidGlassIconButton extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final Color? tintColor;
  final Color? iconColor;

  const LiquidGlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 40.0,
    this.tintColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFluent = FluentTheme.isFluent(context);
    final bool isLiquidGlass = !isFluent && AppTheme.isLiquidGlass(context);

    if (!isLiquidGlass) {
      return IconButton(
        icon: icon,
        onPressed: onPressed,
        tooltip: tooltip,
        color: iconColor,
      );
    }

    return LiquidGlassContainer(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
      blurSigma: 5.5,
      refractionStrength: 16.0,
      bezelWidth: 12.0,
      tintColor: tintColor ?? AppTheme.frostedGlassBase(context),
      touch: const lge.LiquidGlassTouch.flexing(
        lge.LiquidGlassFlex(holdScale: 0.06, tapScale: 0.08, stretch: 8),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: BoxConstraints.tightFor(width: size, height: size),
        icon: icon,
        color: iconColor,
        onPressed: onPressed,
        tooltip: tooltip,
      ),
    );
  }
}

/// Capsule-shaped Liquid Glass pill selector / chip for tabs and filters.
class LiquidGlassPill extends StatelessWidget {
  final Widget child;
  final bool selected;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double? height;

  const LiquidGlassPill({
    super.key,
    required this.child,
    this.selected = false,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final Color tint = selected
        ? AppTheme.frostedGlassAccent(
            context,
            colorScheme.primary,
            lightAlpha: 0.20,
            darkAlpha: 0.30,
          )
        : AppTheme.frostedGlassBase(context);

    return LiquidGlassContainer(
      height: height,
      borderRadius: BorderRadius.circular(999),
      blurSigma: 5.5,
      refractionStrength: 14.0,
      bezelWidth: 10.0,
      tintColor: tint,
      touch: onTap != null
          ? const lge.LiquidGlassTouch.flexing(
              lge.LiquidGlassFlex(holdScale: 0.04, tapScale: 0.06, stretch: 10),
            )
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: TextStyle(
              color: selected ? colorScheme.primary : colorScheme.onSurface,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
            child: IconTheme.merge(
              data: IconThemeData(
                color: selected ? colorScheme.primary : colorScheme.onSurface,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Capsule Liquid Glass wrapper for text inputs and search fields.
class LiquidGlassInput extends StatelessWidget {
  final Widget child;
  final double height;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  const LiquidGlassInput({
    super.key,
    required this.child,
    this.height = 44.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      height: height,
      margin: margin,
      padding: padding,
      borderRadius: BorderRadius.circular(height / 2),
      blurSigma: 6.0,
      refractionStrength: 16.0,
      bezelWidth: 12.0,
      tintColor: AppTheme.frostedGlassBase(context),
      child: child,
    );
  }
}

/// Lightweight sculpted glass surface for high-FPS scrolling list and grid items.
///
/// Uses [lge.LiquidGlassLite] with zero backdrop read so scrollable lists keep
/// full 60/120fps performance without per-cell shader overhead or Android
/// stretch-overscroll artifacts.
class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? fallbackColor;
  final Border? fallbackBorder;
  final List<BoxShadow>? fallbackShadow;
  final bool useRealLens;

  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.margin,
    this.padding,
    this.fallbackColor,
    this.fallbackBorder,
    this.fallbackShadow,
    this.useRealLens = false,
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

  static BoxDecoration glassDecoration(
    BuildContext context, {
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(14)),
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surfaceContainerLow;
    final Color topTint = Color.alphaBlend(
      Colors.white.withValues(alpha: isDark ? 0.08 : 0.45),
      surface.withValues(alpha: isDark ? 0.72 : 0.76),
    );
    final Color bottomTint = Color.alphaBlend(
      Colors.white.withValues(alpha: isDark ? 0.03 : 0.25),
      surface.withValues(alpha: isDark ? 0.62 : 0.66),
    );
    final Color borderColor = isDark
        ? Colors.white.withValues(alpha: 0.085)
        : Colors.black.withValues(alpha: 0.06);

    return BoxDecoration(
      borderRadius: borderRadius,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topTint, bottomTint],
      ),
      border: Border.all(color: borderColor, width: 0.5),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
          blurRadius: 10,
          spreadRadius: -3,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFluent = FluentTheme.isFluent(context);
    final bool isLiquidGlass = !isFluent && AppTheme.isLiquidGlass(context);
    final fluent = FluentTheme.of(context);
    final BorderRadius resolvedRadius = isFluent
        ? BorderRadius.circular(fluent.radiusLarge)
        : borderRadius;

    if (isFluent) {
      return Container(
        margin: margin,
        decoration: BoxDecoration(
          color: fallbackColor ?? fluent.cardSurface,
          borderRadius: resolvedRadius,
          border:
              fallbackBorder ??
              Border.all(color: fluent.borderSubtle, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: resolvedRadius,
          child: padding != null ? Padding(padding: padding!, child: child) : child,
        ),
      );
    }

    if (!isLiquidGlass) {
      return Container(
        margin: margin,
        decoration: BoxDecoration(
          color:
              fallbackColor ?? Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: borderRadius,
          border: fallbackBorder,
          boxShadow: fallbackShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: resolvedRadius,
          child: padding != null ? Padding(padding: padding!, child: child) : child,
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isHigh = AppTheme.isLiquidGlassHighQuality(context);
    final colorScheme = Theme.of(context).colorScheme;
    final double cornerRadius = _resolveRadius();
    final Widget inner = ClipRRect(
      borderRadius: resolvedRadius,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: resolvedRadius,
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );

    if (useRealLens && isHigh) {
      final Color lensFill = AppTheme.frostedGlassBase(context);
      Widget lens = lge.LiquidGlassLens(
        style: lge.LiquidGlassStyle(
          shape: lge.LiquidGlassShape.continuousRoundedRectangle(
            cornerRadius: cornerRadius,
          ),
          // Native iOS-style subtle hairline card rim instead of thick bezel.
          specular: lge.LiquidGlassLight.specular(
            angle: 39,
            thickness: 1.4,
            intensity: isDark ? 0.22 : 0.42,
            color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.62),
          ),
          glow: lge.LiquidGlassLight.glow(
            angle: 129,
            thickness: 2.8,
            intensity: isDark ? 0.08 : 0.16,
            color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.22),
          ),
          color: lensFill,
          blur: 7.0,
          refractionIndex: 1.06,
          refractionWidth: 6.0,
          dispersion: 0.6,
          saturation: 1.18,
          shadow: lge.LiquidGlassShadow(
            blur: 12.0,
            opacity: isDark ? 0.18 : 0.05,
            color: Colors.black,
            cornerRadius: cornerRadius,
          ),
        ),
        child: inner,
      );
      if (margin != null) {
        lens = Padding(padding: margin!, child: lens);
      }
      return lens;
    }

    // Native iOS-style subtle card surface across all non-lens tiers:
    // a single crisp hairline border + gentle translucent fill with no heavy
    // glowing white double-bezel.
    final Color cardFill = isDark
        ? Color.alphaBlend(
            Colors.white.withValues(alpha: 0.045),
            colorScheme.surfaceContainerLow.withValues(alpha: 0.88),
          )
        : Color.alphaBlend(
            Colors.white.withValues(alpha: 0.55),
            colorScheme.surfaceContainerLow.withValues(alpha: 0.90),
          );

    Widget lite = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: resolvedRadius,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.075)
              : Colors.black.withValues(alpha: 0.055),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.14 : 0.035),
            blurRadius: 10,
            spreadRadius: -3,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: lge.LiquidGlassLite(
        shape: lge.LiquidGlassShape.continuousRoundedRectangle(
          cornerRadius: cornerRadius,
        ),
        blur: 0.0,
        color: cardFill,
        specular: lge.LiquidGlassLight.specular(
          angle: 39,
          thickness: 0.9,
          intensity: isDark ? 0.12 : 0.24,
          color: Colors.white.withValues(alpha: isDark ? 0.18 : 0.45),
        ),
        glow: lge.LiquidGlassLight.glow(
          angle: 129,
          thickness: 1.4,
          intensity: isDark ? 0.04 : 0.08,
          color: Colors.white.withValues(alpha: isDark ? 0.06 : 0.16),
        ),
        child: inner,
      ),
    );

    if (margin != null) {
      lite = Padding(padding: margin!, child: lite);
    }

    return lite;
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
    final bool isFluent = FluentTheme.isFluent(context);
    final bool isLiquidGlass = !isFluent && AppTheme.isLiquidGlass(context);
    final fluent = FluentTheme.of(context);
    final Color resolvedFallback = isFluent
        ? (fallbackColor ?? fluent.elevatedSurface)
        : (fallbackColor ?? Theme.of(context).colorScheme.surface);

    if (isFluent) {
      return Material(
        color: resolvedFallback,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fluent.radiusLarge),
          side: BorderSide(color: fluent.borderStrong, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: width,
          height: height,
          child: padding != null ? Padding(padding: padding!, child: child) : child,
        ),
      );
    }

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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final LiquidGlassQuality quality = AppTheme.liquidGlassQualityOf(context);
    final bool isLowPower = quality == LiquidGlassQuality.lowPower;
    final bool isHigh = quality == LiquidGlassQuality.high;
    final Color sheetTint = AppTheme.frostedGlassBase(
      context,
      highContrast: true,
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: lge.LiquidGlassLens(
        style: lge.LiquidGlassStyle(
          shape: lge.LiquidGlassShape.continuousRoundedRectangle(
            cornerRadius: _resolveRadius(),
          ),
          specular: lge.LiquidGlassLight.specular(
            angle: 39,
            thickness: isHigh ? 4.5 : 3.5,
            intensity: isDark ? 0.62 : 0.90,
            color: Colors.white.withValues(alpha: isDark ? 0.40 : 0.85),
          ),
          glow: lge.LiquidGlassLight.glow(
            angle: 129,
            thickness: isHigh ? 9.0 : 6.5,
            intensity: isDark ? 0.30 : 0.48,
            color: Colors.white.withValues(alpha: isDark ? 0.18 : 0.38),
          ),
          color: sheetTint,
          blur: isLowPower ? 1.5 : (isHigh ? 14.0 : 7.5),
          refractionIndex: isLowPower ? 1.05 : (isHigh ? 1.18 : 1.08),
          refractionWidth: isLowPower ? 8.0 : (isHigh ? 18.0 : 12.0),
          dispersion: isHigh ? 2.2 : 0.0,
          saturation: isHigh ? 1.25 : 1.12,
          liteGlass: isLowPower,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: borderRadius,
          child: SizedBox(
            width: width,
            height: height,
            child: padding != null ? Padding(padding: padding!, child: child) : child,
          ),
        ),
      ),
    );
  }
}

/// Wraps a scrollable page subtree when Liquid Glass is active to:
/// 1. Disable Android stretch-overscroll (preventing BackdropFilter isolation),
/// 2. Batch sibling [lge.LiquidGlassLens] widgets into a single backdrop read.
class LiquidGlassScrollWrapper extends StatelessWidget {
  final Widget child;

  const LiquidGlassScrollWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final bool isFluent = FluentTheme.isFluent(context);
    final bool isLiquidGlass = !isFluent && AppTheme.isLiquidGlass(context);
    if (!isLiquidGlass) return child;

    return ScrollConfiguration(
      behavior: const MaterialScrollBehavior().copyWith(overscroll: false),
      child: lge.LiquidGlassBatch(child: child),
    );
  }
}
