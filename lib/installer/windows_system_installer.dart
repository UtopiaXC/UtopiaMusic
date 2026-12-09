import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:utopia_music/utils/app_data_paths.dart';

/// Configuration chosen by the user in the Fluent Setup Wizard.
class WindowsSetupOptions {
  final String payloadDir;
  final String installDir;
  final String dataDir;
  final String localeCode;
  final bool useLegacyUi;
  final bool createDesktopShortcut;
  final bool createStartMenuShortcut;
  final String? setupCookieDir;

  const WindowsSetupOptions({
    required this.payloadDir,
    required this.installDir,
    required this.dataDir,
    required this.localeCode,
    required this.useLegacyUi,
    required this.createDesktopShortcut,
    required this.createStartMenuShortcut,
    this.setupCookieDir,
  });
}

/// Performs the actual Windows file deployment, bootstrap configuration write,
/// shortcut creation, Add/Remove Programs registration, and uninstallation.
class WindowsSystemInstaller {
  static const String appName = 'Utopia Music';
  static const String exeName = 'utopia_music.exe';
  static const String uninstallRegKey =
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\UtopiaMusic';

  static String defaultInstallDir() {
    final localAppData = Platform.environment['LOCALAPPDATA'] ?? r'C:\Users\Public';
    return p.join(localAppData, 'Programs', 'UtopiaMusic');
  }

  static String defaultDataDir() {
    final localAppData = Platform.environment['LOCALAPPDATA'] ?? r'C:\Users\Public';
    return p.join(localAppData, 'UtopiaMusic', 'data');
  }

  /// Opens the native Windows folder selection dialog via WinForms STA PowerShell.
  static Future<String?> pickFolder({
    String? initialDirectory,
    String? description,
  }) async {
    String esc(String s) => s.replaceAll("'", "''");
    final initLine = (initialDirectory != null && initialDirectory.isNotEmpty)
        ? "\$dlg.SelectedPath = '${esc(initialDirectory)}'"
        : '';
    final descLine = (description != null && description.isNotEmpty)
        ? "\$dlg.Description = '${esc(description)}'"
        : '';
    final script = '''
Add-Type -AssemblyName System.Windows.Forms
\$dlg = New-Object System.Windows.Forms.FolderBrowserDialog
\$dlg.ShowNewFolderButton = \$true
$initLine
$descLine
if (\$dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
  [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
  Write-Output \$dlg.SelectedPath
}
''';
    final res = await Process.run(
      'powershell',
      ['-NoProfile', '-NonInteractive', '-STA', '-Command', script],
    );
    if (res.exitCode == 0) {
      final out = (res.stdout as String).trim();
      if (out.isNotEmpty) return out;
    }
    return null;
  }

  static Future<void> install({
    required WindowsSetupOptions options,
    required String appVersion,
    required void Function(double progress, String statusText) onProgress,
  }) async {
    final sourceDir = Directory(options.payloadDir);
    if (!await sourceDir.exists()) {
      throw FileSystemException('Setup payload directory not found', options.payloadDir);
    }

    final targetDir = Directory(options.installDir);
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final dataDir = Directory(options.dataDir);
    if (!await dataDir.exists()) {
      await dataDir.create(recursive: true);
    }

    // 1. Copy payload files with real file-count progress
    final files = <File>[];
    await for (final entity in sourceDir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        files.add(entity);
      }
    }

    final total = files.isEmpty ? 1 : files.length;
    for (int i = 0; i < files.length; i++) {
      final src = files[i];
      final rel = p.relative(src.path, from: sourceDir.path);
      final destPath = p.join(targetDir.path, rel);
      final destParent = Directory(p.dirname(destPath));
      if (!await destParent.exists()) {
        await destParent.create(recursive: true);
      }
      await src.copy(destPath);
      onProgress((i + 1) / total * 0.85, rel);
    }

    // 2. Copy Bilibili cookies captured during setup (if any) into chosen dataDir/.cookies
    if (options.setupCookieDir != null && options.setupCookieDir!.isNotEmpty) {
      final srcCookies = Directory(p.join(options.setupCookieDir!, '.cookies'));
      if (await srcCookies.exists()) {
        final destCookies = Directory(p.join(dataDir.path, '.cookies'));
        if (!await destCookies.exists()) {
          await destCookies.create(recursive: true);
        }
        await for (final entity in srcCookies.list(recursive: true, followLinks: false)) {
          if (entity is File) {
            final rel = p.relative(entity.path, from: srcCookies.path);
            final destFile = File(p.join(destCookies.path, rel));
            await Directory(p.dirname(destFile.path)).create(recursive: true);
            await entity.copy(destFile.path);
          }
        }
      }
    }
    onProgress(0.90, 'utopia_bootstrap.json');

    // 3. Write bootstrap config both next to exe and in %LOCALAPPDATA%\UtopiaMusic
    final bootstrap = BootstrapConfig(
      dataDir: dataDir.path,
      locale: options.localeCode,
      useLegacyUi: options.useLegacyUi,
      applied: false,
    );
    final jsonContent = const JsonEncoder.withIndent('  ').convert(bootstrap.toJson());
    await File(p.join(targetDir.path, 'utopia_bootstrap.json')).writeAsString(jsonContent);

    final localAppData = Platform.environment['LOCALAPPDATA'];
    if (localAppData != null && localAppData.isNotEmpty) {
      final cfgDir = Directory(p.join(localAppData, 'UtopiaMusic'));
      await cfgDir.create(recursive: true);
      await File(p.join(cfgDir.path, 'bootstrap_config.json')).writeAsString(jsonContent);
    }

