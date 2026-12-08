import 'package:flutter/material.dart';

/// Fluent Design System tokens modeled after the Argus Task Manager aesthetic
/// for Windows, macOS, and Linux desktop clients.
@immutable
class FluentThemeExtension extends ThemeExtension<FluentThemeExtension> {
  final bool enabled;
  final Color micaBackground;
  final Color titleBarBg;
  final Color statusBarBg;
  final Color layerSurface;
  final Color cardSurface;
  final Color cardHover;
  final Color elevatedSurface;
  final Color controlFill;
  final Color controlHover;
  final Color borderSubtle;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentSubtle;
  final double radiusSmall;
  final double radiusMedium;
  final double radiusLarge;

  const FluentThemeExtension({
    required this.enabled,
    required this.micaBackground,
    required this.titleBarBg,
    required this.statusBarBg,
    required this.layerSurface,
    required this.cardSurface,
    required this.cardHover,
    required this.elevatedSurface,
    required this.controlFill,
    required this.controlHover,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentSubtle,
    this.radiusSmall = 4.0,
    this.radiusMedium = 6.0,
    this.radiusLarge = 8.0,
  });

  static const FluentThemeExtension disabled = FluentThemeExtension(
    enabled: false,
    micaBackground: Colors.transparent,
    titleBarBg: Colors.transparent,
    statusBarBg: Colors.transparent,
    layerSurface: Colors.transparent,
    cardSurface: Colors.transparent,
    cardHover: Colors.transparent,
    elevatedSurface: Colors.transparent,
    controlFill: Colors.transparent,
    controlHover: Colors.transparent,
    borderSubtle: Colors.transparent,
    borderStrong: Colors.transparent,
    textPrimary: Colors.transparent,
    textSecondary: Colors.transparent,
    accent: Colors.transparent,
    accentSubtle: Colors.transparent,
  );

  factory FluentThemeExtension.dark({required Color accent}) {
    return FluentThemeExtension(
      enabled: true,
      micaBackground: const Color(0xFF1C1C1C),
      titleBarBg: const Color(0xFF181818),
      statusBarBg: const Color(0xFF1A1A1A),
      layerSurface: const Color(0xFF222222),
      cardSurface: const Color(0xFF282828),
      cardHover: const Color(0xFF303030),
      elevatedSurface: const Color(0xFF2D2D2D),
      controlFill: const Color(0xFF323232),
      controlHover: const Color(0xFF3D3D3D),
      borderSubtle: Colors.white.withValues(alpha: 0.07),
      borderStrong: Colors.white.withValues(alpha: 0.14),
      textPrimary: const Color(0xFFF3F3F3),
      textSecondary: const Color(0xFFA6A6A6),
      accent: accent,
      accentSubtle: accent.withValues(alpha: 0.18),
    );
  }

  factory FluentThemeExtension.light({required Color accent}) {
    return FluentThemeExtension(
      enabled: true,
      micaBackground: const Color(0xFFF3F3F3),
      titleBarBg: const Color(0xFFEAEAEA),
      statusBarBg: const Color(0xFFEEEEEE),
      layerSurface: const Color(0xFFF9F9F9),
      cardSurface: const Color(0xFFFFFFFF),
      cardHover: const Color(0xFFF5F5F5),
      elevatedSurface: const Color(0xFFFFFFFF),
      controlFill: const Color(0xFFFBFBFB),
      controlHover: const Color(0xFFEFEFEF),
      borderSubtle: Colors.black.withValues(alpha: 0.07),
      borderStrong: Colors.black.withValues(alpha: 0.13),
      textPrimary: const Color(0xFF1A1A1A),
      textSecondary: const Color(0xFF606060),
      accent: accent,
      accentSubtle: accent.withValues(alpha: 0.12),
    );
  }

  @override
  FluentThemeExtension copyWith({
    bool? enabled,
    Color? micaBackground,
    Color? titleBarBg,
    Color? statusBarBg,
    Color? layerSurface,
    Color? cardSurface,
    Color? cardHover,
    Color? elevatedSurface,
    Color? controlFill,
    Color? controlHover,
    Color? borderSubtle,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? accentSubtle,
    double? radiusSmall,
    double? radiusMedium,
    double? radiusLarge,
  }) {
    return FluentThemeExtension(
      enabled: enabled ?? this.enabled,
      micaBackground: micaBackground ?? this.micaBackground,
      titleBarBg: titleBarBg ?? this.titleBarBg,
      statusBarBg: statusBarBg ?? this.statusBarBg,
      layerSurface: layerSurface ?? this.layerSurface,
      cardSurface: cardSurface ?? this.cardSurface,
      cardHover: cardHover ?? this.cardHover,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      controlFill: controlFill ?? this.controlFill,
      controlHover: controlHover ?? this.controlHover,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      accentSubtle: accentSubtle ?? this.accentSubtle,
      radiusSmall: radiusSmall ?? this.radiusSmall,
      radiusMedium: radiusMedium ?? this.radiusMedium,
      radiusLarge: radiusLarge ?? this.radiusLarge,
    );
  }

  @override
  FluentThemeExtension lerp(
    covariant ThemeExtension<FluentThemeExtension>? other,
    double t,
  ) {
    if (other is! FluentThemeExtension) return this;
    return FluentThemeExtension(
      enabled: t < 0.5 ? enabled : other.enabled,
      micaBackground:
          Color.lerp(micaBackground, other.micaBackground, t) ?? micaBackground,
      titleBarBg: Color.lerp(titleBarBg, other.titleBarBg, t) ?? titleBarBg,
      statusBarBg: Color.lerp(statusBarBg, other.statusBarBg, t) ?? statusBarBg,
      layerSurface:
          Color.lerp(layerSurface, other.layerSurface, t) ?? layerSurface,
      cardSurface:
          Color.lerp(cardSurface, other.cardSurface, t) ?? cardSurface,
      cardHover: Color.lerp(cardHover, other.cardHover, t) ?? cardHover,
      elevatedSurface:
          Color.lerp(elevatedSurface, other.elevatedSurface, t) ??
          elevatedSurface,
      controlFill:
          Color.lerp(controlFill, other.controlFill, t) ?? controlFill,
      controlHover:
          Color.lerp(controlHover, other.controlHover, t) ?? controlHover,
      borderSubtle:
          Color.lerp(borderSubtle, other.borderSubtle, t) ?? borderSubtle,
      borderStrong:
          Color.lerp(borderStrong, other.borderStrong, t) ?? borderStrong,
      textPrimary:
          Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentSubtle:
          Color.lerp(accentSubtle, other.accentSubtle, t) ?? accentSubtle,
      radiusSmall: radiusSmall + (other.radiusSmall - radiusSmall) * t,
      radiusMedium: radiusMedium + (other.radiusMedium - radiusMedium) * t,
      radiusLarge: radiusLarge + (other.radiusLarge - radiusLarge) * t,
    );
  }
}

/// Convenience accessor for Fluent theme tokens.
class FluentTheme {
  const FluentTheme._();

  static bool isFluent(BuildContext context) {
    return Theme.of(context).extension<FluentThemeExtension>()?.enabled ??
        false;
  }

  static FluentThemeExtension of(BuildContext context) {
    final ext = Theme.of(context).extension<FluentThemeExtension>();
    if (ext != null && ext.enabled) return ext;
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark
        ? FluentThemeExtension.dark(accent: theme.colorScheme.primary)
        : FluentThemeExtension.light(accent: theme.colorScheme.primary);
  }
}
