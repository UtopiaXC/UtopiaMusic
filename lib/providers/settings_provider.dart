import 'dart:io';

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:utopia_music/services/audio/audio_player_service.dart';
import 'package:utopia_music/services/database_service.dart';
import 'package:utopia_music/services/download_manager.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/utils/platform_utils.dart';

const String _tag = "SETTINGS_PROVIDER";

enum SongListStyle { cardGrid, cardList, seamlessList }

enum DesktopNavPosition { top, side }

enum DesktopCloseAction { ask, minimizeToTray, exit }

class SettingsProvider extends ChangeNotifier {
  static const String _themeModeKey = 'theme_mode';
  static const String _seedColorKey = 'seed_color';
  static const String _startPageKey = 'start_page';
  static const String _saveSearchHistoryKey = 'save_search_history';
  static const String _searchHistoryLimitKey = 'search_history_limit';

  //TODO: NEEDS TO REFACTOR FOR RETRY AND DELAY
  static const String _maxRetriesKey = 'max_retries';
  static const String maxRetriesKey = _maxRetriesKey;
  static const String _requestDelayKey = 'request_delay';

  // static const String requestDelayKey = _requestDelayKey;

  static const String _localeKey = 'locale';
  static const String _cacheLimitKey = 'cache_limit';
  static const String _autoCheckUpdateKey = 'auto_check_update';
  static const String _checkPreReleaseKey = 'check_pre_release';
  static const String _ignoredVersionKey = 'ignored_version';
  static const String _enableCommentsKey = 'enable_comments';
  static const String _defaultAudioQualityKey = 'default_audio_quality';
  static const String _defaultDownloadQualityKey = 'default_download_quality';
  static const String _showSearchSuggestKey = 'show_search_suggest';
  static const String _enableHistoryReportKey = 'enable_history_report';
  static const String _historyReportDelayKey = 'history_report_delay';
  static const String _enableHistoryLocationKey = 'enable_history_location';
  static const String _playerBackgroundModeKey = 'player_background_mode_v2';
  static const String _debugModeKey = 'debug_mode';
  static const String _logLevelKey = 'log_level';
  static const String _lyricsAlwaysOnKey = 'lyrics_always_on';
  static const String _quickPlayKey = 'quick_play';
  static const String _quickPlaylistReplaceKey = 'quick_playlist_replace';
  static const String _enableLiquidGlassKey = 'enable_liquid_glass';
  static const String _enableLiquidGlassLowPowerKey =
      'enable_liquid_glass_low_power';
  static const String _liquidGlassQualityKey = 'liquid_glass_quality';
  static const String _enableMonetColorKey = 'enable_monet_color';
  static const String _enableMusicPlayerModeKey = 'enable_music_player_mode';
  static const String _songListStyleKey = 'song_list_style';
  static const String _desktopNavPositionKey = 'desktop_nav_position';
  static const String _desktopCloseActionKey = 'desktop_close_action';
  static const String _desktopMinimizeToTrayKey = 'desktop_minimize_to_tray';
  static const String _desktopAlwaysOnTopKey = 'desktop_always_on_top';
  static const String _desktopUiScaleKey = 'desktop_ui_scale';
  static const String _desktopLyricsEnabledKey = 'desktop_lyrics_enabled';
  static const String _desktopLyricsLockedKey = 'desktop_lyrics_locked';
  static const String _desktopLyricsFontSizeKey = 'desktop_lyrics_font_size';
  static const String _desktopLyricsColorValueKey =
      'desktop_lyrics_color_value';
  static const String _desktopLyricsOpacityKey = 'desktop_lyrics_opacity';

  ThemeMode _themeMode = ThemeMode.system;
  Color _seedColor = Colors.deepPurple;
  int _startPageIndex = 0;
  bool _saveSearchHistory = true;
  int _searchHistoryLimit = 10;
  int _maxRetries = 2;
  int _requestDelay = 10;
  Locale? _locale;
  int _cacheLimit = 200;
  bool _autoCheckUpdate = true;
  bool _checkPreRelease = false;
  String? _ignoredVersion;
  bool _isSettingsLoaded = false;
  bool _autoSkipInvalid = true;
  bool _enableComments = true;
  int _defaultAudioQuality = 30280;
  int _defaultDownloadQuality = 30280;
  bool _showSearchSuggest = true;
  bool _enableHistoryReport = false;
  int _historyReportDelay = 3;
  bool _enableHistoryLocation = true;
  String _playerBackgroundMode = 'gradient';
  bool _debugMode = false;
  LogLevel _logLevel = LogLevel.warning;
  bool _lyricsAlwaysOn = true;
  bool _quickPlay = true;
  @visibleForTesting
  static bool? debugIsIosOverride;