    onProgress(0.95, 'Shortcuts & Registry');
    final installedExe = p.join(targetDir.path, exeName);

    // 4. Create Desktop / Start Menu shortcuts via WScript.Shell
    if (options.createDesktopShortcut) {
      final desktop = _desktopDir();
      if (desktop != null) {
        await _createShortcut(
          shortcutPath: p.join(desktop, '$appName.lnk'),
          targetPath: installedExe,
          workingDir: targetDir.path,
        );
      }
    }
    if (options.createStartMenuShortcut) {
      final startPrograms = _startMenuProgramsDir();
      if (startPrograms != null) {
        final menuFolder = Directory(p.join(startPrograms, appName));
        await menuFolder.create(recursive: true);
        await _createShortcut(
          shortcutPath: p.join(menuFolder.path, '$appName.lnk'),
          targetPath: installedExe,
          workingDir: targetDir.path,
        );
        await _createShortcut(
          shortcutPath: p.join(menuFolder.path, 'Uninstall $appName.lnk'),
          targetPath: installedExe,
          workingDir: targetDir.path,
          arguments: '--uninstall --install-dir="${targetDir.path}"',
        );
      }
    }

    // 5. Register Add/Remove Programs uninstall entry (HKCU, no UAC needed)
    await _registerUninstallEntry(
      installDir: targetDir.path,
      exePath: installedExe,
      version: appVersion,
    );

    onProgress(1.0, appName);
  }

  static Future<void> uninstall({
    required String installDir,
    required bool removeUserData,
  }) async {
    final desktop = _desktopDir();
    if (desktop != null) {
      final lnk = File(p.join(desktop, '$appName.lnk'));
      if (await lnk.exists()) {
        await lnk.delete();
      }
    }
    final startPrograms = _startMenuProgramsDir();
    if (startPrograms != null) {
      final menuFolder = Directory(p.join(startPrograms, appName));
      if (await menuFolder.exists()) {
        await menuFolder.delete(recursive: true);
      }
    }

    await Process.run('reg', ['delete', uninstallRegKey, '/f']);

    if (removeUserData) {
      final dataDir = AppDataPaths.customDataDir ?? defaultDataDir();
      final d = Directory(dataDir);
      if (await d.exists()) {
        try {
          await d.delete(recursive: true);
        } catch (_) {}
      }
      final localAppData = Platform.environment['LOCALAPPDATA'];
      if (localAppData != null && localAppData.isNotEmpty) {
        final cfg = File(p.join(localAppData, 'UtopiaMusic', 'bootstrap_config.json'));
        if (await cfg.exists()) {
          try {
            await cfg.delete();
          } catch (_) {}
        }
      }
    }

    // Schedule removal of installDir after this process exits so exe is unlocked
    final safePath = installDir.replaceAll('"', '');
    await Process.start(
      'cmd',
      ['/c', 'ping -n 2 127.0.0.1 >nul & rmdir /s /q "$safePath"'],
      mode: ProcessStartMode.detached,
    );
  }

  static String? _desktopDir() {
    final userProfile = Platform.environment['USERPROFILE'];
    if (userProfile == null || userProfile.isEmpty) return null;
    return p.join(userProfile, 'Desktop');
  }

  static String? _startMenuProgramsDir() {
    final appData = Platform.environment['APPDATA'];
    if (appData == null || appData.isEmpty) return null;
    return p.join(appData, 'Microsoft', 'Windows', 'Start Menu', 'Programs');
  }

  static Future<void> _createShortcut({
    required String shortcutPath,
    required String targetPath,
    required String workingDir,
    String arguments = '',
  }) async {
    String esc(String s) => s.replaceAll("'", "''");
    final script = '''
\$ws = New-Object -ComObject WScript.Shell
\$s = \$ws.CreateShortcut('${esc(shortcutPath)}')
\$s.TargetPath = '${esc(targetPath)}'
\$s.WorkingDirectory = '${esc(workingDir)}'
\$s.Arguments = '${esc(arguments)}'
\$s.IconLocation = '${esc(targetPath)},0'
\$s.Save()
''';
    await Process.run(
      'powershell',
      ['-NoProfile', '-NonInteractive', '-Command', script],
    );
  }

  static Future<void> _registerUninstallEntry({
    required String installDir,
    required String exePath,
    required String version,
  }) async {
    final uninstallCmd = '"$exePath" --uninstall --install-dir="$installDir"';
    final entries = <List<String>>[
      ['add', uninstallRegKey, '/v', 'DisplayName', '/t', 'REG_SZ', '/d', appName, '/f'],
      ['add', uninstallRegKey, '/v', 'DisplayVersion', '/t', 'REG_SZ', '/d', version, '/f'],
      ['add', uninstallRegKey, '/v', 'Publisher', '/t', 'REG_SZ', '/d', 'UtopiaXC', '/f'],
      ['add', uninstallRegKey, '/v', 'InstallLocation', '/t', 'REG_SZ', '/d', installDir, '/f'],
      ['add', uninstallRegKey, '/v', 'DisplayIcon', '/t', 'REG_SZ', '/d', exePath, '/f'],
      ['add', uninstallRegKey, '/v', 'UninstallString', '/t', 'REG_SZ', '/d', uninstallCmd, '/f'],
      ['add', uninstallRegKey, '/v', 'NoModify', '/t', 'REG_DWORD', '/d', '1', '/f'],
      ['add', uninstallRegKey, '/v', 'NoRepair', '/t', 'REG_DWORD', '/d', '1', '/f'],
    ];
    for (final args in entries) {
      await Process.run('reg', args);
    }
  }
}
