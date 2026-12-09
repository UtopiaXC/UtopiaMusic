import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted installer preferences read at startup so Windows setup choices
/// (custom data folder, locale, legacy UI mode) take effect on first launch.
class BootstrapConfig {
  final String? dataDir;
  final String? locale;
  final bool? useLegacyUi;
  final bool applied;

  const BootstrapConfig({
    this.dataDir,
    this.locale,
    this.useLegacyUi,
    this.applied = false,
  });

  factory BootstrapConfig.fromJson(Map<String, dynamic> json) {
    return BootstrapConfig(
      dataDir: json['dataDir'] as String?,
      locale: json['locale'] as String?,
      useLegacyUi: json['useLegacyUi'] as bool?,
      applied: json['applied'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        if (dataDir != null && dataDir!.isNotEmpty) 'dataDir': dataDir,
        if (locale != null) 'locale': locale,
        if (useLegacyUi != null) 'useLegacyUi': useLegacyUi,
        'applied': applied,
      };

  BootstrapConfig copyWith({
    String? dataDir,
    String? locale,
    bool? useLegacyUi,
    bool? applied,
  }) {
    return BootstrapConfig(
      dataDir: dataDir ?? this.dataDir,
      locale: locale ?? this.locale,
      useLegacyUi: useLegacyUi ?? this.useLegacyUi,
      applied: applied ?? this.applied,
    );
  }
}

/// Centralizes data directory resolution on Windows when the user picks a custom
/// data storage location during installation, while preserving default
/// `path_provider` locations elsewhere.
class AppDataPaths {
  static BootstrapConfig? _config;
  static File? _configFile;

  static String? get customDataDir {
    final dir = _config?.dataDir?.trim();
    if (dir == null || dir.isEmpty) return null;
    return dir;
  }

  /// Temporarily overrides [customDataDir] in memory (used during `--setup`
  /// so cookies obtained during QR login are stored in a staging folder).
  static void setOverrideDataDir(String dirPath) {
    _config = BootstrapConfig(dataDir: dirPath, applied: true);
    _configFile = null;
  }

  /// Resolves candidate bootstrap config files on Windows:
  /// 1. `<exe_dir>/utopia_bootstrap.json`
  /// 2. `%LOCALAPPDATA%/UtopiaMusic/bootstrap_config.json`
  static List<File> candidateConfigFiles() {
    if (kIsWeb || !Platform.isWindows) return const [];
    final files = <File>[];
    try {
      final exeDir = File(Platform.resolvedExecutable).parent.path;
      files.add(File(p.join(exeDir, 'utopia_bootstrap.json')));
    } catch (_) {}
    final localAppData = Platform.environment['LOCALAPPDATA'];
    if (localAppData != null && localAppData.isNotEmpty) {
      files.add(
        File(p.join(localAppData, 'UtopiaMusic', 'bootstrap_config.json')),
      );
    }
    return files;
  }

  /// Loads `utopia_bootstrap.json` / `bootstrap_config.json` if present.
  static Future<void> init({File? overrideFile}) async {
    _config = null;
    _configFile = null;
    final candidates = overrideFile != null
        ? <File>[overrideFile]
        : candidateConfigFiles();
    for (final file in candidates) {
      try {
        if (await file.exists()) {
          final raw = await file.readAsString();
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            _config = BootstrapConfig.fromJson(decoded);
            _configFile = file;
            return;
          }
        }
      } catch (_) {}
    }
  }

  /// Applies one-time initial settings from [BootstrapConfig] into
  /// [SharedPreferences] and marks `applied: true` so later user edits persist.
  static Future<void> applyPendingBootstrapPrefs() async {
    final cfg = _config;
    if (cfg == null || cfg.applied) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (cfg.locale != null && cfg.locale!.isNotEmpty) {
        await prefs.setString('locale', cfg.locale!);
      } else if (cfg.locale != null && cfg.locale!.isEmpty) {
        await prefs.remove('locale');
      }
      if (cfg.useLegacyUi != null) {
        await prefs.setBool('enable_music_player_mode', !cfg.useLegacyUi!);
      }
      final updated = cfg.copyWith(applied: true);
      _config = updated;
      if (_configFile != null) {
        await _configFile!.writeAsString(
          const JsonEncoder.withIndent('  ').convert(updated.toJson()),
        );
      }
    } catch (_) {}
  }

  static Future<Directory?> resolveSubdir(String name) async {
    final root = customDataDir;
    if (root == null) return null;
    final dir = Directory(p.join(root, name));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<Directory?> resolveRootDir() async {
    final root = customDataDir;
    if (root == null) return null;
    final dir = Directory(root);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
