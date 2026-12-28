import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:utopia_music/theme/fluent_theme.dart';

/// Visual/power quality tier for Liquid Glass rendering.
enum LiquidGlassQuality { lowPower, balanced, high }

/// Theme extension providing optical styling tokens for Liquid Glass surfaces.
@immutable
class LiquidGlassThemeExtension
    extends ThemeExtension<LiquidGlassThemeExtension> {
  final bool enabled;
  final LiquidGlassQuality quality;
  final bool lowPower;
  final Color glassTint;
  final Color glassSecondaryTint;
  final Color borderColor;
  final Color highlightColor;
  final double blurSigma;

  const LiquidGlassThemeExtension({
    required this.enabled,
    this.quality = LiquidGlassQuality.balanced,
    bool? lowPower,
    required this.glassTint,
    required this.glassSecondaryTint,
    required this.borderColor,
    required this.highlightColor,
    this.blurSigma = 24.0,
  }) : lowPower = lowPower ?? (quality == LiquidGlassQuality.lowPower);

  static const LiquidGlassThemeExtension disabled = LiquidGlassThemeExtension(
    enabled: false,
    quality: LiquidGlassQuality.balanced,
    lowPower: false,
    glassTint: Colors.transparent,
    glassSecondaryTint: Colors.transparent,
    borderColor: Colors.transparent,
    highlightColor: Colors.transparent,
    blurSigma: 0.0,
  );

  @override
  LiquidGlassThemeExtension copyWith({
    bool? enabled,
    LiquidGlassQuality? quality,
    bool? lowPower,
    Color? glassTint,
    Color? glassSecondaryTint,
    Color? borderColor,
    Color? highlightColor,
    double? blurSigma,
  }) {
    final resolvedQuality = quality ??
        (lowPower == true
            ? LiquidGlassQuality.lowPower
            : (lowPower == false && this.quality == LiquidGlassQuality.lowPower
                  ? LiquidGlassQuality.balanced
                  : this.quality));
    return LiquidGlassThemeExtension(
      enabled: enabled ?? this.enabled,
      quality: resolvedQuality,
      lowPower: lowPower ?? (resolvedQuality == LiquidGlassQuality.lowPower),
      glassTint: glassTint ?? this.glassTint,
      glassSecondaryTint: glassSecondaryTint ?? this.glassSecondaryTint,
      borderColor: borderColor ?? this.borderColor,
      highlightColor: highlightColor ?? this.highlightColor,
      blurSigma: blurSigma ?? this.blurSigma,
    );
  }

  @override
  LiquidGlassThemeExtension lerp(
    covariant ThemeExtension<LiquidGlassThemeExtension>? other,
    double t,
  ) {
    if (other is! LiquidGlassThemeExtension) return this;
    return LiquidGlassThemeExtension(
      enabled: t < 0.5 ? enabled : other.enabled,
      quality: t < 0.5 ? quality : other.quality,
      lowPower: t < 0.5 ? lowPower : other.lowPower,
      glassTint: Color.lerp(glassTint, other.glassTint, t) ?? glassTint,
      glassSecondaryTint:
          Color.lerp(glassSecondaryTint, other.glassSecondaryTint, t) ??
          glassSecondaryTint,
      borderColor: Color.lerp(borderColor, other.borderColor, t) ?? borderColor,
      highlightColor:
          Color.lerp(highlightColor, other.highlightColor, t) ?? highlightColor,
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t) ?? blurSigma,
    );
  }

  static double? lerpDouble(num? a, num? b, double t) {
    if (a == null && b == null) return null;
    final start = (a ?? 0).toDouble();
    final end = (b ?? 0).toDouble();
    return start + (end - start) * t;
  }
}

/// Builds light and dark [ThemeData] for Material 3, Android Monet, and Liquid Glass.
class AppTheme {
  const AppTheme._();

