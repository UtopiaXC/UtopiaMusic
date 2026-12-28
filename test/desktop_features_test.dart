import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/models/danmaku.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/models/subtitle.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/services/danmaku/danmaku_service.dart';
import 'package:utopia_music/services/desktop/desktop_lyrics_service.dart';
import 'package:utopia_music/utils/font_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall methodCall) async => '.',
        );
  });

  group('DesktopLyricsMatcher', () {
    final song = Song(
      bvid: 'BV1test',
      cid: 1,
      title: 'Song Title',
      artist: 'Artist Name',
      coverUrl: '',
      lyrics: '',
      colorValue: 0,
    );

    final items = [
      SubtitleItem(from: 2.0, to: 5.0, content: 'First line'),
      SubtitleItem(from: 5.5, to: 9.0, content: 'Second line'),
    ];

    test('returns active and next subtitle lines and progress when within range', () {
      final res = DesktopLyricsMatcher.matchLines(
        items: items,
        position: const Duration(milliseconds: 3500),
        song: song,
      );
      expect(res.primary, 'First line');
      expect(res.secondary, 'Second line');
      expect(res.progress, closeTo(0.5, 0.01));
    });

    test('returns upcoming cue cleanly without music note prefix shortly before subtitle start', () {
      final res = DesktopLyricsMatcher.matchLines(
        items: items,
        position: const Duration(milliseconds: 1000),
        song: song,
      );
      expect(res.primary, 'First line');
      expect(res.primary.contains('♪'), isFalse);
      expect(res.progress, 0.0);
    });

    test('keeps displaying active/next lines across normal inter-line pauses instead of flashing title', () {
      final gappedItems = [
        SubtitleItem(from: 1.0, to: 3.0, content: 'Line one'),
        SubtitleItem(from: 7.0, to: 10.0, content: 'Line two'),
      ];
      final midGap = DesktopLyricsMatcher.matchLines(
        items: gappedItems,
        position: const Duration(milliseconds: 4000),
        song: song,
      );
      expect(midGap.primary, 'Line one');
      expect(midGap.secondary, 'Line two');
      expect(midGap.progress, 1.0);

      final nearNext = DesktopLyricsMatcher.matchLines(
        items: gappedItems,
        position: const Duration(milliseconds: 5200),
        song: song,
      );
      expect(nearNext.primary, 'Line two');
      expect(nearNext.progress, 0.0);
    });

    test('SubtitleItem.cleanLyricText strips Bilibili music note symbols and empty lines', () {
      expect(SubtitleItem.cleanLyricText('♪ 你好世界 ♪'), '你好世界');
      expect(SubtitleItem.cleanLyricText('♫♫  Chorus line  ♬'), 'Chorus line');
      expect(SubtitleItem.cleanLyricText('🎵 歌を歌おう 🎶'), '歌を歌おう');
      expect(SubtitleItem.cleanLyricText('♪ ♪'), '');
      expect(
        SubtitleItem.cleanLyricText('♪ Line A ♪\n♫\n  ♬ Line B ♩  '),
        'Line A\nLine B',
      );
    });

    test('falls back to song metadata when no subtitles exist or in live mode', () {
      final emptyRes = DesktopLyricsMatcher.matchLines(
        items: const [],
        position: const Duration(seconds: 4),
        song: song,
      );
      expect(emptyRes.primary, 'Song Title');
      expect(emptyRes.secondary, 'Artist Name');

      final liveRes = DesktopLyricsMatcher.matchLines(
        items: items,
        position: const Duration(seconds: 4),
        song: song,
        isLiveMode: true,
      );
      expect(liveRes.primary, 'Song Title');
      expect(liveRes.secondary, 'Artist Name');
    });
  });

  group('SettingsProvider desktop persistence', () {
    test('persists and clamps desktop settings across reloads', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = SettingsProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(provider.desktopNavPosition, DesktopNavPosition.top);
      expect(provider.desktopCloseAction, DesktopCloseAction.ask);
      expect(provider.desktopMinimizeToTray, isFalse);
      expect(provider.enableMusicPlayerMode, isTrue);
      expect(provider.desktopAlwaysOnTop, isFalse);
      expect(provider.desktopUiScale, 1.0);
      expect(provider.desktopLyricsEnabled, isFalse);

      await provider.setDesktopNavPosition(DesktopNavPosition.side);
      await provider.setDesktopMinimizeToTray(true);
      await provider.setEnableMusicPlayerMode(false);
      await provider.setDesktopAlwaysOnTop(true);
      await provider.setDesktopUiScale(2.0); // should clamp to 1.5
      await provider.setDesktopLyricsEnabled(true);
      await provider.setDesktopLyricsLocked(true);
      await provider.setDesktopLyricsFontSize(60.0); // should clamp to 48.0
      await provider.setDesktopLyricsOpacity(0.1); // should clamp to 0.3

      expect(provider.desktopUiScale, 1.5);
      expect(provider.desktopLyricsFontSize, 48.0);
      expect(provider.desktopLyricsOpacity, 0.3);

      final reloaded = SettingsProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(reloaded.desktopNavPosition, DesktopNavPosition.side);
      expect(reloaded.desktopCloseAction, DesktopCloseAction.minimizeToTray);
      expect(reloaded.desktopMinimizeToTray, isTrue);
      expect(reloaded.enableMusicPlayerMode, isFalse);
      expect(reloaded.desktopAlwaysOnTop, isTrue);
      expect(reloaded.desktopUiScale, 1.5);
      expect(reloaded.desktopLyricsEnabled, isTrue);
      expect(reloaded.desktopLyricsLocked, isTrue);
      expect(reloaded.desktopLyricsFontSize, 48.0);
      expect(reloaded.desktopLyricsOpacity, 0.3);
    });
  });

  group('DanmakuService filtering', () {
    test('filters danmaku by type, color, keyword, and user hash', () async {
      SharedPreferences.setMockInitialValues({});
      final dmService = DanmakuService();
      await dmService.ensureInitialized();
      await dmService.setTypeFilter(
        scroll: false,
        top: true,
        bottom: true,
        color: true,
      );
      await dmService.addBlockedKeyword('spam');
      await dmService.addBlockedUser('badUser');

      final items = [
        DanmakuItem(time: 1.0, content: 'hello world', color: 0xFFFFFF, mode: 1),
        DanmakuItem(time: 2.0, content: 'top dm', color: 0xFFFFFF, mode: 5),
        DanmakuItem(time: 3.0, content: 'bottom dm', color: 0xFFFFFF, mode: 4),
        DanmakuItem(time: 4.0, content: 'colored dm', color: 0xFF0000, mode: 1),
        DanmakuItem(time: 5.0, content: 'contains SPAM word', color: 0xFFFFFF, mode: 1),
        DanmakuItem(
          time: 6.0,
          content: 'from blocked user',
          color: 0xFFFFFF,
          mode: 1,
          userHash: 'badUser',
        ),
      ];

      final filtered = dmService.applyFilters(items);
      expect(filtered.length, 1);
      expect(filtered.first.content, 'hello world');
    });

    test('mergeSameOnScreen defaults to true and mergeBatch combines duplicates', () async {
      SharedPreferences.setMockInitialValues({});
      final dmService = DanmakuService();
      await dmService.ensureInitialized();
      expect(dmService.mergeSameOnScreen, isTrue);

      final items = [
        DanmakuItem(time: 1.0, content: '恭迎天后', color: 0xFFFFFF, mode: 1),
        DanmakuItem(time: 1.2, content: '好听', color: 0xFFFFFF, mode: 1),
        DanmakuItem(time: 1.5, content: ' 恭迎天后 ', color: 0xFF0000, mode: 1),
        DanmakuItem(time: 2.0, content: '恭迎天后', color: 0xFFFFFF, mode: 1),
      ];

      final merged = DanmakuService.mergeBatch(items, mergeSame: true);
      expect(merged.length, 2);
      expect(merged[0].item.content, '恭迎天后');
      expect(merged[0].count, 3);
      expect(merged[1].item.content, '好听');
      expect(merged[1].count, 1);

      final unmerged = DanmakuService.mergeBatch(items, mergeSame: false);
      expect(unmerged.length, 4);

      await dmService.setMergeSameOnScreen(false);
      expect(dmService.mergeSameOnScreen, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('dm_merge_same_on_screen'), isFalse);
      await dmService.setMergeSameOnScreen(true);
    });
  });

  group('FontUtils platform bundling', () {
    test('resolves bundled font dir only for Windows and macOS', () {
      expect(
        FontUtils.resolveBundledFontDir(
          resolvedExecutable: r'C:\App\utopia_music.exe',
          isWindowsOverride: true,
          isMacOsOverride: false,
        ),
        endsWith('data${Platform.pathSeparator}fonts'),
      );
      expect(
        FontUtils.resolveBundledFontDir(
          resolvedExecutable: '/Applications/UtopiaMusic.app/Contents/MacOS/UtopiaMusic',
          isWindowsOverride: false,
          isMacOsOverride: true,
        ),
        endsWith('Resources${Platform.pathSeparator}fonts'),
      );
      expect(
        FontUtils.resolveBundledFontDir(
          resolvedExecutable: '/usr/bin/utopia_music',
          isWindowsOverride: false,
          isMacOsOverride: false,
        ),
        isNull,
      );
    });
  });

  group('SubtitleResult login state', () {
    test('defaults requiresLogin to false and exposes true when gated', () {
      final normal = SubtitleResult(tracks: []);
      expect(normal.requiresLogin, isFalse);
      expect(normal.hasSubtitles, isFalse);

      final gated = SubtitleResult(tracks: [], requiresLogin: true);
      expect(gated.requiresLogin, isTrue);
      expect(gated.hasSubtitles, isFalse);
    });
  });
}
