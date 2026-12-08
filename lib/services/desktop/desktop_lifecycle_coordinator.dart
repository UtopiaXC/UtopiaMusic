import 'package:flutter/material.dart';
import 'package:utopia_music/main.dart' show navigatorKey;
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/services/desktop/desktop_lyrics_service.dart';
import 'package:utopia_music/services/desktop/desktop_media_controls_service.dart';
import 'package:utopia_music/services/desktop/desktop_tray_service.dart';
import 'package:utopia_music/services/desktop/desktop_window_service.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/platform_utils.dart';

/// Coordinates window close/minimize-to-tray behavior, tray state syncing,
/// native media controls, and desktop lyrics overlay lifecycle.
class DesktopLifecycleCoordinator {
  static final DesktopLifecycleCoordinator _instance =
      DesktopLifecycleCoordinator._internal();
  factory DesktopLifecycleCoordinator() => _instance;
  DesktopLifecycleCoordinator._internal();

  bool _attached = false;
  bool _isWindowHidden = false;
  bool _isCloseDialogOpen = false;
  PlayerProvider? _playerProvider;
  SettingsProvider? _settingsProvider;

  void attach({
    required PlayerProvider playerProvider,
    required SettingsProvider settingsProvider,
  }) {
    if (!PlatformUtils.isDesktop) return;

    if (!identical(_playerProvider, playerProvider)) {
      _playerProvider?.removeListener(_syncTrayAndLyrics);
      _playerProvider = playerProvider;
      _playerProvider!.addListener(_syncTrayAndLyrics);
    }

    if (!identical(_settingsProvider, settingsProvider)) {
      _settingsProvider?.removeListener(_syncSettings);
      _settingsProvider = settingsProvider;
      _settingsProvider!.addListener(_syncSettings);
    }

    DesktopLyricsService().attach(
      playerProvider: playerProvider,
      settingsProvider: settingsProvider,
    );

    if (!_attached) {
      _attached = true;
      DesktopMediaControlsService().init();
      DesktopWindowService().init(
        onCloseRequested: _handleWindowCloseRequested,
      );
      DesktopTrayService().init(
        onShowHide: _toggleWindowVisibility,
        onPlayPause: () => _playerProvider?.togglePlayPause(),
        onNext: () => _playerProvider?.playNext(),
        onPrevious: () => _playerProvider?.playPrevious(),
        onToggleLyrics: () {
          final s = _settingsProvider;
          if (s != null) {
            s.setDesktopLyricsEnabled(!s.desktopLyricsEnabled);
          }
        },
        onToggleLyricsLock: () {
          final s = _settingsProvider;
          if (s != null) {
            s.setDesktopLyricsLocked(!s.desktopLyricsLocked);
          }
        },
        onQuit: _quitApp,
      );
      _syncSettings();
      _syncTrayAndLyrics();
    }
  }

  Future<void> _handleWindowCloseRequested() async {
    final action =
        _settingsProvider?.desktopCloseAction ?? DesktopCloseAction.ask;
    if (action == DesktopCloseAction.minimizeToTray) {
      _isWindowHidden = true;
      await DesktopWindowService().hideToTray();
      return;
    }
    if (action == DesktopCloseAction.exit) {
      await _quitApp();
      return;
    }

    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      await _quitApp();
      return;
    }
    if (_isCloseDialogOpen) return;
    _isCloseDialogOpen = true;
    try {
      final chosen = await showDialog<DesktopCloseAction>(
        context: ctx,
        barrierDismissible: true,
        builder: (_) => const _CloseConfirmDialog(),
      );
      if (chosen == null) return;
      if (_lastRememberChoice) {
        await _settingsProvider?.setDesktopCloseAction(chosen);
      }
      if (chosen == DesktopCloseAction.minimizeToTray) {
        _isWindowHidden = true;
        await DesktopWindowService().hideToTray();
      } else if (chosen == DesktopCloseAction.exit) {
        await _quitApp();
      }
    } finally {
      _isCloseDialogOpen = false;
    }
  }

  static bool _lastRememberChoice = false;

  Future<void> _toggleWindowVisibility() async {
    if (_isWindowHidden) {
      _isWindowHidden = false;
      await DesktopWindowService().showFromTray();
    } else {
      _isWindowHidden = true;
      await DesktopWindowService().hideToTray();
    }
  }

  Future<void> _quitApp() async {
    await DesktopTrayService().dispose();
    await DesktopWindowService().forceQuit();
  }

  void _syncSettings() {
    final s = _settingsProvider;
    if (s == null) return;
    DesktopWindowService().setAlwaysOnTop(s.desktopAlwaysOnTop);
    _syncTrayAndLyrics();
  }

  void _syncTrayAndLyrics() {
    final p = _playerProvider;
    final s = _settingsProvider;
    if (p == null || s == null) return;
    final bool isZh = s.locale?.languageCode != 'en';
    DesktopTrayService().updateState(
      songTitle: p.currentSong?.title,
      artist: p.currentSong?.artist,
      isPlaying: p.isPlaying,
      lyricsVisible: s.desktopLyricsEnabled,
      lyricsLocked: s.desktopLyricsLocked,
      isZh: isZh,
    );
  }

  void syncThemeBrightness(ThemeMode mode, Brightness platformBrightness) {
    if (!PlatformUtils.isDesktop) return;
    final bool isDark = switch (mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformBrightness == Brightness.dark,
    };
    DesktopWindowService().setDarkMode(isDark);
  }
}

class _CloseConfirmDialog extends StatefulWidget {
  const _CloseConfirmDialog();

  @override
  State<_CloseConfirmDialog> createState() => _CloseConfirmDialogState();
}

class _CloseConfirmDialogState extends State<_CloseConfirmDialog> {
  bool _remember = false;

  @override
  void initState() {
    super.initState();
    DesktopLifecycleCoordinator._lastRememberChoice = false;
  }

  void _submit(DesktopCloseAction action) {
    DesktopLifecycleCoordinator._lastRememberChoice = _remember;
    Navigator.of(context).pop(action);
  }

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return Dialog(
      backgroundColor: fluent.elevatedSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(fluent.radiusLarge),
        side: BorderSide(color: fluent.borderStrong, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isZh ? '关闭主窗口' : 'Close Window',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: fluent.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    onPressed: () => Navigator.of(context).pop(null),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                isZh
                    ? '希望将 Utopia Music 最小化到系统托盘继续后台播放，还是直接退出程序？'
                    : 'Minimize Utopia Music to the system tray and keep playing, or exit the application?',
                style: TextStyle(fontSize: 13, color: fluent.textSecondary),
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(fluent.radiusSmall),
                onTap: () => setState(() => _remember = !_remember),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: _remember,
                          onChanged: (v) =>
                              setState(() => _remember = v ?? false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isZh ? '记住我的选择（可在通用设置中更改）' : 'Remember my choice',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: fluent.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => _submit(DesktopCloseAction.exit),
                    child: Text(isZh ? '退出程序' : 'Exit'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () => _submit(DesktopCloseAction.minimizeToTray),
                    child: Text(isZh ? '最小化到托盘' : 'Minimize to Tray'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