  static bool get _defaultLiquidGlass =>
      debugIsIosOverride ?? PlatformUtils.isIOS;

  int _quickPlaylistReplace = 0;
  bool _enableLiquidGlass = _defaultLiquidGlass;
  LiquidGlassQuality _liquidGlassQuality = LiquidGlassQuality.balanced;
  bool _enableMonetColor = false;
  bool _enableMusicPlayerMode = true;
  SongListStyle _songListStyle = SongListStyle.cardGrid;
  DesktopNavPosition _desktopNavPosition = DesktopNavPosition.top;
  DesktopCloseAction _desktopCloseAction = DesktopCloseAction.ask;
  bool _desktopAlwaysOnTop = false;
  double _desktopUiScale = 1.0;
  bool _desktopLyricsEnabled = false;
  bool _desktopLyricsLocked = false;
  double _desktopLyricsFontSize = 26.0;
  int _desktopLyricsColorValue = 0xFFFFFFFF;
  double _desktopLyricsOpacity = 0.95;

  ThemeMode get themeMode => _themeMode;

  Color get seedColor => _seedColor;

  int get startPageIndex => _startPageIndex;

  bool get saveSearchHistory => _saveSearchHistory;

  int get searchHistoryLimit => _searchHistoryLimit;

  int get maxRetries => _maxRetries;

  int get requestDelay => _requestDelay;

  Locale? get locale => _locale;

  int get cacheLimit => _cacheLimit;

  bool get autoCheckUpdate => _autoCheckUpdate;

  bool get checkPreRelease => _checkPreRelease;

  String? get ignoredVersion => _ignoredVersion;

  bool get isSettingsLoaded => _isSettingsLoaded;

  bool get autoSkipInvalid => _autoSkipInvalid;

  bool get enableComments => _enableComments;

  int get defaultAudioQuality => _defaultAudioQuality;

  int get defaultDownloadQuality => _defaultDownloadQuality;

  bool get showSearchSuggest => _showSearchSuggest;

  bool get enableHistoryReport => _enableHistoryReport;

  int get historyReportDelay => _historyReportDelay;

  bool get enableHistoryLocation => _enableHistoryLocation;

  String get playerBackgroundMode => _playerBackgroundMode;

  bool get debugMode => _debugMode;

  LogLevel get logLevel => _logLevel;

  bool get lyricsAlwaysOn => _lyricsAlwaysOn;

  bool get quickPlay => _quickPlay;

  int get quickPlaylistReplace => _quickPlaylistReplace;

  bool get enableLiquidGlass =>
      (!PlatformUtils.isDesktop || debugIsIosOverride == true) &&
      _enableLiquidGlass;

  LiquidGlassQuality get liquidGlassQuality => _liquidGlassQuality;

  bool get enableLiquidGlassLowPower =>
      enableLiquidGlass && _liquidGlassQuality == LiquidGlassQuality.lowPower;

  bool get enableMonetColor => _enableMonetColor;

  bool get enableMusicPlayerMode => _enableMusicPlayerMode;

  bool get isMonetColorActive => _enableMonetColor;

  SongListStyle get songListStyle => _songListStyle;

  DesktopNavPosition get desktopNavPosition => _desktopNavPosition;

  DesktopCloseAction get desktopCloseAction => _desktopCloseAction;

  bool get desktopMinimizeToTray =>
      _desktopCloseAction == DesktopCloseAction.minimizeToTray;

  bool get desktopAlwaysOnTop => _desktopAlwaysOnTop;

  double get desktopUiScale => _desktopUiScale;

  bool get desktopLyricsEnabled => _desktopLyricsEnabled;

  bool get desktopLyricsLocked => _desktopLyricsLocked;

  double get desktopLyricsFontSize => _desktopLyricsFontSize;

  int get desktopLyricsColorValue => _desktopLyricsColorValue;

