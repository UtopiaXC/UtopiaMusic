import 'dart:io';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:utopia_music/utils/log.dart';

const String _tag = 'MONET_COLOR';

/// Extracts Android 12+ Material You (Monet) dynamic color schemes.
///
/// Uses a direct `android.R.color.system_*` lookup via MethodChannel so devices
/// excluded from Material Components' manufacturer allowlist still receive
/// authentic wallpaper colors, and fills all Material 3 surface container roles.
class MonetColorService {
  MonetColorService._();

  static const MethodChannel _channel = MethodChannel(
    'com.utopiaxc.utopia_music/dynamic_color',
  );

  static bool _isAvailable = false;
  static bool get isAvailable => _isAvailable;

  static Future<({ColorScheme light, ColorScheme dark})?> loadSchemes() async {
    if (kIsWeb || !Platform.isAndroid) {
      _isAvailable = false;
      return null;
    }

    // 1. Try direct Android S+ system resource extraction first (works on all OEMs).
    try {
      final raw = await _channel.invokeMapMethod<String, int>(
        'getSystemDynamicColors',
      );
      if (raw != null && raw.containsKey('accent1_500')) {
        final schemes = _buildSchemesFromSystemMap(raw);
        _isAvailable = true;
        Log.i(_tag, 'Loaded Android system Monet palette directly');
        return schemes;
      }
    } catch (e) {
      Log.w(_tag, 'Direct system dynamic color lookup failed: $e');
    }

    // 2. Fallback to dynamic_color plugin CorePalette.
    try {
      final corePalette = await DynamicColorPlugin.getCorePalette();
      if (corePalette != null) {
        final light = _completeScheme(
          corePalette.toColorScheme(brightness: Brightness.light),
          Brightness.light,
        );
        final dark = _completeScheme(
          corePalette.toColorScheme(brightness: Brightness.dark),
          Brightness.dark,
        );
        _isAvailable = true;
        Log.i(_tag, 'Loaded Android Monet palette via CorePalette fallback');
        return (light: light, dark: dark);
      }
    } catch (e) {
      Log.w(_tag, 'CorePalette fallback failed: $e');
    }

    _isAvailable = false;
    return null;
  }

  /// Ensures all Material 3 `surfaceContainer*` roles are populated.
  static ColorScheme _completeScheme(ColorScheme base, Brightness brightness) {
    final seeded = ColorScheme.fromSeed(
      seedColor: base.primary,
      brightness: brightness,
    );
    return seeded.copyWith(
      primary: base.primary,
      onPrimary: base.onPrimary,
      primaryContainer: base.primaryContainer,
      onPrimaryContainer: base.onPrimaryContainer,
      secondary: base.secondary,
      onSecondary: base.onSecondary,
      secondaryContainer: base.secondaryContainer,
      onSecondaryContainer: base.onSecondaryContainer,
      tertiary: base.tertiary,
      onTertiary: base.onTertiary,
      tertiaryContainer: base.tertiaryContainer,
      onTertiaryContainer: base.onTertiaryContainer,
      outline: base.outline,
      outlineVariant: base.outlineVariant,
      inversePrimary: base.inversePrimary,
      surfaceTint: base.primary,
    );
  }

