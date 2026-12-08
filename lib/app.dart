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
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/monet_color_service.dart';
import 'package:utopia_music/utils/font_utils.dart';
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
    } else if (state == AppLifecycleState.resumed) {
      securityProvider.setAppResumed();
      _refreshMonetSchemes();
    } else if (state == AppLifecycleState.detached) {}
  }

  @override
  Widget build(BuildContext context) {
    Log.v(_tag, "build");
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final securityProvider = Provider.of<SecurityProvider>(context);
    final bool useAndroidMonet =
        !kIsWeb && Platform.isAndroid && settingsProvider.isMonetColorActive;

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Utopia Music',
      locale: settingsProvider.locale,
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.buildTheme(
        brightness: Brightness.light,
        seedColor: settingsProvider.seedColor,
        enableLiquidGlass: settingsProvider.enableLiquidGlass,
        dynamicScheme: useAndroidMonet ? _lightDynamic : null,
        fontFamily: _getMainFontFamily(),
        fontFamilyFallback: FontUtils.systemFontFamilyFallback,
      ),
      darkTheme: AppTheme.buildTheme(
        brightness: Brightness.dark,
        seedColor: settingsProvider.seedColor,
        enableLiquidGlass: settingsProvider.enableLiquidGlass,
        dynamicScheme: useAndroidMonet ? _darkDynamic : null,
        fontFamily: _getMainFontFamily(),
        fontFamilyFallback: FontUtils.systemFontFamilyFallback,
      ),
      themeMode: settingsProvider.themeMode,
      home: securityProvider.isLocked
          ? const LockScreen()
          : const MainLayout(),
    );
  }

  String? _getMainFontFamily() {
    Log.v(_tag, "_getMainFontFamily");
    if (!kIsWeb && Platform.isWindows) {
      Log.v(_tag, "_getMainFontFamily, running in Windows");
      return 'Microsoft YaHei UI';
    }
    return null;
  }
}