  double get desktopLyricsOpacity => _desktopLyricsOpacity;

  SettingsProvider() {
    _syncLiquidGlassConfiguration();
    _loadSettings();
  }

  void _syncLiquidGlassConfiguration() {
    final LiquidGlassQuality quality = _liquidGlassQuality;
    final bool isHigh = quality == LiquidGlassQuality.high;
    final bool isLowPower = quality == LiquidGlassQuality.lowPower;
    lge.LiquidGlassConfiguration.blurMethod = isHigh
        ? lge.LiquidGlassBlurMethod.engine
        : lge.LiquidGlassBlurMethod.shader;
    lge.LiquidGlassConfiguration.batchBlurMethod = isHigh
        ? lge.LiquidGlassBlurMethod.engine
        : lge.LiquidGlassBlurMethod.shader;
    lge.LiquidGlassConfiguration.batchMode = isHigh
        ? lge.LiquidGlassBatchMode.separatePass
        : lge.LiquidGlassBatchMode.singlePass;
    lge.LiquidGlassConfiguration.dispersionOverride = isHigh ? null : 0.0;
    lge.LiquidGlassConfiguration.shaderBlurDispersion = isHigh;
    lge.LiquidGlassConfiguration.batchShaderBlurDispersion = isHigh;
    lge.LiquidGlassConfiguration.rimLiftOnDark = !isLowPower;
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeIndex =
        prefs.getInt(_themeModeKey) ?? ThemeMode.system.index;
    _themeMode = ThemeMode.values[themeModeIndex];

    final colorValue = prefs.getInt(_seedColorKey);
    if (colorValue != null) {
      _seedColor = Color(colorValue);
    }
    _startPageIndex = prefs.getInt(_startPageKey) ?? 0;
    _saveSearchHistory = prefs.getBool(_saveSearchHistoryKey) ?? true;
    _searchHistoryLimit = prefs.getInt(_searchHistoryLimitKey) ?? 10;
    _maxRetries = prefs.getInt(_maxRetriesKey) ?? 2;
    _requestDelay = prefs.getInt(_requestDelayKey) ?? 10;

    final localeCode = prefs.getString(_localeKey);
    _locale = parseLocale(localeCode);
    _cacheLimit = prefs.getInt(_cacheLimitKey) ?? 200;
    _autoCheckUpdate = prefs.getBool(_autoCheckUpdateKey) ?? true;
    _checkPreRelease = prefs.getBool(_checkPreReleaseKey) ?? false;
    _ignoredVersion = prefs.getString(_ignoredVersionKey);
    _enableComments = prefs.getBool(_enableCommentsKey) ?? true;
    _defaultAudioQuality = prefs.getInt(_defaultAudioQualityKey) ?? 30280;
    AudioPlayerService().setPreferredQuality(_defaultAudioQuality);
    _isSettingsLoaded = true;
    _defaultDownloadQuality = prefs.getInt(_defaultDownloadQualityKey) ?? 30280;
    _showSearchSuggest = prefs.getBool(_showSearchSuggestKey) ?? true;
    _enableHistoryReport = prefs.getBool(_enableHistoryReportKey) ?? false;
    _historyReportDelay = prefs.getInt(_historyReportDelayKey) ?? 3;
    _enableHistoryLocation = prefs.getBool(_enableHistoryLocationKey) ?? true;
    String? mode = prefs.getString(_playerBackgroundModeKey);
    if (mode == null) {
      _playerBackgroundMode = 'gradient';
    } else {
      _playerBackgroundMode = mode;
    }

    _debugMode = prefs.getBool(_debugModeKey) ?? false;
    final logLevelIndex = prefs.getInt(_logLevelKey) ?? LogLevel.warning.index;
    if (logLevelIndex >= 0 && logLevelIndex < LogLevel.values.length) {
      _logLevel = LogLevel.values[logLevelIndex];
    } else {
      _logLevel = LogLevel.warning;
    }
    _lyricsAlwaysOn = prefs.getBool(_lyricsAlwaysOnKey) ?? true;
    _quickPlay = prefs.getBool(_quickPlayKey) ?? true;
    _quickPlaylistReplace = prefs.getInt(_quickPlaylistReplaceKey) ?? 0;
    _enableLiquidGlass =
        prefs.getBool(_enableLiquidGlassKey) ?? _defaultLiquidGlass;
    final savedQualityIdx = prefs.getInt(_liquidGlassQualityKey);
    if (savedQualityIdx != null &&
        savedQualityIdx >= 0 &&
        savedQualityIdx < LiquidGlassQuality.values.length) {
      _liquidGlassQuality = LiquidGlassQuality.values[savedQualityIdx];
    } else {
      final legacyLowPower =
          prefs.getBool(_enableLiquidGlassLowPowerKey) ?? false;
      _liquidGlassQuality = legacyLowPower
          ? LiquidGlassQuality.lowPower
          : LiquidGlassQuality.balanced;
    }
    _enableMonetColor = prefs.getBool(_enableMonetColorKey) ?? false;
    _syncLiquidGlassConfiguration();
    _enableMusicPlayerMode = prefs.getBool(_enableMusicPlayerModeKey) ?? true;
    final listStyleIndex =
        prefs.getInt(_songListStyleKey) ?? SongListStyle.cardGrid.index;
    _songListStyle =
        (listStyleIndex >= 0 && listStyleIndex < SongListStyle.values.length)
        ? SongListStyle.values[listStyleIndex]
        : SongListStyle.cardGrid;
    final desktopNavIdx =
        prefs.getInt(_desktopNavPositionKey) ?? DesktopNavPosition.top.index;
    _desktopNavPosition =
        (desktopNavIdx >= 0 &&
            desktopNavIdx < DesktopNavPosition.values.length)
        ? DesktopNavPosition.values[desktopNavIdx]
        : DesktopNavPosition.top;
    final savedCloseAction = prefs.getInt(_desktopCloseActionKey);
    if (savedCloseAction != null &&
        savedCloseAction >= 0 &&
        savedCloseAction < DesktopCloseAction.values.length) {
      _desktopCloseAction = DesktopCloseAction.values[savedCloseAction];
    } else if (prefs.containsKey(_desktopMinimizeToTrayKey)) {
      final legacyMinimize =
          prefs.getBool(_desktopMinimizeToTrayKey) ?? true;
      _desktopCloseAction = legacyMinimize
          ? DesktopCloseAction.minimizeToTray
          : DesktopCloseAction.exit;
    } else {
      _desktopCloseAction = DesktopCloseAction.ask;
    }
    _desktopAlwaysOnTop = prefs.getBool(_desktopAlwaysOnTopKey) ?? false;
    _desktopUiScale = (prefs.getDouble(_desktopUiScaleKey) ?? 1.0).clamp(
      0.8,
      1.5,
    );
    _desktopLyricsEnabled = prefs.getBool(_desktopLyricsEnabledKey) ?? false;
    _desktopLyricsLocked = prefs.getBool(_desktopLyricsLockedKey) ?? false;
    _desktopLyricsFontSize =
        (prefs.getDouble(_desktopLyricsFontSizeKey) ?? 26.0).clamp(16.0, 48.0);
    _desktopLyricsColorValue =
        prefs.getInt(_desktopLyricsColorValueKey) ?? 0xFFFFFFFF;
    _desktopLyricsOpacity = (prefs.getDouble(_desktopLyricsOpacityKey) ?? 0.95)
        .clamp(0.3, 1.0);
    Log.setLevel(_logLevel);

    notifyListeners();
  }

