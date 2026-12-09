import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:utopia_music/connection/user/login.dart';
import 'package:utopia_music/connection/utils/request.dart';
import 'package:utopia_music/installer/windows_setup_l10n.dart';
import 'package:utopia_music/installer/windows_system_installer.dart';
import 'package:utopia_music/services/desktop/desktop_window_service.dart';
import 'package:utopia_music/utils/app_data_paths.dart';
import 'package:utopia_music/utils/font_utils.dart';

/// Launches the Argus-inspired Fluent Design Setup Wizard (`--setup`).
Future<void> runWindowsSetupWizard({required String payloadDir}) async {
  await DesktopWindowService().init(
    onCloseRequested: () async => exit(0),
  );

  final tempCookieDir = await Directory.systemTemp.createTemp('utopia_setup_cookies_');
  AppDataPaths.setOverrideDataDir(tempCookieDir.path);
  Request();

  runApp(
    WindowsSetupApp(
      payloadDir: payloadDir,
      setupCookieDir: tempCookieDir.path,
    ),
  );
}

/// Launches the Fluent Design Uninstaller (`--uninstall`).
Future<void> runWindowsUninstaller({required String installDir}) async {
  await DesktopWindowService().init(
    onCloseRequested: () async => exit(0),
  );

  runApp(WindowsUninstallApp(installDir: installDir));
}

class _FluentPalette {
  final bool isDark;
  final Color windowBg;
  final Color railBg;
  final Color cardBg;
  final Color inputBg;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentFg;

  const _FluentPalette({
    required this.isDark,
    required this.windowBg,
    required this.railBg,
    required this.cardBg,
    required this.inputBg,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentFg,
  });

  factory _FluentPalette.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return const _FluentPalette(
        isDark: true,
        windowBg: Color(0xFF1A1B1E),
        railBg: Color(0xFF151619),
        cardBg: Color(0xFF23252A),
        inputBg: Color(0xFF1C1D21),
        border: Color(0xFF33363E),
        textPrimary: Color(0xFFF3F4F6),
        textSecondary: Color(0xFFA0A5B1),
        accent: Color(0xFF4CC2FF),
        accentFg: Color(0xFF0A1924),
      );
    }
    return const _FluentPalette(
      isDark: false,
      windowBg: Color(0xFFF3F5F8),
      railBg: Color(0xFFEAECEF),
      cardBg: Color(0xFFFFFFFF),
      inputBg: Color(0xFFF7F8FA),
      border: Color(0xFFDADEE5),
      textPrimary: Color(0xFF1A1C20),
      textSecondary: Color(0xFF5F6571),
      accent: Color(0xFF0067C0),
      accentFg: Color(0xFFFFFFFF),
    );
  }
}

class WindowsSetupApp extends StatefulWidget {
  final String payloadDir;
  final String setupCookieDir;

  const WindowsSetupApp({
    super.key,
    required this.payloadDir,
    required this.setupCookieDir,
  });

  @override
  State<WindowsSetupApp> createState() => _WindowsSetupAppState();
}

class _WindowsSetupAppState extends State<WindowsSetupApp> {
  late SetupL10n _l10n;

  @override
  void initState() {
    super.initState();
    _l10n = SetupL10n.fromSystemLocale(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'MiSans',
      fontFamilyFallback: FontUtils.systemFontFamilyFallback,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0078D4),
        brightness: brightness,
      ),
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF1A1B1E)
          : const Color(0xFFF3F5F8),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: _l10n.windowTitle,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: _SetupWizardPage(
        l10n: _l10n,
        onLocaleChanged: (next) => setState(() => _l10n = next),
        payloadDir: widget.payloadDir,
        setupCookieDir: widget.setupCookieDir,
      ),
    );
  }
}

class _SetupWizardPage extends StatefulWidget {
  final SetupL10n l10n;
  final ValueChanged<SetupL10n> onLocaleChanged;
  final String payloadDir;
  final String setupCookieDir;

  const _SetupWizardPage({
    required this.l10n,
    required this.onLocaleChanged,
    required this.payloadDir,
    required this.setupCookieDir,
  });

  @override
  State<_SetupWizardPage> createState() => _SetupWizardPageState();
}

