import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/layouts/main_layout.dart';
import 'package:utopia_music/main.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/providers/security_provider.dart';
import 'package:utopia_music/services/desktop/desktop_lifecycle_coordinator.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/monet_color_service.dart';
import 'package:utopia_music/utils/font_utils.dart';
import 'package:utopia_music/utils/platform_utils.dart';
import 'package:utopia_music/pages/main/lock_screen.dart';

const String _tag = "APP";

class UtopiaMusicApp extends StatefulWidget {
  const UtopiaMusicApp({super.key});

  @override
  State<UtopiaMusicApp> createState() => _UtopiaMusicAppState();
}

class _UtopiaMusicAppState extends State<UtopiaMusicApp>
    with WidgetsBindingObserver {
  ColorScheme? _lightDynamic;
  ColorScheme? _darkDynamic;
  bool _isUiActive = true;

  @override
  void initState() {
    Log.v(_tag, "initState");
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshMonetSchemes();
  }

  Future<void> _refreshMonetSchemes() async {
    if (kIsWeb || !Platform.isAndroid) return;
    final schemes = await MonetColorService.loadSchemes();
    if (!mounted) return;
    if (schemes != null) {
      setState(() {
        _lightDynamic = schemes.light;
        _darkDynamic = schemes.dark;
      });
    } else if (_lightDynamic != null || _darkDynamic != null) {
      setState(() {
        _lightDynamic = null;
        _darkDynamic = null;
      });
    }
  }

  @override
  void dispose() {
    Log.v(_tag, "dispose");
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    Log.v(_tag, "didChangeAppLifecycleState");
    final securityProvider = Provider.of<SecurityProvider>(
      context,
      listen: false,
    );
    if (state == AppLifecycleState.paused) {
      securityProvider.setAppPaused();
      if (_isUiActive && mounted) {
        setState(() => _isUiActive = false);
      }
    } else if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      if (_isUiActive && mounted) {
        setState(() => _isUiActive = false);
      }
    } else if (state == AppLifecycleState.resumed) {
      securityProvider.setAppResumed();
      _refreshMonetSchemes();
      if (!_isUiActive && mounted) {
        setState(() => _isUiActive = true);
      }
    } else if (state == AppLifecycleState.inactive) {
      if (!_isUiActive && mounted) {
        setState(() => _isUiActive = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Log.v(_tag, "build");
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final securityProvider = Provider.of<SecurityProvider>(context);
    final bool useAndroidMonet =
        !kIsWeb && Platform.isAndroid && settingsProvider.isMonetColorActive;
    final bool isDesktop = PlatformUtils.isDesktop;
    if (isDesktop) {
      final platformBrightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      DesktopLifecycleCoordinator().syncThemeBrightness(
        settingsProvider.themeMode,
        platformBrightness,
      );
    }

    final ThemeData lightTheme = isDesktop
        ? AppTheme.buildDesktopFluentTheme(
            brightness: Brightness.light,
            seedColor: settingsProvider.seedColor,
            fontFamily: _getMainFontFamily(),
            fontFamilyFallback: _getMainFontFallback(),
          )
        : AppTheme.buildTheme(
            brightness: Brightness.light,
            seedColor: settingsProvider.seedColor,
            enableLiquidGlass: settingsProvider.enableLiquidGlass,
            liquidGlassQuality: settingsProvider.liquidGlassQuality,
            enableLiquidGlassLowPower:
                settingsProvider.enableLiquidGlassLowPower,
            dynamicScheme: useAndroidMonet ? _lightDynamic : null,
            fontFamily: _getMainFontFamily(),
            fontFamilyFallback: FontUtils.systemFontFamilyFallback,
          );

    final ThemeData darkTheme = isDesktop
        ? AppTheme.buildDesktopFluentTheme(
            brightness: Brightness.dark,
            seedColor: settingsProvider.seedColor,
            fontFamily: _getMainFontFamily(),
            fontFamilyFallback: _getMainFontFallback(),
          )
        : AppTheme.buildTheme(
            brightness: Brightness.dark,
            seedColor: settingsProvider.seedColor,
            enableLiquidGlass: settingsProvider.enableLiquidGlass,
            liquidGlassQuality: settingsProvider.liquidGlassQuality,
            enableLiquidGlassLowPower:
                settingsProvider.enableLiquidGlassLowPower,
            dynamicScheme: useAndroidMonet ? _darkDynamic : null,
            fontFamily: _getMainFontFamily(),
            fontFamilyFallback: FontUtils.systemFontFamilyFallback,
          );

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Utopia Music',
      locale: settingsProvider.locale,
      supportedLocales: S.delegate.supportedLocales,
      localeListResolutionCallback: (locales, supportedLocales) =>
          SettingsProvider.resolveSystemLocale(locales, supportedLocales),
      localizationsDelegates: [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: settingsProvider.themeMode,
      builder: (context, child) {
        Widget content = child ?? const SizedBox.shrink();
        if (isDesktop) {
          final scale = settingsProvider.desktopUiScale;
          final mq = MediaQuery.of(context);
          content = MediaQuery(
            data: mq.copyWith(textScaler: TextScaler.linear(scale)),
            child: content,
          );
        }
        // Work around Flutter 3.50.x Windows accessibility_bridge.cc null-deref
        // crash (0xc0000005 in ui::AXTree updates when switching tabs/lists).
        if (!kIsWeb && Platform.isWindows) {
          content = ExcludeSemantics(child: content);
        }
        return TickerMode(enabled: _isUiActive, child: content);
      },
      home: securityProvider.isLocked
          ? const LockScreen()
          : const MainLayout(),
    );
  }

  String? _getMainFontFamily() {
    Log.v(_tag, "_getMainFontFamily");
    if (!kIsWeb && (Platform.isWindows || Platform.isMacOS)) {
      return 'MiSans';
    }
    return null;
  }

  List<String>? _getMainFontFallback() {
    if (!kIsWeb && Platform.isWindows) {
      return ['Microsoft YaHei UI', ...FontUtils.systemFontFamilyFallback];
    }
    return FontUtils.systemFontFamilyFallback;
  }
}