  static ({ColorScheme light, ColorScheme dark}) _buildSchemesFromSystemMap(
    Map<String, int> m,
  ) {
    Color c(String key, [Color fallback = Colors.deepPurple]) =>
        m[key] != null ? Color(m[key]!) : fallback;

    final seed = c('accent1_500');
    final lightBase = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );
    final darkBase = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );

    final n1_0 = c('neutral1_0', Colors.white);
    final n1_10 = c('neutral1_10', const Color(0xFFFDFBFF));
    final n1_50 = c('neutral1_50', const Color(0xFFF1F0F4));
    final n1_100 = c('neutral1_100', const Color(0xFFE3E2E6));
    final n1_200 = c('neutral1_200', const Color(0xFFC7C6CA));
    final n1_800 = c('neutral1_800', const Color(0xFF303033));
    final n1_900 = c('neutral1_900', const Color(0xFF1B1B1E));
    final n1_1000 = c('neutral1_1000', Colors.black);

    // Derive Material 3 tonal surface steps from neutral1 (tones 98/96/94/92/87 for light,
    // tones 6/10/12/17/22/24 for dark) so surfaces match the wallpaper's neutral tint.
    final lightSurface = Color.lerp(n1_10, n1_50, 0.25) ?? n1_10; // ~tone 98
    final lightContainerLow = Color.lerp(n1_10, n1_50, 0.75) ?? n1_50; // ~tone 96
    final lightContainer = Color.lerp(n1_50, n1_100, 0.2) ?? n1_50; // ~tone 94
    final lightContainerHigh = Color.lerp(n1_50, n1_100, 0.6) ?? n1_100; // ~tone 92
    final lightContainerHighest = n1_100; // tone 90
    final lightSurfaceDim = Color.lerp(n1_100, n1_200, 0.3) ?? n1_100; // ~tone 87

    final darkSurface = Color.lerp(n1_1000, n1_900, 0.6) ?? n1_900; // ~tone 6
    final darkContainerLowest = Color.lerp(n1_1000, n1_900, 0.4) ?? n1_1000; // ~tone 4
    final darkContainerLow = n1_900; // tone 10
    final darkContainer = Color.lerp(n1_900, n1_800, 0.2) ?? n1_900; // ~tone 12
    final darkContainerHigh = Color.lerp(n1_900, n1_800, 0.7) ?? n1_800; // ~tone 17
    final darkContainerHighest = Color.lerp(n1_800, c('neutral1_700', n1_800), 0.2) ?? n1_800; // ~tone 22

    final light = lightBase.copyWith(
      primary: c('accent1_600', lightBase.primary),
      onPrimary: c('accent1_0', Colors.white),
      primaryContainer: c('accent1_100', lightBase.primaryContainer),
      onPrimaryContainer: c('accent1_900', lightBase.onPrimaryContainer),
      secondary: c('accent2_600', lightBase.secondary),
      onSecondary: c('accent2_0', Colors.white),
      secondaryContainer: c('accent2_100', lightBase.secondaryContainer),
      onSecondaryContainer: c('accent2_900', lightBase.onSecondaryContainer),
      tertiary: c('accent3_600', lightBase.tertiary),
      onTertiary: c('accent3_0', Colors.white),
      tertiaryContainer: c('accent3_100', lightBase.tertiaryContainer),
      onTertiaryContainer: c('accent3_900', lightBase.onTertiaryContainer),
      surface: lightSurface,
      onSurface: n1_900,
      surfaceBright: lightSurface,
      surfaceDim: lightSurfaceDim,
      surfaceContainerLowest: n1_0,
      surfaceContainerLow: lightContainerLow,
      surfaceContainer: lightContainer,
      surfaceContainerHigh: lightContainerHigh,
      surfaceContainerHighest: lightContainerHighest,
      onSurfaceVariant: c('neutral2_700', lightBase.onSurfaceVariant),
      outline: c('neutral2_500', lightBase.outline),
      outlineVariant: c('neutral2_200', lightBase.outlineVariant),
      inverseSurface: n1_800,
      onInverseSurface: n1_50,
      inversePrimary: c('accent1_200', lightBase.inversePrimary),
      surfaceTint: c('accent1_600', lightBase.primary),
    );

    final dark = darkBase.copyWith(
      primary: c('accent1_200', darkBase.primary),
      onPrimary: c('accent1_800', darkBase.onPrimary),
      primaryContainer: c('accent1_700', darkBase.primaryContainer),
      onPrimaryContainer: c('accent1_100', darkBase.onPrimaryContainer),
      secondary: c('accent2_200', darkBase.secondary),
      onSecondary: c('accent2_800', darkBase.onSecondary),
      secondaryContainer: c('accent2_700', darkBase.secondaryContainer),
      onSecondaryContainer: c('accent2_100', darkBase.onSecondaryContainer),
      tertiary: c('accent3_200', darkBase.tertiary),
      onTertiary: c('accent3_800', darkBase.onTertiary),
      tertiaryContainer: c('accent3_700', darkBase.tertiaryContainer),
      onTertiaryContainer: c('accent3_100', darkBase.onTertiaryContainer),
      surface: darkSurface,
      onSurface: n1_100,
      surfaceDim: darkSurface,
      surfaceBright: darkContainerHighest,
      surfaceContainerLowest: darkContainerLowest,
      surfaceContainerLow: darkContainerLow,
      surfaceContainer: darkContainer,
      surfaceContainerHigh: darkContainerHigh,
      surfaceContainerHighest: darkContainerHighest,
      onSurfaceVariant: c('neutral2_200', darkBase.onSurfaceVariant),
      outline: c('neutral2_400', darkBase.outline),
      outlineVariant: c('neutral2_700', darkBase.outlineVariant),
      inverseSurface: n1_100,
      onInverseSurface: n1_800,
      inversePrimary: c('accent1_600', darkBase.inversePrimary),
      surfaceTint: c('accent1_200', darkBase.primary),
    );

    return (light: light, dark: dark);
  }
}
