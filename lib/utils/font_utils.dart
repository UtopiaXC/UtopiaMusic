import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FontUtils {
  static const List<String> _miSansFontFiles = [
    'MiSans-Regular.ttf',
    'MiSans-Medium.ttf',
    'MiSans-Semibold.ttf',
  ];

  /// Resolves the native bundle directory containing MiSans fonts on
  /// Windows (`<exe_dir>/data/fonts`) and macOS (`<app>/Contents/Resources/fonts`).
  /// Returns `null` on all other platforms.
  static String? resolveBundledFontDir({
    String? resolvedExecutable,
    bool? isWindowsOverride,
    bool? isMacOsOverride,
  }) {
    final isWin = isWindowsOverride ?? (!kIsWeb && Platform.isWindows);
    final isMac = isMacOsOverride ?? (!kIsWeb && Platform.isMacOS);
    if (!isWin && !isMac) return null;

    final exePath = resolvedExecutable ?? Platform.resolvedExecutable;
    final exeDir = File(exePath).parent;
    final sep = Platform.pathSeparator;
    if (isWin) {
      return '${exeDir.path}${sep}data${sep}fonts';
    }
    return '${exeDir.parent.path}${sep}Resources${sep}fonts';
  }

  /// Dynamically registers bundled `MiSans` font weights on Windows and macOS
  /// so mobile and Linux builds do not bundle or load them.
  static Future<void> loadBundledFontsIfNeeded() async {
    final fontDirPath = resolveBundledFontDir();
    if (fontDirPath == null) return;
    final dir = Directory(fontDirPath);
    if (!dir.existsSync()) return;

    final loader = FontLoader('MiSans');
    var added = false;
    final sep = Platform.pathSeparator;
    for (final fileName in _miSansFontFiles) {
      final file = File('$fontDirPath$sep$fileName');
      if (file.existsSync()) {
        loader.addFont(
          file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
        added = true;
      }
    }
    if (added) {
      await loader.load();
    }
  }

  static List<String> get systemFontFamilyFallback {
    if (kIsWeb) {
      return const [
        'PingFang SC',
        'Microsoft YaHei',
        'Noto Sans SC',
        'sans-serif',
      ];
    }

    if (Platform.isIOS || Platform.isMacOS) {
      return const [
        'PingFang SC',
        '.AppleSystemUIFont',
        'Helvetica Neue',
        'Helvetica',
      ];
    }

    if (Platform.isWindows) {
      return const [
        'Microsoft YaHei UI',
        'Microsoft YaHei',
        'Segoe UI',
        'SimHei',
      ];
    }

    if (Platform.isAndroid) {
      return const ['Source Han Sans SC', 'Noto Sans CJK SC', 'sans-serif'];
    }

    return const ['sans-serif'];
  }
}