  static ThemeData buildTheme({
    required Brightness brightness,
    required Color seedColor,
    required bool enableLiquidGlass,
    bool enableLiquidGlassLowPower = false,
    LiquidGlassQuality? liquidGlassQuality,
    ColorScheme? dynamicScheme,
    String? fontFamily,
    List<String>? fontFamilyFallback,
  }) {
    final bool isDark = brightness == Brightness.dark;
    final LiquidGlassQuality resolvedQuality = liquidGlassQuality ??
        (enableLiquidGlassLowPower
            ? LiquidGlassQuality.lowPower
            : LiquidGlassQuality.balanced);
    final ColorScheme effectiveScheme =
        dynamicScheme ??
        ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: brightness,
        );
    final baseTextTheme = fontFamilyFallback != null
        ? const TextTheme(
            bodyLarge: TextStyle(),
            bodyMedium: TextStyle(),
            titleMedium: TextStyle(),
          ).apply(fontFamilyFallback: fontFamilyFallback)
        : null;

    if (!enableLiquidGlass) {
      return ThemeData(
        colorScheme: effectiveScheme,
        useMaterial3: true,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        textTheme: baseTextTheme,
        extensions: const [
          LiquidGlassThemeExtension.disabled,
          FluentThemeExtension.disabled,
        ],
      );
    }

