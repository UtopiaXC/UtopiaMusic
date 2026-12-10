import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/app.dart';
import 'package:utopia_music/installer/windows_setup_app.dart';
import 'package:utopia_music/services/audio/audio_playback_optimizer.dart';
import 'package:utopia_music/utils/app_data_paths.dart';
import 'package:utopia_music/utils/font_utils.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/providers/security_provider.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/providers/sponsor_block_provider.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:utopia_music/connection/utils/request.dart';
import 'package:utopia_music/connection/utils/wbi.dart';
import 'package:utopia_music/services/download_manager.dart';
import 'package:utopia_music/services/audio/background_playback_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Timer? _wbiRefreshTimer;

/// Resolves the canonical `Mpv.framework` binary path on macOS so `media_kit`
/// reuses the image already loaded by dyld instead of opening a duplicate copy.
String? _resolveMacOsLibMpvPath() {
  if (kIsWeb || !Platform.isMacOS) return null;
  final candidates = <String>[
    '@rpath/Mpv.framework/Versions/A/Mpv',
    '${File(Platform.resolvedExecutable).parent.parent.path}/Frameworks/Mpv.framework/Versions/A/Mpv',
  ];
  for (final candidate in candidates) {
    try {
      DynamicLibrary.open(candidate);
      return candidate;
    } catch (_) {}
  }
  return null;
}

String? _parseArgValue(List<String> args, String prefix) {
  for (final arg in args) {
    if (arg.startsWith(prefix)) {
      return arg.substring(prefix.length);
    }
  }
  return null;
}

void main(List<String> args) async {
  Log.i("Starting UtopiaMusic APP");
  WidgetsFlutterBinding.ensureInitialized();
  await FontUtils.loadBundledFontsIfNeeded();

  if (!kIsWeb && Platform.isWindows) {
    if (args.contains('--setup')) {
      final payloadDir =
          _parseArgValue(args, '--payload=') ??
          File(Platform.resolvedExecutable).parent.path;
      await runWindowsSetupWizard(payloadDir: payloadDir);
      return;
    }
    if (args.contains('--uninstall')) {
      await AppDataPaths.init();
      final installDir =
          _parseArgValue(args, '--install-dir=') ??
          File(Platform.resolvedExecutable).parent.path;
      await runWindowsUninstaller(installDir: installDir);
      return;
    }
  }

  await AppDataPaths.init();
  await AppDataPaths.applyPendingBootstrapPrefs();
  await LogService.instance.init();
  Request();
  WbiUtil.preRefresh();
  _wbiRefreshTimer = Timer.periodic(const Duration(minutes: 25), (_) {
    WbiUtil.periodicRefresh();
  });

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.utopiaxc.utopia.music',
    androidNotificationChannelName: 'Audio playback',
    androidNotificationOngoing: false,
    androidShowNotificationBadge: true,
    androidStopForegroundOnPause: true,
    androidNotificationIcon: "drawable/ic_launcher",
  );

  JustAudioMediaKit.ensureInitialized(
    windows: true,
    linux: true,
    android: false,
    iOS: true,
    macOS: true,
    libmpv: _resolveMacOsLibMpvPath(),
  );

  await BackgroundPlaybackService().init();
  await AudioPlaybackOptimizer().init();
  await DownloadManager().init();

  if (kIsWeb || (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS)) {
    unawaited(lge.LiquidGlassShaders.ensureLoaded().catchError((_) {}));
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => SecurityProvider()),
        ChangeNotifierProvider(create: (_) => LibraryProvider()),
        ChangeNotifierProvider(create: (_) => DiscoverProvider()),
        ChangeNotifierProvider(create: (_) => SponsorBlockProvider()),
      ],
      child: const UtopiaMusicApp(),
    ),
  );
}