  Future<void> setSongListStyle(SongListStyle style) async {
    _songListStyle = style;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_songListStyleKey, style.index);
  }

  Future<void> setEnableLiquidGlass(bool value) async {
    _enableLiquidGlass = value;
    _syncLiquidGlassConfiguration();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enableLiquidGlassKey, value);
  }

  Future<void> setLiquidGlassQuality(LiquidGlassQuality quality) async {
    _liquidGlassQuality = quality;
    _syncLiquidGlassConfiguration();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_liquidGlassQualityKey, quality.index);
    await prefs.setBool(
      _enableLiquidGlassLowPowerKey,
      quality == LiquidGlassQuality.lowPower,
    );
  }

  Future<void> setEnableLiquidGlassLowPower(bool value) async {
    await setLiquidGlassQuality(
      value ? LiquidGlassQuality.lowPower : LiquidGlassQuality.balanced,
    );
  }

  Future<void> setEnableMonetColor(bool value) async {
    _enableMonetColor = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enableMonetColorKey, value);
  }

  Future<void> setEnableMusicPlayerMode(bool value) async {
    _enableMusicPlayerMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enableMusicPlayerModeKey, value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode.index);
  }

  Future<void> setSeedColor(Color color) async {
    _seedColor = color;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_seedColorKey, color.value);
  }

  Future<void> setStartPageIndex(int index) async {
    _startPageIndex = index;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_startPageKey, index);
  }

  Future<void> setSaveSearchHistory(bool value) async {
    _saveSearchHistory = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_saveSearchHistoryKey, value);
  }

  Future<void> setSearchHistoryLimit(int limit) async {
    _searchHistoryLimit = limit;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_searchHistoryLimitKey, limit);
  }

  Future<void> setMaxRetries(int retries) async {
    _maxRetries = retries;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_maxRetriesKey, retries);
  }

  Future<void> setRequestDelay(int delay) async {
    _requestDelay = delay;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_requestDelayKey, delay);
  }

  /// Serializes a [Locale] (preserving script and country subtags) for persistence.
  static String serializeLocale(Locale locale) {
    final parts = <String>[locale.languageCode];
    if (locale.scriptCode != null && locale.scriptCode!.isNotEmpty) {
      parts.add(locale.scriptCode!);
    }
    if (locale.countryCode != null && locale.countryCode!.isNotEmpty) {
      parts.add(locale.countryCode!);
    }
    return parts.join('_');
  }

  /// Parses a persisted locale string (e.g. `zh_Hant`, `pt_BR`, `en`) into a [Locale].
  static Locale? parseLocale(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split(RegExp(r'[-_]')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return null;

    final languageCode = parts[0].toLowerCase();
    String? scriptCode;
    String? countryCode;

    if (parts.length == 2) {
      if (parts[1].length == 4) {
        scriptCode =
            parts[1][0].toUpperCase() + parts[1].substring(1).toLowerCase();
      } else {
        countryCode = parts[1].toUpperCase();
      }
    } else if (parts.length >= 3) {
      if (parts[1].length == 4) {
        scriptCode =
            parts[1][0].toUpperCase() + parts[1].substring(1).toLowerCase();
        countryCode = parts[2].toUpperCase();
      } else {
        countryCode = parts[1].toUpperCase();
      }
    }

    return Locale.fromSubtags(
      languageCode: languageCode,
      scriptCode: scriptCode,
      countryCode: countryCode,
    );
  }

  /// Resolves device locale list to one of [supportedLocales], handling
  /// Traditional Chinese region tags (`TW`, `HK`, `MO`) and `pt` defaults.
  static Locale resolveSystemLocale(
    List<Locale>? deviceLocales,
    Iterable<Locale> supportedLocales,
  ) {
    final supported = supportedLocales.toList();
    if (deviceLocales != null) {
      for (final device in deviceLocales) {
        final lang = device.languageCode.toLowerCase();
        final script = device.scriptCode ?? '';
        final country = (device.countryCode ?? '').toUpperCase();

        if (lang == 'zh') {
          final isHant =
              script.toLowerCase() == 'hant' ||
              const {'TW', 'HK', 'MO'}.contains(country);
          if (isHant) {
            final hant = matchSupportedLocale(
              const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
              supported,
            );
            if (hant != null) return hant;
          }
          final hans = matchSupportedLocale(const Locale('zh'), supported);
          if (hans != null) return hans;
        }

        if (lang == 'pt') {
          final target = country == 'BR'
              ? const Locale('pt', 'BR')
              : const Locale('pt', 'PT');
          final matchedPt = matchSupportedLocale(target, supported);
          if (matchedPt != null) return matchedPt;
        }

        final direct = matchSupportedLocale(device, supported);
        if (direct != null) return direct;
      }
    }
    return matchSupportedLocale(const Locale('en'), supported) ??
        supported.first;
  }

  /// Finds the matching supported [Locale] instance, or null if unsupported.
  static Locale? matchSupportedLocale(
    Locale? locale,
    Iterable<Locale> supportedLocales,
  ) {
    if (locale == null) return null;
    for (final candidate in supportedLocales) {
      if (candidate.languageCode == locale.languageCode &&
          (candidate.scriptCode ?? '') == (locale.scriptCode ?? '') &&
          (candidate.countryCode ?? '') == (locale.countryCode ?? '')) {
        return candidate;
      }
    }
    for (final candidate in supportedLocales) {
      if (candidate.languageCode == locale.languageCode &&
          candidate.scriptCode == null &&
          candidate.countryCode == null) {
        return candidate;
      }
    }
    return null;
  }

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (locale != null) {
      await prefs.setString(_localeKey, serializeLocale(locale));
    } else {
      await prefs.remove(_localeKey);
    }
  }

  Future<void> setCacheLimit(int limit) async {
    _cacheLimit = limit;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cacheLimitKey, limit);
  }

  Future<void> setAutoCheckUpdate(bool value) async {
    _autoCheckUpdate = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoCheckUpdateKey, value);
  }

  Future<void> setCheckPreRelease(bool value) async {
    _checkPreRelease = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_checkPreReleaseKey, value);
  }

  Future<void> setIgnoredVersion(String? version) async {
    _ignoredVersion = version;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (version != null) {
      await prefs.setString(_ignoredVersionKey, version);
    } else {
      await prefs.remove(_ignoredVersionKey);
    }
  }

  Future<void> setEnableComments(bool value) async {
    _enableComments = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enableCommentsKey, value);
  }

  Future<void> setDefaultAudioQuality(int quality) async {
    _defaultAudioQuality = quality;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_defaultAudioQualityKey, quality);
    await AudioPlayerService().switchQuality(quality);
    notifyListeners();
  }

  Future<void> setDefaultDownloadQuality(int quality) async {
    _defaultDownloadQuality = quality;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_defaultDownloadQualityKey, quality);
    notifyListeners();
  }

  Future<void> setShowSearchSuggest(bool value) async {
    _showSearchSuggest = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showSearchSuggestKey, value);
  }

  Future<void> setEnableHistoryReport(bool value) async {
    _enableHistoryReport = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enableHistoryReportKey, value);
  }

  Future<void> setHistoryReportDelay(int value) async {
    _historyReportDelay = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_historyReportDelayKey, value);
  }

  Future<void> setEnableHistoryLocation(bool value) async {
    _enableHistoryLocation = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enableHistoryLocationKey, value);
  }

  Future<void> setPlayerBackgroundMode(String value) async {
    _playerBackgroundMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_playerBackgroundModeKey, value);
  }

  Future<void> setDebugMode(bool value) async {
    _debugMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_debugModeKey, value);
  }

  Future<void> setLogLevel(LogLevel level) async {
    _logLevel = level;
    Log.setLevel(level);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_logLevelKey, level.index);
  }

  Future<void> setLyricsAlwaysOn(bool value) async {
    _lyricsAlwaysOn = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lyricsAlwaysOnKey, value);
  }

  Future<void> resetToDefaults() async {
    _themeMode = ThemeMode.system;
    _seedColor = Colors.deepPurple;
    _startPageIndex = 0;
    _saveSearchHistory = true;
    _searchHistoryLimit = 10;
    _maxRetries = 2;
    _requestDelay = 10;
    _locale = null;
    _cacheLimit = 200;
    _autoCheckUpdate = true;
    _checkPreRelease = false;
    _ignoredVersion = null;
    _autoSkipInvalid = true;
    _enableComments = true;
    _defaultAudioQuality = 30280;
    _defaultDownloadQuality = 30280;
    _showSearchSuggest = true;
    _enableHistoryReport = false;
    _historyReportDelay = 3;
    _enableHistoryLocation = true;
    _playerBackgroundMode = 'gradient';
    _debugMode = false;
    _logLevel = LogLevel.warning;
    _lyricsAlwaysOn = true;
    _quickPlay = true;
    _quickPlaylistReplace = 0;
    _enableLiquidGlass = _defaultLiquidGlass;
    _liquidGlassQuality = LiquidGlassQuality.balanced;
    _enableMonetColor = false;
    _syncLiquidGlassConfiguration();
    _enableMusicPlayerMode = true;
    _songListStyle = SongListStyle.cardGrid;
    _desktopNavPosition = DesktopNavPosition.top;
    _desktopCloseAction = DesktopCloseAction.ask;
    _desktopAlwaysOnTop = false;
    _desktopUiScale = 1.0;
    _desktopLyricsEnabled = false;
    _desktopLyricsLocked = false;
    _desktopLyricsFontSize = 26.0;
    _desktopLyricsColorValue = 0xFFFFFFFF;
    _desktopLyricsOpacity = 0.95;
    Log.setLevel(_logLevel);
    AudioPlayerService().setPreferredQuality(_defaultAudioQuality);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_themeModeKey);
    await prefs.remove(_seedColorKey);
    await prefs.remove(_startPageKey);
    await prefs.remove(_saveSearchHistoryKey);
    await prefs.remove(_searchHistoryLimitKey);
    await prefs.remove(_maxRetriesKey);
    await prefs.remove(_requestDelayKey);
    await prefs.remove(_localeKey);
    await prefs.remove(_cacheLimitKey);
    await prefs.remove(_autoCheckUpdateKey);
    await prefs.remove(_checkPreReleaseKey);
    await prefs.remove(_ignoredVersionKey);
    await prefs.remove(_enableCommentsKey);
    await prefs.remove(_defaultAudioQualityKey);
    await prefs.remove(_defaultDownloadQualityKey);
    await prefs.remove(_showSearchSuggestKey);
    await prefs.remove(_enableHistoryReportKey);
    await prefs.remove(_historyReportDelayKey);
    await prefs.remove(_enableHistoryLocationKey);
    await prefs.remove(_playerBackgroundModeKey);
    await prefs.remove(_debugModeKey);
    await prefs.remove(_logLevelKey);
    await prefs.remove(_lyricsAlwaysOnKey);
    await prefs.remove(_quickPlayKey);
    await prefs.remove(_quickPlaylistReplaceKey);
    await prefs.remove(_enableLiquidGlassKey);
    await prefs.remove(_enableLiquidGlassLowPowerKey);
    await prefs.remove(_liquidGlassQualityKey);
    await prefs.remove(_enableMonetColorKey);
    await prefs.remove(_enableMusicPlayerModeKey);
    await prefs.remove(_songListStyleKey);
    await prefs.remove(_desktopNavPositionKey);
    await prefs.remove(_desktopCloseActionKey);
    await prefs.remove(_desktopMinimizeToTrayKey);
    await prefs.remove(_desktopAlwaysOnTopKey);
    await prefs.remove(_desktopUiScaleKey);
    await prefs.remove(_desktopLyricsEnabledKey);
    await prefs.remove(_desktopLyricsLockedKey);
    await prefs.remove(_desktopLyricsFontSizeKey);
    await prefs.remove(_desktopLyricsColorValueKey);
    await prefs.remove(_desktopLyricsOpacityKey);
  }

  Future<void> resetApp() async {
    _themeMode = ThemeMode.system;
    _seedColor = Colors.deepPurple;
    _startPageIndex = 0;
    _saveSearchHistory = true;
    _searchHistoryLimit = 10;
    _maxRetries = 2;
    _requestDelay = 10;
    _locale = null;
    _cacheLimit = 200;
    _autoCheckUpdate = true;
    _checkPreRelease = false;
    _ignoredVersion = null;
    _autoSkipInvalid = true;
    _enableComments = true;
    _defaultAudioQuality = 30280;
    _defaultDownloadQuality = 30280;
    _showSearchSuggest = true;
    _enableHistoryReport = false;
    _historyReportDelay = 3;
    _enableHistoryLocation = true;
    _playerBackgroundMode = 'gradient';
    _debugMode = false;
    _logLevel = LogLevel.warning;
    _lyricsAlwaysOn = true;
    _quickPlay = true;
    _quickPlaylistReplace = 0;
    _enableLiquidGlass = _defaultLiquidGlass;
    _liquidGlassQuality = LiquidGlassQuality.balanced;
    _enableMonetColor = false;
    _syncLiquidGlassConfiguration();
    _enableMusicPlayerMode = true;
    _songListStyle = SongListStyle.cardGrid;
    _desktopNavPosition = DesktopNavPosition.top;
    _desktopCloseAction = DesktopCloseAction.ask;
    _desktopAlwaysOnTop = false;
    _desktopUiScale = 1.0;
    _desktopLyricsEnabled = false;
    _desktopLyricsLocked = false;
    _desktopLyricsFontSize = 26.0;
    _desktopLyricsColorValue = 0xFFFFFFFF;
    _desktopLyricsOpacity = 0.95;
    notifyListeners();
    try {
      final audioService = AudioPlayerService();
      await audioService.resetState();
    } catch (e) {
      Log.e(_tag, 'Error stopping player: $e');
    }
    try {
      final downloadManager = DownloadManager();
      await downloadManager.setMaxConcurrentDownloads(0);
      await Future.delayed(const Duration(milliseconds: 200));
      await downloadManager.clearAllCache();
      await downloadManager.deleteAllDownloads();
    } catch (e) {
      Log.e(_tag, 'Error clearing download manager: $e');
    }
    try {
      await DatabaseService().deleteDatabaseFile();
    } catch (e) {
      Log.e(_tag, 'Error deleting DB: $e');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _nukeFileSystem();
  }

  Future<void> _nukeFileSystem() async {
    try {
      final tempDir = await getTemporaryDirectory();
      if (await tempDir.exists()) {
        await _deleteDirectoryContents(tempDir);
      }
      final appDocDir = await getApplicationDocumentsDirectory();
      if (await appDocDir.exists()) {
        final musicDlDir = Directory('${appDocDir.path}/MusicDownload');
        if (await musicDlDir.exists()) {
          await musicDlDir.delete(recursive: true);
        }
      }
      final supportDir = await getApplicationSupportDirectory();
      if (await supportDir.exists()) {
        await _deleteDirectoryContents(supportDir);
      }
    } catch (e) {
      Log.w(_tag, 'Error nuking file system: $e');
    }
  }

  Future<void> _deleteDirectoryContents(Directory dir) async {
    try {
      final List<FileSystemEntity> entities = await dir.list().toList();
      for (final entity in entities) {
        try {
          if (entity is File) {
            await entity.delete();
          } else if (entity is Directory) {
            await entity.delete(recursive: true);
          }
        } catch (e) {
          Log.w(_tag, 'Skipping file ${entity.path}: $e');
        }
      }
    } catch (e) {
      Log.w(_tag, 'Error listing directory ${dir.path}: $e');
    }
  }

  Future<void> resetDebugMode() async {
    _debugMode = false;
    _logLevel = LogLevel.warning;
    Log.setLevel(_logLevel);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_logLevelKey, _logLevel.index);
    await prefs.setBool(_debugModeKey, false);
  }

  Future<void> setQuickPlay(bool value) async {
    _quickPlay = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_quickPlayKey, value);
  }

  Future<void> setQuickPlaylistReplace(int value) async {
    _quickPlaylistReplace = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_quickPlaylistReplaceKey, value);
  }

  Future<void> setDesktopNavPosition(DesktopNavPosition value) async {
    _desktopNavPosition = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_desktopNavPositionKey, value.index);
  }

  Future<void> setDesktopCloseAction(DesktopCloseAction action) async {
    _desktopCloseAction = action;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_desktopCloseActionKey, action.index);
  }

  Future<void> setDesktopMinimizeToTray(bool value) async {
    await setDesktopCloseAction(
      value ? DesktopCloseAction.minimizeToTray : DesktopCloseAction.exit,
    );
  }

  Future<void> setDesktopAlwaysOnTop(bool value) async {
    _desktopAlwaysOnTop = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_desktopAlwaysOnTopKey, value);
  }

  Future<void> setDesktopUiScale(double value) async {
    final clamped = value.clamp(0.8, 1.5);
    _desktopUiScale = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_desktopUiScaleKey, clamped);
  }

  Future<void> setDesktopLyricsEnabled(bool value) async {
    _desktopLyricsEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_desktopLyricsEnabledKey, value);
  }

  Future<void> setDesktopLyricsLocked(bool value) async {
    _desktopLyricsLocked = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_desktopLyricsLockedKey, value);
  }

  Future<void> setDesktopLyricsFontSize(double value) async {
    final clamped = value.clamp(16.0, 48.0);
    _desktopLyricsFontSize = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_desktopLyricsFontSizeKey, clamped);
  }

  Future<void> setDesktopLyricsColorValue(int value) async {
    _desktopLyricsColorValue = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_desktopLyricsColorValueKey, value);
  }

  Future<void> setDesktopLyricsOpacity(double value) async {
    final clamped = value.clamp(0.3, 1.0);
    _desktopLyricsOpacity = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_desktopLyricsOpacityKey, clamped);
  }
}
