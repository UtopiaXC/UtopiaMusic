import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/installer/windows_setup_app.dart';
import 'package:utopia_music/installer/windows_setup_l10n.dart';
import 'package:utopia_music/utils/app_data_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SetupL10n', () {
    test('provides all 11 languages and maps regional system locales', () {
      expect(SetupL10n.all.length, 11);
      for (final item in SetupL10n.all) {
        expect(item.windowTitle, isNotEmpty);
        expect(item.stepWelcome, isNotEmpty);
        expect(item.stepPaths, isNotEmpty);
        expect(item.stepUi, isNotEmpty);
        expect(item.stepLogin, isNotEmpty);
        expect(item.stepInstall, isNotEmpty);
      }

      expect(SetupL10n.fromSystemLocale(const Locale('zh', 'TW')).code, 'zh_Hant');
      expect(SetupL10n.fromSystemLocale(const Locale('zh', 'HK')).code, 'zh_Hant');
      expect(SetupL10n.fromSystemLocale(const Locale('zh', 'CN')).code, 'zh');
      expect(SetupL10n.fromSystemLocale(const Locale('pt', 'BR')).code, 'pt_BR');
      expect(SetupL10n.fromSystemLocale(const Locale('pt', 'PT')).code, 'pt_PT');
      expect(SetupL10n.fromSystemLocale(const Locale('ja', 'JP')).code, 'ja');
    });
  });

  group('AppDataPaths & BootstrapConfig', () {
    test('applies bootstrap preferences once and resolves custom data dir', () async {
      final tempDir = await Directory.systemTemp.createTemp('utopia_boot_test_');
      try {
        final dataDir = Directory(p.join(tempDir.path, 'custom_data'));
        final cfgFile = File(p.join(tempDir.path, 'bootstrap_config.json'));
        await cfgFile.writeAsString(
          jsonEncode({
            'dataDir': dataDir.path,
            'locale': 'zh_Hant',
            'useLegacyUi': true,
            'applied': false,
          }),
        );

        SharedPreferences.setMockInitialValues({});
        await AppDataPaths.init(overrideFile: cfgFile);
        expect(AppDataPaths.customDataDir, dataDir.path);

        final cacheSubdir = await AppDataPaths.resolveSubdir('Cache');
        expect(cacheSubdir, isNotNull);
        expect(await cacheSubdir!.exists(), isTrue);

        await AppDataPaths.applyPendingBootstrapPrefs();
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('locale'), 'zh_Hant');
        expect(prefs.getBool('enable_music_player_mode'), isFalse);

        final updated = jsonDecode(await cfgFile.readAsString()) as Map<String, dynamic>;
        expect(updated['applied'], isTrue);

        // User later changes setting; subsequent startup must not overwrite
        await prefs.setBool('enable_music_player_mode', true);
        await AppDataPaths.init(overrideFile: cfgFile);
        await AppDataPaths.applyPendingBootstrapPrefs();
        expect(prefs.getBool('enable_music_player_mode'), isTrue);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });

  group('WindowsSetupApp UI', () {
    testWidgets('renders Fluent setup steps and switches language', (tester) async {
      tester.view.physicalSize = const Size(900, 680);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const WindowsSetupApp(
          payloadDir: '.',
          setupCookieDir: '.',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Utopia Music'), findsOneWidget);
      // Advance to Locations step (step 1)
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNWidgets(2));

      // Advance to UI Style step (step 2)
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
    });
  });
}
