import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/providers/settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall methodCall) async => '.',
        );
  });

  group('i18n Multi-Locale Support', () {
    const expectedTags = <String>{
      'en',
      'zh',
      'zh_Hant',
      'ja',
      'ko',
      'ru',
      'de',
      'es',
      'pt_PT',
      'pt_BR',
      'fr',
    };

    test('S.delegate.supportedLocales exposes all 11 configured locales', () {
      final actualTags = S.delegate.supportedLocales
          .map(SettingsProvider.serializeLocale)
          .toSet();
      expect(actualTags, containsAll(expectedTags));
      expect(actualTags.length, expectedTags.length);
    });

    test('All 11 locales load via S.load and interpolate placeholders', () async {
      final captured = <String, Map<String, String>>{};
      for (final locale in S.delegate.supportedLocales) {
        final tag = SettingsProvider.serializeLocale(locale);
        final s = await S.load(locale);
        captured[tag] = {
          'settings': s.pages_tag_settings,
          'refresh': s.common_refresh,
          'video': s.pages_search_tag_video,
          'network': s.pages_settings_tag_network,
          'cache': s.pages_settings_tag_download_performance_cache,
          'download': s.common_download,
          'screenOn': s.pages_settings_appearance_always_turn_on,
          'glassQuality': s.pages_settings_appearance_liquid_glass_quality,
          'glassQualityDesc': s.pages_settings_appearance_liquid_glass_quality_desc,
          'glassQualityLow': s.pages_settings_appearance_liquid_glass_quality_low,
          'glassQualityBalanced': s.pages_settings_appearance_liquid_glass_quality_balanced,
          'glassQualityHigh': s.pages_settings_appearance_liquid_glass_quality_high,
          'deleteConfirm': s.pages_library_playlist_delete_confirm('Sample'),
          'cloneFailed': s.pages_library_online_clone_failed('ERR_500'),
        };

        expect(captured[tag]!['settings'], isNotEmpty, reason: 'settings ($tag)');
        expect(captured[tag]!['refresh'], isNotEmpty, reason: 'refresh ($tag)');
        expect(captured[tag]!['glassQuality'], isNotEmpty, reason: 'glassQuality ($tag)');
        expect(captured[tag]!['glassQualityDesc'], isNotEmpty, reason: 'glassQualityDesc ($tag)');
        expect(captured[tag]!['glassQualityLow'], isNotEmpty, reason: 'glassQualityLow ($tag)');
        expect(captured[tag]!['glassQualityBalanced'], isNotEmpty, reason: 'glassQualityBalanced ($tag)');
        expect(captured[tag]!['glassQualityHigh'], isNotEmpty, reason: 'glassQualityHigh ($tag)');
        expect(
          captured[tag]!['deleteConfirm'],
          contains('Sample'),
          reason: 'title placeholder ($tag)',
        );
        expect(
          captured[tag]!['cloneFailed'],
          contains('ERR_500'),
          reason: 'error placeholder ($tag)',
        );
      }

      // Traditional Chinese follows HK/TW/MO terminology rather than SC glyph swap
      final zh = captured['zh']!;
      final zhHant = captured['zh_Hant']!;
      expect(zh['settings'], '设置');
      expect(zhHant['settings'], '設定');
      expect(zh['video'], '视频');
      expect(zhHant['video'], '影片');
      expect(zh['network'], '网络');
      expect(zhHant['network'], '網路');
      expect(zh['refresh'], '刷新');
      expect(zhHant['refresh'], '重新整理');
      expect(zh['cache'], '缓存');
      expect(zhHant['cache'], '快取');

      // European Portuguese vs Brazilian Portuguese distinct idioms
      final ptPt = captured['pt_PT']!;
      final ptBr = captured['pt_BR']!;
      expect(ptPt['settings'], isNot(ptBr['settings']));
      expect(ptPt['download'], isNot(ptBr['download']));
      expect(ptPt['screenOn'], isNot(ptBr['screenOn']));

      // Non-CJK / other added languages are properly localized
      expect(captured['ja']!['settings'], isNot('Settings'));
      expect(captured['ko']!['settings'], isNot('Settings'));
      expect(captured['ru']!['settings'], isNot('Settings'));
      expect(captured['de']!['settings'], isNot('Settings'));
      expect(captured['es']!['settings'], isNot('Settings'));
      expect(captured['fr']!['settings'], isNot('Settings'));
    });

    test('SettingsProvider serializes, parses, and reloads regional locales', () async {
      expect(
        SettingsProvider.serializeLocale(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        'zh_Hant',
      );
      expect(
        SettingsProvider.parseLocale('zh_Hant'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
      expect(
        SettingsProvider.parseLocale('zh-Hant'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
      expect(
        SettingsProvider.parseLocale('pt_BR'),
        const Locale('pt', 'BR'),
      );
      expect(
        SettingsProvider.parseLocale('pt-PT'),
        const Locale('pt', 'PT'),
      );

      for (final target in const [
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        Locale('pt', 'PT'),
        Locale('pt', 'BR'),
        Locale('ja'),
        Locale('ko'),
        Locale('ru'),
        Locale('de'),
        Locale('es'),
        Locale('fr'),
      ]) {
        SharedPreferences.setMockInitialValues({});
        final provider = SettingsProvider();
        while (!provider.isSettingsLoaded) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        await provider.setLocale(target);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('locale'), SettingsProvider.serializeLocale(target));

        final reloaded = SettingsProvider();
        while (!reloaded.isSettingsLoaded) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        expect(
          SettingsProvider.matchSupportedLocale(
            reloaded.locale,
            S.delegate.supportedLocales,
          ),
          SettingsProvider.matchSupportedLocale(
            target,
            S.delegate.supportedLocales,
          ),
        );
      }
    });

    test('resolveSystemLocale maps HK/TW/MO and Portuguese regions cleanly', () {
      final supported = S.delegate.supportedLocales;

      expect(
        SettingsProvider.serializeLocale(
          SettingsProvider.resolveSystemLocale(
            const [Locale('zh', 'TW')],
            supported,
          ),
        ),
        'zh_Hant',
      );
      expect(
        SettingsProvider.serializeLocale(
          SettingsProvider.resolveSystemLocale(
            const [Locale('zh', 'HK')],
            supported,
          ),
        ),
        'zh_Hant',
      );
      expect(
        SettingsProvider.serializeLocale(
          SettingsProvider.resolveSystemLocale(
            const [Locale('zh', 'MO')],
            supported,
          ),
        ),
        'zh_Hant',
      );
      expect(
        SettingsProvider.serializeLocale(
          SettingsProvider.resolveSystemLocale(
            const [Locale('zh', 'CN')],
            supported,
          ),
        ),
        'zh',
      );
      expect(
        SettingsProvider.serializeLocale(
          SettingsProvider.resolveSystemLocale(
            const [Locale('pt', 'BR')],
            supported,
          ),
        ),
        'pt_BR',
      );
      expect(
        SettingsProvider.serializeLocale(
          SettingsProvider.resolveSystemLocale(
            const [Locale('pt', 'PT')],
            supported,
          ),
        ),
        'pt_PT',
      );
      expect(
        SettingsProvider.serializeLocale(
          SettingsProvider.resolveSystemLocale(
            const [Locale('pt')],
            supported,
          ),
        ),
        'pt_PT',
      );
      expect(
        SettingsProvider.serializeLocale(
          SettingsProvider.resolveSystemLocale(
            const [Locale('ja', 'JP')],
            supported,
          ),
        ),
        'ja',
      );
    });
  });
}
