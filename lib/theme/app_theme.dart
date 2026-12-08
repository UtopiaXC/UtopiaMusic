import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:utopia_music/theme/fluent_theme.dart';

/// Theme extension providing optical styling tokens for Liquid Glass surfaces.
@immutable
class LiquidGlassThemeExtension
    extends ThemeExtension<LiquidGlassThemeExtension> {
  final bool enabled;
  final Color glassTint;
  final Color glassSecondaryTint;
  final Color borderColor;
  final Color highlightColor;
  final double blurSigma;

  const LiquidGlassThemeExtension({
    required this.enabled,
    required this.glassTint,
    required this.glassSecondaryTint,
    required this.borderColor,
    required this.highlightColor,
    this.blurSigma = 24.0,
  });

  static const LiquidGlassThemeExtension disabled = LiquidGlassThemeExtension(
    enabled: false,
    glassTint: Colors.transparent,
    glassSecondaryTint: Colors.transparent,
    borderColor: Colors.transparent,
    highlightColor: Colors.transparent,
    blurSigma: 0.0,
  );

  @override
  LiquidGlassThemeExtension copyWith({
    bool? enabled,
    Color? glassTint,
    Color? glassSecondaryTint,
    Color? borderColor,
    Color? highlightColor,
    double? blurSigma,
  }) {
    return LiquidGlassThemeExtension(
      enabled: enabled ?? this.enabled,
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
    ColorScheme? dynamicScheme,
    String? fontFamily,
    List<String>? fontFamilyFallback,
  }) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme effectiveScheme =
        (!enableLiquidGlass && dynamicScheme != null)
        ? dynamicScheme
        : ColorScheme.fromSeed(
            seedColor: enableLiquidGlass
                ? (isDark ? const Color(0xFF5AC8FA) : const Color(0xFF007AFF))
                : seedColor,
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

    final Color scaffoldBg = isDark
        ? const Color(0xFF090B10)
        : const Color(0xFFEFF3F9);
    // Optical glass surface balances refraction visibility with text legibility.
    final Color glassSurface = isDark
        ? const Color(0xFF181E2B).withValues(alpha: 0.70)
        : const Color(0xFFF7FAFF).withValues(alpha: 0.68);
    final Color glassSecondary = isDark
        ? const Color(0xFF202738).withValues(alpha: 0.78)
        : const Color(0xFFF2F6FD).withValues(alpha: 0.76);
    final Color border = isDark
        ? Colors.white.withValues(alpha: 0.24)
        : Colors.white.withValues(alpha: 0.88);
    final Color highlight = isDark
        ? Colors.white.withValues(alpha: 0.34)
        : Colors.white.withValues(alpha: 0.96);

    final ColorScheme glassScheme = effectiveScheme.copyWith(
      surface: isDark ? const Color(0xFF121620) : const Color(0xFFF6F9FE),
      surfaceContainerLow: isDark
          ? const Color(0xFF161C28).withValues(alpha: 0.72)
          : const Color(0xFFF8FAFF).withValues(alpha: 0.70),
      surfaceContainer: isDark
          ? const Color(0xFF1C2332).withValues(alpha: 0.78)
          : const Color(0xFFF4F8FE).withValues(alpha: 0.76),
      surfaceContainerHigh: isDark
          ? const Color(0xFF232B3D).withValues(alpha: 0.84)
          : const Color(0xFFEEF4FC).withValues(alpha: 0.84),
      surfaceContainerHighest: isDark
          ? const Color(0xFF2B3448).withValues(alpha: 0.88)
          : const Color(0xFFE8EEF7).withValues(alpha: 0.88),
      outlineVariant: border,
    );

    final glassExtension = LiquidGlassThemeExtension(
      enabled: true,
      glassTint: glassSurface,
      glassSecondaryTint: glassSecondary,
      borderColor: border,
      highlightColor: highlight,
      blurSigma: 12.0,
    );

    final Color tooltipBg = isDark
        ? const Color(0xFF1D2434).withValues(alpha: 0.88)
        : const Color(0xFFF8FAFF).withValues(alpha: 0.90);
    final Color controlGlassBg = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.62);
    final Color activePillBg = isDark
        ? glassScheme.primary.withValues(alpha: 0.28)
        : glassScheme.primary.withValues(alpha: 0.16);
    final BorderSide specularSide = BorderSide(color: border, width: 0.9);

    return ThemeData(
      brightness: brightness,
      colorScheme: glassScheme,
      useMaterial3: true,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      textTheme: baseTextTheme,
      scaffoldBackgroundColor: scaffoldBg,
      canvasColor: scaffoldBg,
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
        foregroundColor: glassScheme.onSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: activePillBg,
          foregroundColor: glassScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: glassScheme.primary.withValues(alpha: isDark ? 0.45 : 0.30),
              width: 0.9,
            ),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: controlGlassBg,
          foregroundColor: glassScheme.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: specularSide,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: controlGlassBg.withValues(alpha: 0.35),
          foregroundColor: glassScheme.onSurface,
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
        activeTrackColor: isDark ? Colors.white : glassScheme.primary,
        inactiveTrackColor: isDark
            ? Colors.white.withValues(alpha: 0.22)
            : Colors.black.withValues(alpha: 0.12),
        thumbColor: Colors.white,
        overlayColor: (isDark ? Colors.white : glassScheme.primary).withValues(
          alpha: 0.14,
        ),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7.0),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14.0),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: controlGlassBg,
        selectedColor: activePillBg,
        side: specularSide,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        labelStyle: TextStyle(color: glassScheme.onSurface, fontSize: 13),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? activePillBg
                : controlGlassBg;
          }),
          side: WidgetStateProperty.all(specularSide),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.42),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: isDark ? 0.20 : 0.72),
            width: 0.9,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: isDark ? 0.20 : 0.72),
            width: 0.9,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.48)
                : glassScheme.primary.withValues(alpha: 0.45),
            width: 1.1,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: controlGlassBg,
        foregroundColor: glassScheme.primary,
        shape: CircleBorder(side: specularSide),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      cardTheme: CardThemeData(
        color: glassSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: border, width: 1.0),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark
            ? const Color(0xFF171D2A).withValues(alpha: 0.86)
            : const Color(0xFFF8FAFF).withValues(alpha: 0.88),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: border, width: 1.0),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark
            ? const Color(0xFF171D2A).withValues(alpha: 0.86)
            : const Color(0xFFF8FAFF).withValues(alpha: 0.88),
        modalBackgroundColor: isDark
            ? const Color(0xFF171D2A).withValues(alpha: 0.86)
            : const Color(0xFFF8FAFF).withValues(alpha: 0.88),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: isDark
            ? const Color(0xFF1D2332).withValues(alpha: 0.90)
            : const Color(0xFFF8FAFF).withValues(alpha: 0.90),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border, width: 0.9),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tooltipBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.10),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        textStyle: TextStyle(
          color: glassScheme.onSurface,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xFF1B2130).withValues(alpha: 0.88)
            : const Color(0xFFF8FAFF).withValues(alpha: 0.90),
        contentTextStyle: TextStyle(color: glassScheme.onSurface),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border, width: 1.0),
        ),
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

  static LiquidGlassThemeExtension glassOf(BuildContext context) {
    return Theme.of(context).extension<LiquidGlassThemeExtension>() ??
        LiquidGlassThemeExtension.disabled;
  }
}