    // Neutral frosted glass surfaces: white backing in light mode, dark
    // charcoal backing in dark mode, independent of seed/Monet palette.
    final Color darkBase = const Color(0xFF15161D);
    final Color glassSurface = switch (resolvedQuality) {
      LiquidGlassQuality.lowPower =>
        isDark
            ? darkBase.withValues(alpha: 0.76)
            : Colors.white.withValues(alpha: 0.78),
      LiquidGlassQuality.balanced =>
        isDark
            ? darkBase.withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.74),
      LiquidGlassQuality.high =>
        isDark
            ? darkBase.withValues(alpha: 0.56)
            : Colors.white.withValues(alpha: 0.58),
    };
    final Color glassSecondary = switch (resolvedQuality) {
      LiquidGlassQuality.lowPower =>
        isDark
            ? darkBase.withValues(alpha: 0.86)
            : Colors.white.withValues(alpha: 0.88),
      LiquidGlassQuality.balanced =>
        isDark
            ? darkBase.withValues(alpha: 0.84)
            : Colors.white.withValues(alpha: 0.85),
      LiquidGlassQuality.high =>
        isDark
            ? darkBase.withValues(alpha: 0.74)
            : Colors.white.withValues(alpha: 0.76),
    };
    final Color border = isDark
        ? Colors.white.withValues(alpha: 0.18)
        : Colors.white.withValues(alpha: 0.82);
    final Color highlight = isDark
        ? Colors.white.withValues(alpha: 0.28)
        : Colors.white.withValues(alpha: 0.94);

    final glassExtension = LiquidGlassThemeExtension(
      enabled: true,
      quality: resolvedQuality,
      lowPower: resolvedQuality == LiquidGlassQuality.lowPower,
      glassTint: glassSurface,
      glassSecondaryTint: glassSecondary,
      borderColor: border,
      highlightColor: highlight,
      blurSigma: switch (resolvedQuality) {
        LiquidGlassQuality.lowPower => 1.5,
        LiquidGlassQuality.balanced => 5.5,
        LiquidGlassQuality.high => 12.0,
      },
    );

    final Color tooltipBg = isDark
        ? const Color(0xFF1F1F24).withValues(alpha: 0.92)
        : Colors.white.withValues(alpha: 0.92);
    final Color controlGlassBg = glassSurface;
    final Color activePillBg = Color.alphaBlend(
      effectiveScheme.primary.withValues(alpha: isDark ? 0.28 : 0.16),
      glassSurface,
    );
    final BorderSide specularSide = BorderSide(color: border, width: 0.9);

    return ThemeData(
      brightness: brightness,
      colorScheme: effectiveScheme,
      useMaterial3: true,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      textTheme: baseTextTheme,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: effectiveScheme.onSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: activePillBg,
          foregroundColor: effectiveScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: effectiveScheme.primary.withValues(
                alpha: isDark ? 0.45 : 0.30,
              ),
              width: 0.9,
            ),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: controlGlassBg,
          foregroundColor: effectiveScheme.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: specularSide,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: controlGlassBg,
          foregroundColor: effectiveScheme.onSurface,
          side: specularSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: const CircleBorder(),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF34C759);
          }
          return isDark
              ? Colors.white.withValues(alpha: 0.18)
              : Colors.black.withValues(alpha: 0.12);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 4.0,
        activeTrackColor: effectiveScheme.primary,
        inactiveTrackColor: isDark
            ? Colors.white.withValues(alpha: 0.22)
            : Colors.black.withValues(alpha: 0.12),
        thumbColor: Colors.white,
        overlayColor: effectiveScheme.primary.withValues(alpha: 0.14),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7.0),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14.0),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: controlGlassBg,
        selectedColor: activePillBg,
        side: specularSide,
        shape: const StadiumBorder(),
        labelStyle: TextStyle(color: effectiveScheme.onSurface, fontSize: 13),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? activePillBg
                : controlGlassBg;
          }),
          side: WidgetStateProperty.all(specularSide),
          shape: WidgetStateProperty.all(const StadiumBorder()),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: glassSurface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: isDark ? 0.20 : 0.75),
            width: 0.9,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: isDark ? 0.20 : 0.75),
            width: 0.9,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(
            color: effectiveScheme.primary.withValues(alpha: isDark ? 0.70 : 0.55),
            width: 1.2,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: controlGlassBg,
        foregroundColor: effectiveScheme.primary,
        shape: CircleBorder(side: specularSide),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      cardTheme: CardThemeData(
        color: effectiveScheme.surfaceContainerLow,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: border, width: 1.0),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark
            ? effectiveScheme.surfaceContainerHigh.withValues(alpha: 0.88)
            : effectiveScheme.surfaceContainerHigh.withValues(alpha: 0.90),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: border, width: 1.0),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: effectiveScheme.surfaceContainerLow,
        modalBackgroundColor: effectiveScheme.surfaceContainerLow,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: effectiveScheme.surfaceContainerHigh.withValues(alpha: 0.92),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border, width: 0.9),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tooltipBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.10),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        textStyle: TextStyle(
          color: effectiveScheme.onSurface,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: effectiveScheme.surfaceContainerHigh.withValues(
          alpha: 0.92,
        ),
        contentTextStyle: TextStyle(color: effectiveScheme.onSurface),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border, width: 1.0),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.all(5),
        radius: const Radius.circular(999),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.dragged)) {
            return effectiveScheme.onSurface.withValues(alpha: 0.55);
          }
          return effectiveScheme.onSurface.withValues(alpha: 0.28);
        }),
      ),
      dividerTheme: DividerThemeData(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.06),
        thickness: 0.6,
      ),
      extensions: [glassExtension, FluentThemeExtension.disabled],
    );
  }

  /// Builds the Fluent Design theme for all desktop platforms (Windows, macOS, Linux)
  /// modeled after the Argus Task Manager aesthetic.
  static ThemeData buildDesktopFluentTheme({
    required Brightness brightness,
    required Color seedColor,
    String? fontFamily,
    List<String>? fontFamilyFallback,
  }) {
    final bool isDark = brightness == Brightness.dark;
    // Derive an Argus-like crisp Fluent accent from seedColor (or Fluent blue default).
    final HSLColor seedHsl = HSLColor.fromColor(seedColor);
    final Color accent = seedColor == Colors.deepPurple
        ? (isDark ? const Color(0xFF60CDFF) : const Color(0xFF0067C0))
        : seedHsl
              .withSaturation((seedHsl.saturation).clamp(0.45, 0.85))
              .withLightness(isDark ? 0.66 : 0.42)
              .toColor();

    final fluent = isDark
        ? FluentThemeExtension.dark(accent: accent)
        : FluentThemeExtension.light(accent: accent);

    final baseScheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    );

    final colorScheme = baseScheme.copyWith(
      primary: fluent.accent,
      onPrimary: isDark ? const Color(0xFF0B141A) : Colors.white,
      primaryContainer: fluent.accentSubtle,
      onPrimaryContainer: fluent.textPrimary,
      surface: fluent.micaBackground,
      onSurface: fluent.textPrimary,
      onSurfaceVariant: fluent.textSecondary,
      surfaceContainerLowest: fluent.titleBarBg,
      surfaceContainerLow: fluent.layerSurface,
      surfaceContainer: fluent.cardSurface,
      surfaceContainerHigh: fluent.elevatedSurface,
      surfaceContainerHighest: fluent.controlFill,
      outline: fluent.borderStrong,
      outlineVariant: fluent.borderSubtle,
    );

    final baseTextTheme = TextTheme(
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: fluent.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: fluent.textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: fluent.textPrimary,
      ),
      bodyLarge: TextStyle(fontSize: 13.5, color: fluent.textPrimary),
      bodyMedium: TextStyle(fontSize: 13, color: fluent.textPrimary),
      bodySmall: TextStyle(fontSize: 12, color: fluent.textSecondary),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: fluent.textPrimary,
      ),
      labelMedium: TextStyle(fontSize: 12, color: fluent.textSecondary),
    ).apply(fontFamily: fontFamily, fontFamilyFallback: fontFamilyFallback);

    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      useMaterial3: true,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      textTheme: baseTextTheme,
      scaffoldBackgroundColor: fluent.micaBackground,
      canvasColor: fluent.layerSurface,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: fluent.controlHover.withValues(alpha: 0.45),
      focusColor: fluent.accent.withValues(alpha: 0.16),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: fluent.textPrimary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: fluent.accent,
          foregroundColor: isDark ? const Color(0xFF0B141A) : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fluent.radiusMedium),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: fluent.controlFill,
          foregroundColor: fluent.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fluent.radiusMedium),
            side: BorderSide(color: fluent.borderStrong, width: 1),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: fluent.controlFill,
          foregroundColor: fluent.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          side: BorderSide(color: fluent.borderStrong, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fluent.radiusMedium),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: fluent.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fluent.radiusMedium),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fluent.radiusMedium),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? const Color(0xFF0B141A) : Colors.white;
          }
          return fluent.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return fluent.accent;
          }
          return Colors.transparent;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return fluent.accent;
          }
          return fluent.textSecondary.withValues(alpha: 0.7);
        }),
        trackOutlineWidth: WidgetStateProperty.all(1.2),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 3.5,
        activeTrackColor: fluent.accent,
        inactiveTrackColor: fluent.borderStrong,
        thumbColor: fluent.accent,
        overlayColor: fluent.accent.withValues(alpha: 0.14),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12.0),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: fluent.controlFill,
        selectedColor: fluent.accentSubtle,
        side: BorderSide(color: fluent.borderSubtle, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fluent.radiusMedium),
        ),
        labelStyle: TextStyle(color: fluent.textPrimary, fontSize: 12.5),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fluent.controlFill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fluent.radiusMedium),
          borderSide: BorderSide(color: fluent.borderStrong, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fluent.radiusMedium),
          borderSide: BorderSide(color: fluent.borderSubtle, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fluent.radiusMedium),
          borderSide: BorderSide(color: fluent.accent, width: 1.5),
        ),
      ),
      listTileTheme: ListTileThemeData(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fluent.radiusMedium),
        ),
        iconColor: fluent.textSecondary,
        textColor: fluent.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: fluent.cardSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fluent.radiusLarge),
          side: BorderSide(color: fluent.borderSubtle, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: fluent.elevatedSurface,
        elevation: 12,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fluent.radiusLarge),
          side: BorderSide(color: fluent.borderStrong, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: fluent.elevatedSurface,
        modalBackgroundColor: fluent.elevatedSurface,
        elevation: 8,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(fluent.radiusLarge),
          ),
          side: BorderSide(color: fluent.borderStrong, width: 1),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: fluent.elevatedSurface,
        elevation: 8,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fluent.radiusLarge),
          side: BorderSide(color: fluent.borderStrong, width: 1),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: fluent.elevatedSurface,
          borderRadius: BorderRadius.circular(fluent.radiusMedium),
          border: Border.all(color: fluent.borderStrong, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        textStyle: TextStyle(
          color: fluent.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: fluent.elevatedSurface,
        contentTextStyle: TextStyle(color: fluent.textPrimary),
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fluent.radiusLarge),
          side: BorderSide(color: fluent.borderStrong, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: fluent.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.all(5),
        radius: const Radius.circular(3),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return fluent.textSecondary.withValues(alpha: 0.7);
          }
          return fluent.textSecondary.withValues(alpha: 0.35);
        }),
      ),
      extensions: [LiquidGlassThemeExtension.disabled, fluent],
    );
  }

  static bool isLiquidGlass(BuildContext context) {
    return Theme.of(context).extension<LiquidGlassThemeExtension>()?.enabled ??
        false;
  }

  static LiquidGlassQuality liquidGlassQualityOf(BuildContext context) {
    final ext = Theme.of(context).extension<LiquidGlassThemeExtension>();
    if (ext == null || !ext.enabled) return LiquidGlassQuality.balanced;
    return ext.quality;
  }

  static bool isLiquidGlassLowPower(BuildContext context) {
    final ext = Theme.of(context).extension<LiquidGlassThemeExtension>();
    return (ext?.enabled ?? false) &&
        (ext?.quality == LiquidGlassQuality.lowPower ||
            (ext?.lowPower ?? false));
  }

  static bool isLiquidGlassHighQuality(BuildContext context) {
    final ext = Theme.of(context).extension<LiquidGlassThemeExtension>();
    return (ext?.enabled ?? false) && ext?.quality == LiquidGlassQuality.high;
  }

  /// Frosted neutral backing color for Liquid Glass controls and surfaces:
  /// white frost in light mode and dark charcoal frost in dark mode.
  static Color frostedGlassBase(
    BuildContext context, {
    bool highContrast = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final quality = liquidGlassQualityOf(context);
    final double alpha = switch (quality) {
      LiquidGlassQuality.lowPower =>
        highContrast ? (isDark ? 0.86 : 0.88) : (isDark ? 0.76 : 0.78),
      LiquidGlassQuality.balanced =>
        highContrast ? (isDark ? 0.84 : 0.85) : (isDark ? 0.72 : 0.74),
      LiquidGlassQuality.high =>
        highContrast ? (isDark ? 0.74 : 0.76) : (isDark ? 0.56 : 0.58),
    };
    return (isDark ? const Color(0xFF15161D) : Colors.white)
        .withValues(alpha: alpha);
  }

  /// Blends an accent color over the current tier's frosted glass backing so
  /// selected pills and primary buttons stay legible over busy content.
  static Color frostedGlassAccent(
    BuildContext context,
    Color accent, {
    double lightAlpha = 0.18,
    double darkAlpha = 0.28,
    bool highContrast = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Color.alphaBlend(
      accent.withValues(alpha: isDark ? darkAlpha : lightAlpha),
      frostedGlassBase(context, highContrast: highContrast),
    );
  }

  static LiquidGlassThemeExtension glassOf(BuildContext context) {
    return Theme.of(context).extension<LiquidGlassThemeExtension>() ??
        LiquidGlassThemeExtension.disabled;
  }
}