class _SetupWizardPageState extends State<_SetupWizardPage> {
  int _step = 0; // 0: Welcome, 1: Paths, 2: UI, 3: Login, 4: Install/Done
  String _appVersion = '1.0.2';
  bool _agreeEula = true;
  late TextEditingController _installDirController;
  late TextEditingController _dataDirController;
  bool _desktopShortcut = true;
  bool _startMenuShortcut = true;
  bool _useLegacyUi = false;

  // QR Login state
  final LoginApi _loginApi = LoginApi();
  String? _qrUrl;
  String? _authCode;
  int _qrStatus = 0; // 0: waiting, 1: scanned, 2: expired, 3: success
  bool _loadingQr = false;
  Timer? _pollTimer;

  // Install state
  bool _installing = false;
  bool _installFinished = false;
  double _installProgress = 0.0;
  String _installStatus = '';
  String? _installError;
  bool _launchAfterFinish = true;

  @override
  void initState() {
    super.initState();
    _installDirController = TextEditingController(
      text: WindowsSystemInstaller.defaultInstallDir(),
    );
    _dataDirController = TextEditingController(
      text: WindowsSystemInstaller.defaultDataDir(),
    );
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted && info.version.isNotEmpty) {
        setState(() => _appVersion = info.version);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _installDirController.dispose();
    _dataDirController.dispose();
    super.dispose();
  }

