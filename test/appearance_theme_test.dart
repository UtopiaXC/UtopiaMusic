import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/layouts/mobile_layout.dart';
import 'package:utopia_music/pages/main/discover/music_player_discover_page.dart';
import 'package:utopia_music/pages/main/settings/fragments/appearance_settings_page.dart';
import 'package:utopia_music/pages/main/settings/widgets/settings_widgets.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/services/audio/playback_validator_service.dart';
import 'package:utopia_music/models/live_room.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';
import 'package:utopia_music/widgets/common/liquid_glass_controls.dart';
import 'package:utopia_music/widgets/common/liquid_glass_switch.dart';
import 'package:utopia_music/widgets/live/live_room_card.dart';
import 'package:utopia_music/widgets/player/mini_player.dart';
import 'package:utopia_music/widgets/song_list/song_list_item.dart';
import 'package:utopia_music/widgets/video/video_detail_info.dart';
import 'package:utopia_music/pages/main/library/widgets/playlist_category_widget.dart';

class _MobileTestSettingsProvider extends SettingsProvider {
  bool _mobileLiquidGlass = false;

  @override
  bool get enableLiquidGlass => _mobileLiquidGlass;

  @override
  Future<void> setEnableLiquidGlass(bool value) async {
    _mobileLiquidGlass = value;
    notifyListeners();
    await super.setEnableLiquidGlass(value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall methodCall) async => '.',
        );
  });

  group('Appearance Settings & Theme Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('enableLiquidGlass and enableMonetColor default to false', () async {
      final provider = SettingsProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(provider.enableLiquidGlass, false);
      expect(provider.enableMonetColor, false);
      expect(provider.isMonetColorActive, false);
    });

    test(
      'enableLiquidGlass defaults to true on iOS and respects user opt-out',
      () async {
        SettingsProvider.debugIsIosOverride = true;
        addTearDown(() => SettingsProvider.debugIsIosOverride = null);

        final provider = SettingsProvider();
        expect(provider.enableLiquidGlass, true);
        await Future.delayed(const Duration(milliseconds: 50));
        expect(provider.enableLiquidGlass, true);

        await provider.setEnableLiquidGlass(false);
        expect(provider.enableLiquidGlass, false);

        final reloaded = SettingsProvider();
        await Future.delayed(const Duration(milliseconds: 50));
        expect(reloaded.enableLiquidGlass, false);
      },
    );

    test(
      'Monet color remains active when Liquid Glass is enabled',
      () async {
        final provider = SettingsProvider();
        await Future.delayed(const Duration(milliseconds: 50));

        await provider.setEnableMonetColor(true);
        expect(provider.enableMonetColor, true);
        expect(provider.isMonetColorActive, true);

        await provider.setEnableLiquidGlass(true);
        expect(provider.enableMonetColor, true);
        expect(provider.isMonetColorActive, true);
      },
    );

    test(
      'AppTheme.buildTheme decouples Liquid Glass from colorScheme and scaffoldBackgroundColor',
      () {
        final normalTheme = AppTheme.buildTheme(
          brightness: Brightness.light,
          seedColor: Colors.deepOrange,
          enableLiquidGlass: false,
        );
        final glassTheme = AppTheme.buildTheme(
          brightness: Brightness.light,
          seedColor: Colors.deepOrange,
          enableLiquidGlass: true,
        );

        expect(glassTheme.colorScheme.primary, normalTheme.colorScheme.primary);
        expect(glassTheme.colorScheme.surface, normalTheme.colorScheme.surface);
        expect(
          glassTheme.scaffoldBackgroundColor,
          normalTheme.scaffoldBackgroundColor,
        );
        expect(glassTheme.extension<LiquidGlassThemeExtension>()!.enabled, true);

        final customDynamic = ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        );
        final dynamicNormal = AppTheme.buildTheme(
          brightness: Brightness.dark,
          seedColor: Colors.deepOrange,
          enableLiquidGlass: false,
          dynamicScheme: customDynamic,
        );
        final dynamicGlass = AppTheme.buildTheme(
          brightness: Brightness.dark,
          seedColor: Colors.deepOrange,
          enableLiquidGlass: true,
          dynamicScheme: customDynamic,
        );

        expect(
          dynamicGlass.colorScheme.primary,
          dynamicNormal.colorScheme.primary,
        );
        expect(
          dynamicGlass.scaffoldBackgroundColor,
          dynamicNormal.scaffoldBackgroundColor,
        );
      },
    );

    testWidgets(
      'Android AppearanceSettingsPage keeps Monet & Theme Color enabled when Liquid Glass is active and gates Discover Order behind Legacy UI',
      (WidgetTester tester) async {
        final SettingsProvider settingsProvider = _MobileTestSettingsProvider();
        await tester.runAsync(
          () => Future.delayed(const Duration(milliseconds: 50)),
        );
        final libraryProvider = LibraryProvider();
        final discoverProvider = DiscoverProvider();

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<SettingsProvider>.value(
                value: settingsProvider,
              ),
              ChangeNotifierProvider.value(value: libraryProvider),
              ChangeNotifierProvider.value(value: discoverProvider),
            ],
            child: Consumer<SettingsProvider>(
              builder: (context, sp, _) => MaterialApp(
                theme: AppTheme.buildTheme(
                  brightness: Brightness.light,
                  seedColor: sp.seedColor,
                  enableLiquidGlass: sp.enableLiquidGlass,
                  enableLiquidGlassLowPower: sp.enableLiquidGlassLowPower,
                ),
                localizationsDelegates: const [
                  S.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [Locale('en'), Locale('zh')],
                locale: const Locale('zh'),
                home: const AppearanceSettingsPage(isAndroidOverride: true),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Discover order is hidden in modern Music Player mode (default)
        expect(find.text('发现页面排序与显示'), findsNothing);

        // Enabling Legacy UI reveals Discover order
        final legacyTile = find.widgetWithText(SwitchListTile, '旧版 UI');
        expect(legacyTile, findsOneWidget);
        expect(find.text('使用1.0.0及以前版本的旧UI'), findsOneWidget);
        await tester.tap(legacyTile);
        await tester.pumpAndSettle();

        // Monet switch is enabled (near top)
        final monetTileFinder = find.widgetWithText(SwitchListTile, '莫奈取色');
        expect(monetTileFinder, findsOneWidget);
        expect(
          tester.widget<SwitchListTile>(monetTileFinder).onChanged,
          isNotNull,
        );

        // Scroll down to verify Discover Order becomes visible under Legacy UI
        await tester.scrollUntilVisible(
          find.text('发现页面排序与显示'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('发现页面排序与显示'), findsOneWidget);

        // Scroll back to top, then scroll to Liquid Glass and enable it
        await tester.drag(find.byType(ListView), const Offset(0, 800));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('液态玻璃'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        final glassTileFinder = find.widgetWithText(SwitchListTile, '液态玻璃');
        expect(glassTileFinder, findsOneWidget);
        expect(find.text('使用iOS26液态玻璃设计语言重构UI'), findsOneWidget);
        expect(find.text('液态玻璃效果档位'), findsNothing);
        await tester.tap(glassTileFinder);
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('液态玻璃效果档位'),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('液态玻璃效果档位'), findsOneWidget);
        expect(find.text('调整玻璃毛玻璃衬底、折射强度与功耗表现'), findsOneWidget);
        expect(find.text('均衡（默认）'), findsOneWidget);

        await tester.ensureVisible(
          find.byType(LiquidGlassDropdown<LiquidGlassQuality>),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(LiquidGlassDropdown<LiquidGlassQuality>));
        await tester.pumpAndSettle();
        expect(find.text('省电'), findsOneWidget);
        expect(find.text('高画质'), findsOneWidget);
        await tester.tap(find.text('省电'));
        await tester.pumpAndSettle();
        expect(settingsProvider.liquidGlassQuality, LiquidGlassQuality.lowPower);

        // Scroll back to top: Monet switch and Theme Color remain enabled
        await tester.drag(find.byType(ListView), const Offset(0, 800));
        await tester.pumpAndSettle();
        final monetLiquidTile = find.widgetWithText(ListTile, '莫奈取色');
        expect(monetLiquidTile, findsOneWidget);
        final monetSwitch = tester.widget<LiquidGlassSwitch>(
          find.descendant(
            of: monetLiquidTile,
            matching: find.byType(LiquidGlassSwitch),
          ),
        );
        expect(monetSwitch.onChanged, isNotNull);

        await tester.scrollUntilVisible(
          find.text('主题颜色'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        final colorTile = tester.widget<ListTile>(
          find.widgetWithText(ListTile, '主题颜色'),
        );
        expect(colorTile.enabled, true);
      },
    );

    testWidgets(
      'Desktop Fluent AppearanceSettingsPage hides Liquid Glass option',
      (WidgetTester tester) async {
        final settingsProvider = SettingsProvider();
        await tester.runAsync(
          () => Future.delayed(const Duration(milliseconds: 50)),
        );
        final libraryProvider = LibraryProvider();
        final discoverProvider = DiscoverProvider();

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: settingsProvider),
              ChangeNotifierProvider.value(value: libraryProvider),
              ChangeNotifierProvider.value(value: discoverProvider),
            ],
            child: MaterialApp(
              localizationsDelegates: const [
                S.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('en'), Locale('zh')],
              locale: const Locale('zh'),
              theme: AppTheme.buildDesktopFluentTheme(
                brightness: Brightness.light,
                seedColor: Colors.deepPurple,
              ),
              home: const AppearanceSettingsPage(isAndroidOverride: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('液态玻璃'), findsNothing);
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(find.text('液态玻璃'), findsNothing);
      },
    );

    testWidgets(
      'MobileLayout switches from docked NavigationBar to liquid_glass_easy LiquidGlassTabBar',
      (WidgetTester tester) async {
        final playerProvider = PlayerProvider();

        Widget buildLayout(bool liquidGlass) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: playerProvider),
            ],
            child: MaterialApp(
              localizationsDelegates: const [S.delegate],
              locale: const Locale('zh'),
              theme: AppTheme.buildTheme(
                brightness: Brightness.light,
                seedColor: Colors.deepPurple,
                enableLiquidGlass: liquidGlass,
              ),
              home: MobileLayout(
                selectedIndex: 0,
                pages: const [
                  Center(child: Text('P0')),
                  Center(child: Text('P1')),
                  Center(child: Text('P2')),
                ],
                onItemTapped: (_) {},
              ),
            ),
          );
        }

        await tester.pumpWidget(buildLayout(false));
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(lge.LiquidGlassTabBar), findsNothing);

        await tester.pumpWidget(buildLayout(true));
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(lge.LiquidGlassTabBar), findsOneWidget);
      },
    );

    testWidgets(
      'LiquidGlass applies to Library category cards, grid surfaces, and sheets without changing theme background',
      (WidgetTester tester) async {
        final libraryProvider = LibraryProvider();
        final authProvider = AuthProvider();

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: libraryProvider),
              ChangeNotifierProvider.value(value: authProvider),
            ],
            child: MaterialApp(
              localizationsDelegates: const [
                S.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('en'), Locale('zh')],
              locale: const Locale('zh'),
              theme: AppTheme.buildTheme(
                brightness: Brightness.light,
                seedColor: Colors.green,
                enableLiquidGlass: true,
              ),
              home: Scaffold(
                body: ListView(
                  children: const [
                    PlaylistCategoryWidget(
                      type: PlaylistCategoryType.favorites,
                      title: '我的收藏',
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: 220,
                        height: 220,
                        child: LiveRoomCard(
                          room: LiveRoom(
                            roomId: 901,
                            uid: 42,
                            uname: 'Tester',
                            face: '',
                            title: 'Glass Live Room',
                            cover: '',
                          ),
                        ),
                      ),
                    ),
                    LiquidGlassSurface(
                      child: SizedBox(height: 40, child: Text('Card Item')),
                    ),
                    LiquidGlassSheetSurface(
                      child: SizedBox(height: 40, child: Text('Sheet Body')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LiquidGlassSurface), findsNWidgets(3));
        expect(find.byType(LiquidGlassSheetSurface), findsOneWidget);
        expect(find.byType(lge.LiquidGlassLite), findsAtLeastNWidgets(3));
        expect(find.byType(lge.LiquidGlassLens), findsWidgets);
      },
    );

    testWidgets(
      'SettingsFragmentScaffold preserves Scaffold background and SettingsGroup uses LiquidGlassSurface',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.buildTheme(
              brightness: Brightness.light,
              seedColor: Colors.purple,
              enableLiquidGlass: true,
            ),
            home: SettingsFragmentScaffold(
              title: 'Appearance',
              body: ListView(
                children: const [
                  SettingsGroup(
                    title: 'Global',
                    children: [ListTile(title: Text('Option'))],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SettingsGroup), findsOneWidget);
        expect(find.byType(LiquidGlassSurface), findsOneWidget);
      },
    );

    testWidgets(
      'LiquidGlassSheetSurface hugs content height cleanly without stretching full-screen',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('zh')],
            locale: const Locale('zh'),
            theme: AppTheme.buildTheme(
              brightness: Brightness.light,
              seedColor: Colors.blue,
              enableLiquidGlass: true,
            ),
            home: const Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: LiquidGlassSheetSurface(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Compact Sheet Content'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final sheetSize = tester.getSize(find.byType(LiquidGlassSheetSurface));
        final screenSize = tester.getSize(find.byType(Scaffold));
        expect(sheetSize.height, lessThan(screenSize.height * 0.75));
      },
    );

    testWidgets(
      'MusicPlayerDiscoverPage inner BiliChannels TabBarView disables horizontal swipe',
      (WidgetTester tester) async {
        final playerProvider = PlayerProvider();
        final authProvider = AuthProvider();
        final discoverProvider = DiscoverProvider();
        final settingsProvider = _MobileTestSettingsProvider();
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: playerProvider),
              ChangeNotifierProvider.value(value: authProvider),
              ChangeNotifierProvider.value(value: discoverProvider),
              ChangeNotifierProvider.value(value: settingsProvider),
            ],
            child: MaterialApp(
              localizationsDelegates: const [
                S.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('en'), Locale('zh')],
              locale: const Locale('zh'),
              home: Scaffold(
                body: MusicPlayerDiscoverPage(
                  onSongSelected: (_) {},
                  externalSection: MusicDiscoverSection.biliFeed,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final tabBarViews = tester
            .widgetList<TabBarView>(find.byType(TabBarView))
            .toList();
        expect(tabBarViews.length, 2);
        expect(tabBarViews[1].physics, isA<NeverScrollableScrollPhysics>());
      },
    );

    testWidgets(
      'VideoDetailInfo places Open/Fav/Download/Play in bottom-right slot with Liquid Glass on 360px phone and wide layouts',
      (WidgetTester tester) async {
        final sampleData = <String, dynamic>{
          'title': 'Test Track Title',
          'desc': 'Intro text',
          'pic': '',
          'bvid': 'BV1W3CGziEyk',
          'cid': 1001,
          'pubdate': 1765100000,
          'stat': {'view': 1388000, 'danmaku': 2895},
          'owner': {'name': 'Tester', 'mid': 42},
          'req_user': {'favorite': 0},
        };

        Widget buildDetail(bool showPlay) {
          return MaterialApp(
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('zh')],
            locale: const Locale('zh'),
            theme: AppTheme.buildTheme(
              brightness: Brightness.light,
              seedColor: Colors.blue,
              enableLiquidGlass: true,
            ),
            home: Scaffold(
              body: SizedBox(
                width: 360,
                child: VideoDetailInfo(
                  data: sampleData,
                  showPlayButton: showPlay,
                  onPlay: () {},
                  onFav: () {},
                  onOpenBilibili: () {},
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(buildDetail(true));
        await tester.pump();

        expect(find.byType(LiquidGlassIconButton), findsNWidgets(4));
        expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
        expect(find.byIcon(Icons.open_in_new), findsOneWidget);
        expect(find.byIcon(Icons.star_border), findsOneWidget);
        expect(find.byIcon(Icons.download), findsOneWidget);

        // Verify stats sit above the action row (no conflict/truncation),
        // and action buttons are right-aligned on a dedicated row below.
        final detailRect = tester.getRect(find.byType(VideoDetailInfo));
        final statsRect = tester.getRect(find.text('BV1W3CGziEyk'));
        final openRect = tester.getRect(find.byIcon(Icons.open_in_new));
        final playRect = tester.getRect(find.byIcon(Icons.play_arrow_rounded));
        expect(openRect.top, greaterThan(statsRect.bottom));
        expect((openRect.center.dy - playRect.center.dy).abs(), lessThan(4));
        expect(detailRect.right - playRect.right, lessThan(36));

        // Also when showPlayButton is false (3 buttons remain in bottom slot)
        await tester.pumpWidget(buildDetail(false));
        await tester.pump();
        expect(find.byType(LiquidGlassIconButton), findsNWidgets(3));
        expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
      },
    );

    testWidgets(
      'LiquidGlassSwitch keeps compact track width without extra right padding',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Align(
                alignment: Alignment.centerRight,
                child: LiquidGlassSwitch(value: true, onChanged: (_) {}),
              ),
            ),
          ),
        );
        await tester.pump();

        final size = tester.getSize(find.byType(LiquidGlassSwitch));
        expect(size.width, lessThanOrEqualTo(68.0));
      },
    );

    testWidgets(
      'LiquidGlassDropdown and LiquidGlassPopupMenuButton open LiquidGlassContainer panels',
      (WidgetTester tester) async {
        int dropdownVal = 1;
        String? popupSelected;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.buildTheme(
              brightness: Brightness.light,
              seedColor: Colors.teal,
              enableLiquidGlass: true,
            ),
            home: Scaffold(
              body: Column(
                children: [
                  LiquidGlassDropdown<int>(
                    value: dropdownVal,
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Item 1')),
                      DropdownMenuItem(value: 2, child: Text('Item 2')),
                    ],
                    onChanged: (v) {
                      if (v != null) dropdownVal = v;
                    },
                  ),
                  LiquidGlassPopupMenuButton<String>(
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'a', child: Text('Alpha')),
                      PopupMenuItem(value: 'b', child: Text('Beta')),
                    ],
                    onSelected: (v) => popupSelected = v,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(LiquidGlassDropdown<int>));
        await tester.pumpAndSettle();
        expect(find.text('Item 2'), findsOneWidget);
        expect(find.byType(LiquidGlassContainer), findsWidgets);
        await tester.tap(find.text('Item 2'));
        await tester.pumpAndSettle();
        expect(dropdownVal, 2);

        await tester.tap(find.byType(LiquidGlassPopupMenuButton<String>));
        await tester.pumpAndSettle();
        expect(find.text('Beta'), findsOneWidget);
        await tester.tap(find.text('Beta'));
        await tester.pumpAndSettle();
        expect(popupSelected, 'b');
      },
    );

    testWidgets(
      'LiquidGlass 3-tier quality configures shader/engine blur, dispersion, frosted backing, and legacy migration',
      (WidgetTester tester) async {
        SettingsProvider.debugIsIosOverride = true;
        addTearDown(() {
          SettingsProvider.debugIsIosOverride = null;
          lge.LiquidGlassConfiguration.blurMethod =
              lge.LiquidGlassBlurMethod.engine;
          lge.LiquidGlassConfiguration.batchBlurMethod =
              lge.LiquidGlassBlurMethod.engine;
          lge.LiquidGlassConfiguration.batchMode =
              lge.LiquidGlassBatchMode.separatePass;
          lge.LiquidGlassConfiguration.dispersionOverride = null;
          lge.LiquidGlassConfiguration.shaderBlurDispersion = false;
          lge.LiquidGlassConfiguration.batchShaderBlurDispersion = false;
          lge.LiquidGlassConfiguration.rimLiftOnDark = true;
        });

        // Legacy boolean preference migrates to lowPower tier.
        SharedPreferences.setMockInitialValues({
          'enable_liquid_glass_low_power': true,
        });
        final migrated = SettingsProvider();
        await tester.runAsync(
          () => Future.delayed(const Duration(milliseconds: 50)),
        );
        expect(migrated.liquidGlassQuality, LiquidGlassQuality.lowPower);
        expect(migrated.enableLiquidGlassLowPower, true);

        // Fresh settings default to balanced tier (power-optimized, zero dispersion).
        SharedPreferences.setMockInitialValues({});
        final sp = SettingsProvider();
        await tester.runAsync(
          () => Future.delayed(const Duration(milliseconds: 50)),
        );
        expect(sp.enableLiquidGlass, true);
        expect(sp.liquidGlassQuality, LiquidGlassQuality.balanced);
        expect(sp.enableLiquidGlassLowPower, false);
        expect(
          lge.LiquidGlassConfiguration.blurMethod,
          lge.LiquidGlassBlurMethod.shader,
        );
        expect(
          lge.LiquidGlassConfiguration.batchMode,
          lge.LiquidGlassBatchMode.singlePass,
        );
        expect(lge.LiquidGlassConfiguration.dispersionOverride, 0.0);

        // Verify frosted backing opacity in balanced tier (light & dark).
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.buildTheme(
              brightness: Brightness.light,
              seedColor: Colors.indigo,
              enableLiquidGlass: true,
              liquidGlassQuality: LiquidGlassQuality.balanced,
            ),
            home: const Scaffold(
              body: Column(
                children: [
                  LiquidGlassSurface(
                    useRealLens: true,
                    child: Text('Balanced Surface'),
                  ),
                  LiquidGlassContainer(child: Text('Balanced Orb')),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final balancedLens = tester.widget<lge.LiquidGlassLens>(
          find.byType(lge.LiquidGlassLens).first,
        );
        expect(balancedLens.style.dispersion, 0.0);
        expect(balancedLens.style.liteGlass, false);
        expect(balancedLens.style.color.a, greaterThanOrEqualTo(0.65));

        // Low power tier enables liteGlass and caps blur <= 1.5.
        await tester.runAsync(
          () => sp.setLiquidGlassQuality(LiquidGlassQuality.lowPower),
        );
        expect(sp.enableLiquidGlassLowPower, true);
        expect(lge.LiquidGlassConfiguration.rimLiftOnDark, false);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.buildTheme(
              brightness: Brightness.dark,
              seedColor: Colors.indigo,
              enableLiquidGlass: true,
              liquidGlassQuality: LiquidGlassQuality.lowPower,
            ),
            home: const Scaffold(
              body: Column(
                children: [
                  LiquidGlassSurface(
                    useRealLens: true,
                    child: Text('Low Surface'),
                  ),
                  LiquidGlassContainer(child: Text('Low Orb')),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final lowLens = tester.widget<lge.LiquidGlassLens>(
          find.byType(lge.LiquidGlassLens).first,
        );
        expect(lowLens.style.liteGlass, true);
        expect(lowLens.style.dispersion, 0.0);
        expect(lowLens.style.blur, lessThanOrEqualTo(1.5));
        expect(lowLens.style.color.a, greaterThanOrEqualTo(0.65));

        // High quality tier enables full engine blur, separatePass, dispersion, and real lens surface.
        await tester.runAsync(
          () => sp.setLiquidGlassQuality(LiquidGlassQuality.high),
        );
        expect(
          lge.LiquidGlassConfiguration.blurMethod,
          lge.LiquidGlassBlurMethod.engine,
        );
        expect(
          lge.LiquidGlassConfiguration.batchMode,
          lge.LiquidGlassBatchMode.separatePass,
        );
        expect(lge.LiquidGlassConfiguration.dispersionOverride, isNull);
        expect(lge.LiquidGlassConfiguration.shaderBlurDispersion, true);
        expect(lge.LiquidGlassConfiguration.batchShaderBlurDispersion, true);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.buildTheme(
              brightness: Brightness.dark,
              seedColor: Colors.indigo,
              enableLiquidGlass: true,
              liquidGlassQuality: LiquidGlassQuality.high,
            ),
            home: const Scaffold(
              body: Column(
                children: [
                  LiquidGlassSurface(
                    useRealLens: true,
                    child: Text('High Surface'),
                  ),
                  LiquidGlassContainer(child: Text('High Orb')),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final highLenses = tester
            .widgetList<lge.LiquidGlassLens>(find.byType(lge.LiquidGlassLens))
            .toList();
        expect(highLenses.length, 2);
        expect(highLenses.last.style.dispersion, greaterThan(0.0));
        expect(highLenses.last.style.liteGlass, false);
      },
    );

    testWidgets(
      'MusicPlayerDiscoverPage under Liquid Glass renders independent tab capsules and circular search orb',
      (WidgetTester tester) async {
        final playerProvider = PlayerProvider();
        final authProvider = AuthProvider();
        final discoverProvider = DiscoverProvider();
        final settingsProvider = _MobileTestSettingsProvider();
        await settingsProvider.setEnableLiquidGlass(true);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: playerProvider),
              ChangeNotifierProvider.value(value: authProvider),
              ChangeNotifierProvider.value(value: discoverProvider),
              ChangeNotifierProvider.value(value: settingsProvider),
            ],
            child: MaterialApp(
              localizationsDelegates: const [
                S.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('en'), Locale('zh')],
              locale: const Locale('zh'),
              theme: AppTheme.buildTheme(
                brightness: Brightness.light,
                seedColor: Colors.deepPurple,
                enableLiquidGlass: true,
              ),
              home: Scaffold(
                body: MusicPlayerDiscoverPage(onSongSelected: (_) {}),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(LiquidGlassPill), findsNWidgets(5));
        expect(find.byType(LiquidGlassIconButton), findsOneWidget);
        expect(find.byIcon(Icons.search_rounded), findsOneWidget);
        // No outer combined LiquidGlassContainer wrapping the tab pills.
        expect(
          find.ancestor(
            of: find.byType(LiquidGlassPill).first,
            matching: find.byType(LiquidGlassContainer),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'MobileLayout collapses Liquid Glass bottom bar into left orb on scroll down and coordinates MiniPlayer',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final playerProvider = PlayerProvider();
        final sampleSong = Song(
          bvid: 'BV1collapse',
          cid: 1,
          title: 'Collapse Test Track',
          artist: 'Tester',
          coverUrl: '',
          lyrics: '',
          colorValue: 0,
        );
        // Inject an active song by calling setPlaylistAndPlay is async with DB;
        // verify collapse/expand layout directly with MiniPlayer & tab bar first.
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: playerProvider),
            ],
            child: MaterialApp(
              localizationsDelegates: const [S.delegate],
              locale: const Locale('zh'),
              theme: AppTheme.buildTheme(
                brightness: Brightness.light,
                seedColor: Colors.deepPurple,
                enableLiquidGlass: true,
                liquidGlassQuality: LiquidGlassQuality.balanced,
              ),
              home: MobileLayout(
                selectedIndex: 0,
                pages: [
                  ListView.builder(
                    itemCount: 40,
                    itemBuilder: (_, i) => ListTile(title: Text('Row $i')),
                  ),
                  const Center(child: Text('P1')),
                  const Center(child: Text('P2')),
                ],
                onItemTapped: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(lge.LiquidGlassTabBar), findsOneWidget);

        // Scroll down to trigger collapse into circular orb.
        await tester.drag(find.byType(ListView), const Offset(0, -180));
        await tester.pumpAndSettle();

        expect(find.byType(lge.LiquidGlassTabBar), findsNothing);
        final orbFinder = find.byIcon(Icons.explore);
        expect(orbFinder, findsOneWidget);
        final orbRect = tester.getRect(orbFinder);
        expect(orbRect.left, lessThan(80));

        // Tap collapsed orb to expand back to full tab bar.
        await tester.tap(orbFinder);
        await tester.pumpAndSettle();
        expect(find.byType(lge.LiquidGlassTabBar), findsOneWidget);

        // Verify compact MiniPlayer renders cleanly at narrow width beside orb.
        await tester.pumpWidget(
          MultiProvider(
            providers: [ChangeNotifierProvider.value(value: playerProvider)],
            child: MaterialApp(
              localizationsDelegates: const [S.delegate],
              locale: const Locale('zh'),
              theme: AppTheme.buildTheme(
                brightness: Brightness.light,
                seedColor: Colors.deepPurple,
                enableLiquidGlass: true,
              ),
              home: Scaffold(
                body: SizedBox(
                  width: 270,
                  child: MiniPlayer(
                    song: sampleSong,
                    isPlaying: true,
                    compact: true,
                    externalMargin: true,
                    onTap: () {},
                    onPlayPause: () {},
                    onNext: () {},
                    onPrevious: () {},
                    onClose: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Collapse Test Track'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'MobileLayout MD3 NavigationBar collapses into left circle on scroll down and expands on tap',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final playerProvider = PlayerProvider();

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 44, bottom: 24),
            ),
            child: MultiProvider(
              providers: [ChangeNotifierProvider.value(value: playerProvider)],
              child: MaterialApp(
                localizationsDelegates: const [S.delegate],
                locale: const Locale('zh'),
                theme: AppTheme.buildTheme(
                  brightness: Brightness.light,
                  seedColor: Colors.deepPurple,
                  enableLiquidGlass: false,
                ),
                home: MobileLayout(
                  selectedIndex: 0,
                  pages: [
                    ListView.builder(
                      itemCount: 40,
                      itemBuilder: (_, i) => ListTile(title: Text('MD3 Row $i')),
                    ),
                    const Center(child: Text('P1')),
                    const Center(child: Text('P2')),
                  ],
                  onItemTapped: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(tester.getSize(find.byType(NavigationBar)).height, closeTo(104.0, 0.5));

        await tester.drag(find.byType(ListView), const Offset(0, -180));
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsNothing);
        final orbFinder = find.byIcon(Icons.explore);
        expect(orbFinder, findsOneWidget);
        expect(tester.getRect(orbFinder).left, lessThan(80));

        await tester.tap(orbFinder);
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsOneWidget);
      },
    );

    testWidgets(
      'Song.detectChargingFlag detects charging exclusive videos and SongListItem shows badge',
      (WidgetTester tester) async {
        expect(
          Song.detectChargingFlag({
            'badges': [
              {'text': '充电专属'},
            ],
          }),
          isTrue,
        );
        expect(Song.detectChargingFlag({'is_charging_arc': true}), isTrue);
        expect(Song.detectChargingFlag({'is_upower_exclusive': true}), isTrue);
        expect(
          Song.detectChargingFlag({
            'rights': {'arc_pay': 1},
          }),
          isTrue,
        );
        expect(Song.detectChargingFlag({'title': 'Normal Video'}), isFalse);

        final chargingSong = Song(
          bvid: 'BV1charge',
          cid: 1,
          title: 'Charging Track',
          artist: 'Uploader',
          coverUrl: '',
          lyrics: '',
          colorValue: 0,
          isCharging: true,
        );

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: PlayerProvider()),
              ChangeNotifierProvider.value(value: _MobileTestSettingsProvider()),
            ],
            child: MaterialApp(
              localizationsDelegates: const [S.delegate],
              locale: const Locale('zh'),
              home: Scaffold(
                body: SongListItem(
                  song: chargingSong,
                  contextList: [chargingSong],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('充电专属'), findsOneWidget);
      },
    );

    test(
      'PlaybackValidatorService classifies charging, region-locked, and deleted resources distinctly',
      () {
        expect(
          PlaybackValidatorService.classifyError(87007, '充电专属视频'),
          PlaybackInvalidCategory.charging,
        );
        expect(
          PlaybackValidatorService.classifyError(-10403, '仅限中国大陆地区播放'),
          PlaybackInvalidCategory.regionLocked,
        );
        expect(
          PlaybackValidatorService.classifyError(-688, ''),
          PlaybackInvalidCategory.regionLocked,
        );
        expect(
          PlaybackValidatorService.classifyError(-404, '啥都木有'),
          PlaybackInvalidCategory.deleted,
        );

        const chargingRes = PlaybackValidationResult(
          PlaybackValidationStatus.invalid,
          category: PlaybackInvalidCategory.charging,
        );
        const regionRes = PlaybackValidationResult(
          PlaybackValidationStatus.invalid,
          category: PlaybackInvalidCategory.regionLocked,
        );
        const deletedRes = PlaybackValidationResult(
          PlaybackValidationStatus.invalid,
          category: PlaybackInvalidCategory.deleted,
        );

        expect(chargingRes.shouldRemoveFromQueue, isFalse);
        expect(regionRes.shouldRemoveFromQueue, isFalse);
        expect(deletedRes.shouldRemoveFromQueue, isTrue);
        expect(chargingRes.describeForUser('A'), contains('充电'));
        expect(regionRes.describeForUser('B'), contains('地区'));
        expect(deletedRes.describeForUser('C'), contains('删除'));
      },
    );
  });
}