  Future<void> _initQrLogin() async {
    if (_qrStatus == 3) return;
    _pollTimer?.cancel();
    setState(() {
      _loadingQr = true;
      _qrStatus = 0;
    });
    final data = await _loginApi.generateTvQrCode();
    if (!mounted) return;
    if (data != null && data['url'] != null && data['auth_code'] != null) {
      setState(() {
        _qrUrl = data['url'] as String;
        _authCode = data['auth_code'] as String;
        _loadingQr = false;
      });
      _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => _pollQr());
    } else {
      setState(() {
        _loadingQr = false;
        _qrStatus = 2;
      });
    }
  }

  Future<void> _pollQr() async {
    final authCode = _authCode;
    if (authCode == null || !mounted) return;
    final res = await _loginApi.pollTvQrCode(authCode);
    if (!mounted || res == null) return;
    final code = res['code'];
    if (code == 0) {
      _pollTimer?.cancel();
      setState(() => _qrStatus = 3);
    } else if (code == 86039) {
      setState(() => _qrStatus = 1);
    } else if (code == 86038) {
      _pollTimer?.cancel();
      setState(() => _qrStatus = 2);
    }
  }

  Future<void> _pickFolder(TextEditingController controller) async {
    final selected = await WindowsSystemInstaller.pickFolder(
      initialDirectory: Directory(controller.text).existsSync()
          ? controller.text
          : null,
    );
    if (selected != null && selected.isNotEmpty && mounted) {
      setState(() => controller.text = selected);
    }
  }

  Future<void> _showEulaDialog() async {
    String eulaText = '';
    try {
      eulaText = await rootBundle.loadString('assets/documentations/EULA.md');
    } catch (_) {
      eulaText = 'Utopia Music End User License Agreement';
    }
    if (!mounted) return;
    final p = _FluentPalette.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: p.border),
        ),
        title: Text(widget.l10n.viewEula),
        content: SizedBox(
          width: 480,
          height: 300,
          child: SingleChildScrollView(
            child: Text(
              eulaText,
              style: TextStyle(fontSize: 12.5, color: p.textSecondary, height: 1.5),
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(widget.l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _startInstall() async {
    final installDir = _installDirController.text.trim();
    final dataDir = _dataDirController.text.trim();
    if (installDir.isEmpty || dataDir.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.l10n.pathRequiredError)),
      );
      return;
    }

    _pollTimer?.cancel();
    setState(() {
      _step = 4;
      _installing = true;
      _installFinished = false;
      _installError = null;
      _installProgress = 0.0;
      _installStatus = '';
    });

    try {
      await WindowsSystemInstaller.install(
        options: WindowsSetupOptions(
          payloadDir: widget.payloadDir,
          installDir: installDir,
          dataDir: dataDir,
          localeCode: widget.l10n.code,
          useLegacyUi: _useLegacyUi,
          createDesktopShortcut: _desktopShortcut,
          createStartMenuShortcut: _startMenuShortcut,
          setupCookieDir: _qrStatus == 3 ? widget.setupCookieDir : null,
        ),
        appVersion: _appVersion,
        onProgress: (progress, status) {
          if (!mounted) return;
          setState(() {
            _installProgress = progress;
            _installStatus = status;
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _installing = false;
        _installFinished = true;
        _installProgress = 1.0;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _installing = false;
        _installError = e.toString();
      });
    }
  }

  Future<void> _finishAndExit() async {
    if (_installFinished && _launchAfterFinish) {
      final exePath = p.join(
        _installDirController.text.trim(),
        WindowsSystemInstaller.exeName,
      );
      if (await File(exePath).exists()) {
        await Process.start(
          exePath,
          const [],
          workingDirectory: _installDirController.text.trim(),
          mode: ProcessStartMode.detached,
        );
      }
    }
    exit(0);
  }

  void _goToStep(int nextStep) {
    setState(() => _step = nextStep);
    if (nextStep == 3 && _qrUrl == null && _qrStatus != 3) {
      unawaited(_initQrLogin());
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = _FluentPalette.of(context);
    final l10n = widget.l10n;
    final steps = [
      (icon: Icons.waving_hand_outlined, label: l10n.stepWelcome),
      (icon: Icons.folder_outlined, label: l10n.stepPaths),
      (icon: Icons.palette_outlined, label: l10n.stepUi),
      (icon: Icons.qr_code_2_outlined, label: l10n.stepLogin),
      (icon: Icons.check_circle_outline, label: l10n.stepInstall),
    ];

    return Scaffold(
      backgroundColor: pal.windowBg,
      body: Container(
        decoration: BoxDecoration(
          color: pal.windowBg,
          border: Border.all(color: pal.border),
        ),
        child: Column(
          children: [
            _buildTitleBar(pal, l10n),
            Expanded(
              child: Row(
                children: [
                  _buildLeftRail(pal, steps),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                            child: _buildStepBody(pal, l10n),
                          ),
                        ),
                        _buildBottomBar(pal, l10n),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleBar(_FluentPalette pal, SetupL10n l10n) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: pal.railBg,
        border: Border(bottom: BorderSide(color: pal.border)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Image.asset(
              'assets/images/ic_windows.png',
              width: 20,
              height: 20,
              errorBuilder: (_, _, _) =>
                  Icon(Icons.music_note_rounded, size: 18, color: pal.accent),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (_) => DesktopWindowService().startDragging(),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${l10n.windowTitle} · v$_appVersion',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: pal.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: pal.cardBg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pal.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: l10n.code,
                isDense: true,
                dropdownColor: pal.cardBg,
                style: TextStyle(fontSize: 12, color: pal.textPrimary),
                icon: Icon(Icons.language, size: 14, color: pal.textSecondary),
                onChanged: (code) {
                  if (code != null) {
                    widget.onLocaleChanged(SetupL10n.fromCode(code));
                  }
                },
                items: SetupL10n.all
                    .map(
                      (item) => DropdownMenuItem<String>(
                        value: item.code,
                        child: Text(item.nativeName),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.remove, size: 16, color: pal.textSecondary),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 28),
            onPressed: () => DesktopWindowService().minimize(),
          ),
          IconButton(
            icon: Icon(Icons.close, size: 16, color: pal.textSecondary),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 28),
            onPressed: _installing ? null : () => exit(0),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftRail(
    _FluentPalette pal,
    List<({IconData icon, String label})> steps,
  ) {
    return Container(
      width: 208,
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
      decoration: BoxDecoration(
        color: pal.railBg,
        border: Border(right: BorderSide(color: pal.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < steps.length; i++) ...[
            _buildRailStepItem(
              pal: pal,
              index: i,
              icon: steps[i].icon,
              label: steps[i].label,
            ),
            const SizedBox(height: 6),
          ],
          const Spacer(),
          Text(
            'UtopiaXC · Fluent Setup',
            style: TextStyle(fontSize: 11, color: pal.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildRailStepItem({
    required _FluentPalette pal,
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isCurrent = _step == index;
    final isDone = index < _step || (_step == 4 && _installFinished && index == 4);
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: isCurrent ? pal.cardBg : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        border: isCurrent ? Border.all(color: pal.border) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color: isCurrent ? pal.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            isDone ? Icons.check_circle : icon,
            size: 16,
            color: isDone
                ? const Color(0xFF3FB950)
                : (isCurrent ? pal.accent : pal.textSecondary),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                color: isCurrent ? pal.textPrimary : pal.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepBody(_FluentPalette pal, SetupL10n l10n) {
    switch (_step) {
      case 0:
        return _buildWelcomeStep(pal, l10n);
      case 1:
        return _buildPathsStep(pal, l10n);
      case 2:
        return _buildUiStyleStep(pal, l10n);
      case 3:
        return _buildLoginStep(pal, l10n);
      default:
        return _buildInstallStep(pal, l10n);
    }
  }

  Widget _buildWelcomeStep(_FluentPalette pal, SetupL10n l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: pal.cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: pal.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/ic_windows.png',
                  width: 56,
                  height: 56,
                  errorBuilder: (_, _, _) => Container(
                    width: 56,
                    height: 56,
                    color: pal.accent.withValues(alpha: 0.15),
                    child: Icon(Icons.music_note_rounded, color: pal.accent, size: 30),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Utopia Music',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: pal.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.welcomeSubtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: pal.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: pal.cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: pal.border),
          ),
          child: Row(
            children: [
              Icon(Icons.translate, size: 18, color: pal.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.languageLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: pal.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: pal.inputBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: pal.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: l10n.code,
                    dropdownColor: pal.cardBg,
                    style: TextStyle(fontSize: 13, color: pal.textPrimary),
                    onChanged: (code) {
                      if (code != null) {
                        widget.onLocaleChanged(SetupL10n.fromCode(code));
                      }
                    },
                    items: SetupL10n.all
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item.code,
                            child: Text(item.nativeName),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: pal.cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: pal.border),
          ),
          child: Row(
            children: [
              Checkbox(
                value: _agreeEula,
                activeColor: pal.accent,
                onChanged: (v) => setState(() => _agreeEula = v ?? false),
              ),
              Expanded(
                child: Text(
                  l10n.agreeEula,
                  style: TextStyle(fontSize: 12.5, color: pal.textPrimary),
                ),
              ),
              TextButton(
                onPressed: _showEulaDialog,
                child: Text(l10n.viewEula, style: TextStyle(color: pal.accent)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPathsStep(_FluentPalette pal, SetupL10n l10n) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPathCard(
            pal: pal,
            l10n: l10n,
            icon: Icons.install_desktop_outlined,
            title: l10n.installDirLabel,
            subtitle: l10n.installDirDesc,
            controller: _installDirController,
            onReset: () => setState(
              () => _installDirController.text =
                  WindowsSystemInstaller.defaultInstallDir(),
            ),
          ),
          const SizedBox(height: 12),
          _buildPathCard(
            pal: pal,
            l10n: l10n,
            icon: Icons.storage_outlined,
            title: l10n.dataDirLabel,
            subtitle: l10n.dataDirDesc,
            controller: _dataDirController,
            onReset: () => setState(
              () => _dataDirController.text =
                  WindowsSystemInstaller.defaultDataDir(),
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: pal.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: pal.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.desktopShortcut,
                      style: TextStyle(fontSize: 13, color: pal.textPrimary),
                    ),
                    value: _desktopShortcut,
                    activeThumbColor: pal.accent,
                    onChanged: (v) => setState(() => _desktopShortcut = v),
                  ),
                  Divider(height: 1, color: pal.border),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.startMenuShortcut,
                      style: TextStyle(fontSize: 13, color: pal.textPrimary),
                    ),
                    value: _startMenuShortcut,
                    activeThumbColor: pal.accent,
                    onChanged: (v) => setState(() => _startMenuShortcut = v),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPathCard({
    required _FluentPalette pal,
    required SetupL10n l10n,
    required IconData icon,
    required String title,
    required String subtitle,
    required TextEditingController controller,
    required VoidCallback onReset,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: pal.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: pal.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: onReset,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 26),
                ),
                child: Text(
                  l10n.resetDefault,
                  style: TextStyle(fontSize: 11.5, color: pal.accent),
                ),
              ),
            ],
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11.5, color: pal.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: TextStyle(fontSize: 12.5, color: pal.textPrimary),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: pal.inputBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: pal.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: pal.border),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _pickFolder(controller),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: pal.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text(l10n.browse, style: TextStyle(color: pal.textPrimary)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUiStyleStep(_FluentPalette pal, SetupL10n l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.uiSectionTitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: pal.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.uiSectionDesc,
          style: TextStyle(fontSize: 12.5, color: pal.textSecondary),
        ),
        const SizedBox(height: 18),
        _buildUiOptionCard(
          pal: pal,
          selected: !_useLegacyUi,
          icon: Icons.headphones_rounded,
          title: l10n.uiModernTitle,
          description: l10n.uiModernDesc,
          badge: l10n.recommendedBadge,
          onTap: () => setState(() => _useLegacyUi = false),
        ),
        const SizedBox(height: 12),
        _buildUiOptionCard(
          pal: pal,
          selected: _useLegacyUi,
          icon: Icons.view_agenda_outlined,
          title: l10n.uiLegacyTitle,
          description: l10n.uiLegacyDesc,
          onTap: () => setState(() => _useLegacyUi = true),
        ),
      ],
    );
  }

  Widget _buildUiOptionCard({
    required _FluentPalette pal,
    required bool selected,
    required IconData icon,
    required String title,
    required String description,
    String? badge,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: pal.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? pal.accent : pal.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: selected
                    ? pal.accent.withValues(alpha: 0.14)
                    : pal.inputBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: selected ? pal.accent : pal.textSecondary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: pal.textPrimary,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: pal.accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: pal.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: pal.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 18,
              color: selected ? pal.accent : pal.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginStep(_FluentPalette pal, SetupL10n l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.loginTitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: pal.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.loginDesc,
          style: TextStyle(fontSize: 12.5, color: pal.textSecondary),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: pal.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: pal.border),
            ),
            child: _qrStatus == 3
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 56,
                        color: Color(0xFF3FB950),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.loginSuccess,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: pal.textPrimary,
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 176,
                        height: 176,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: pal.border),
                        ),
                        child: _loadingQr
                            ? const Center(child: CircularProgressIndicator())
                            : (_qrUrl != null && _qrStatus != 2)
                                ? QrImageView(
                                    data: _qrUrl!,
                                    version: QrVersions.auto,
                                    size: 160,
                                  )
                                : Center(
                                    child: IconButton(
                                      icon: const Icon(Icons.refresh, size: 34),
                                      onPressed: _initQrLogin,
                                    ),
                                  ),
                      ),
                      const SizedBox(height: 14),
                      if (_qrStatus == 1)
                        Text(
                          l10n.loginScannedConfirm,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: pal.accent,
                          ),
                        )
                      else if (_qrStatus == 2)
                        TextButton.icon(
                          onPressed: _initQrLogin,
                          icon: const Icon(Icons.refresh, size: 16),
                          label: Text(l10n.loginExpired),
                        )
                      else
                        Text(
                          l10n.loginScanHint,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: pal.textSecondary,
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildInstallStep(_FluentPalette pal, SetupL10n l10n) {
    if (_installError != null) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: pal.cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.redAccent),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 42),
              const SizedBox(height: 10),
              Text(
                _installError!,
                style: TextStyle(fontSize: 12.5, color: pal.textPrimary),
              ),
            ],
          ),
        ),
      );
    }

    if (_installFinished) {
      return Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: pal.cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: pal.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF3FB950),
                size: 56,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.installCompleteTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: pal.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.installCompleteDesc,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: pal.textSecondary),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: _launchAfterFinish,
                    activeColor: pal.accent,
                    onChanged: (v) =>
                        setState(() => _launchAfterFinish = v ?? true),
                  ),
                  Text(
                    l10n.launchAfterFinish,
                    style: TextStyle(fontSize: 13, color: pal.textPrimary),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: pal.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: pal.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.installingTitle,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: pal.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.installingDesc,
              style: TextStyle(fontSize: 12.5, color: pal.textSecondary),
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _installProgress,
                minHeight: 7,
                backgroundColor: pal.inputBg,
                color: pal.accent,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _installStatus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: pal.textSecondary),
                  ),
                ),
                Text(
                  '${(_installProgress * 100).round()}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: pal.accent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(_FluentPalette pal, SetupL10n l10n) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: pal.railBg,
        border: Border(top: BorderSide(color: pal.border)),
      ),
      child: Row(
        children: [
          if (_step < 4)
            OutlinedButton(
              onPressed: () => exit(0),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: pal.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Text(l10n.cancel, style: TextStyle(color: pal.textPrimary)),
            ),
          const Spacer(),
          if (_step > 0 && _step < 4) ...[
            OutlinedButton(
              onPressed: () => _goToStep(_step - 1),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: pal.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Text(l10n.previous, style: TextStyle(color: pal.textPrimary)),
            ),
            const SizedBox(width: 10),
          ],
          if (_step < 3)
            FilledButton(
              onPressed: (_step == 0 && !_agreeEula)
                  ? null
                  : () => _goToStep(_step + 1),
              style: FilledButton.styleFrom(
                backgroundColor: pal.accent,
                foregroundColor: pal.accentFg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Text(l10n.next),
            ),
          if (_step == 3) ...[
            if (_qrStatus != 3) ...[
              OutlinedButton(
                onPressed: _startInstall,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: pal.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text(l10n.loginSkip, style: TextStyle(color: pal.textPrimary)),
              ),
              const SizedBox(width: 10),
            ],
            FilledButton(
              onPressed: _startInstall,
              style: FilledButton.styleFrom(
                backgroundColor: pal.accent,
                foregroundColor: pal.accentFg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Text(l10n.installNow),
            ),
          ],
          if (_step == 4 && !_installing)
            FilledButton(
              onPressed: _installError != null ? () => exit(1) : _finishAndExit,
              style: FilledButton.styleFrom(
                backgroundColor: pal.accent,
                foregroundColor: pal.accentFg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Text(_installError != null ? l10n.close : l10n.finish),
            ),
        ],
      ),
    );
  }
}

class WindowsUninstallApp extends StatefulWidget {
  final String installDir;

  const WindowsUninstallApp({super.key, required this.installDir});

  @override
  State<WindowsUninstallApp> createState() => _WindowsUninstallAppState();
}

class _WindowsUninstallAppState extends State<WindowsUninstallApp> {
  bool _removeUserData = false;
  bool _busy = false;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final l10n = SetupL10n.fromSystemLocale(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(useMaterial3: true, fontFamily: 'MiSans', brightness: Brightness.light),
      darkTheme: ThemeData(useMaterial3: true, fontFamily: 'MiSans', brightness: Brightness.dark),
      home: Builder(
        builder: (ctx) {
          final pal = _FluentPalette.of(ctx);
          return Scaffold(
            backgroundColor: pal.windowBg,
            body: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: pal.windowBg,
                border: Border.all(color: pal.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onPanStart: (_) => DesktopWindowService().startDragging(),
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: pal.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.uninstallTitle,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: pal.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, size: 16, color: pal.textSecondary),
                          onPressed: _busy ? null : () => exit(0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _done ? l10n.uninstallDone : l10n.uninstallDesc,
                    style: TextStyle(fontSize: 13, color: pal.textSecondary),
                  ),
                  if (!_done) ...[
                    const SizedBox(height: 16),
                    Material(
                      color: pal.cardBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: pal.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: SwitchListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            l10n.uninstallRemoveData,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: pal.textPrimary,
                            ),
                          ),
                          value: _removeUserData,
                          activeThumbColor: pal.accent,
                          onChanged: _busy
                              ? null
                              : (v) => setState(() => _removeUserData = v),
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (!_done) ...[
                        OutlinedButton(
                          onPressed: _busy ? null : () => exit(0),
                          child: Text(l10n.cancel),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: _busy
                              ? null
                              : () async {
                                  setState(() => _busy = true);
                                  await WindowsSystemInstaller.uninstall(
                                    installDir: widget.installDir,
                                    removeUserData: _removeUserData,
                                  );
                                  if (mounted) {
                                    setState(() {
                                      _busy = false;
                                      _done = true;
                                    });
                                  }
                                },
                          child: Text(l10n.uninstallConfirm),
                        ),
                      ] else
                        FilledButton(
                          onPressed: () => exit(0),
                          child: Text(l10n.close),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
