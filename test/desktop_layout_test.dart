import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/layouts/desktop/desktop_player_bar.dart';
import 'package:utopia_music/layouts/desktop/desktop_playlist_drawer.dart';
import 'package:utopia_music/layouts/desktop/desktop_sidebar.dart';
import 'package:utopia_music/layouts/desktop/desktop_top_bar.dart';
import 'package:utopia_music/layouts/desktop/fluent_title_bar.dart';
import 'package:utopia_music/layouts/desktop_layout.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/pages/main/settings/fragments/appearance_settings_page.dart';
import 'package:utopia_music/pages/main/settings/fragments/search_settings_page.dart';
import 'package:utopia_music/pages/main/settings/settings_page.dart';
import 'package:utopia_music/pages/search/search_page.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';
import 'package:utopia_music/widgets/player/mini_player.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/providers/sponsor_block_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall methodCall) async => '.',
        );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Fluent DesktopLayout renders Argus title bar, top/side nav, refresh button, player bar, and queue drawer',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final playerProvider = PlayerProvider();
      final discoverProvider = DiscoverProvider();
      final libraryProvider = LibraryProvider();
      final authProvider = AuthProvider();
      final settingsProvider = SettingsProvider();
      final sbProvider = SponsorBlockProvider();

      final song = Song(
        bvid: 'BV1xx411c7mD',
        cid: 123,
        title: 'Desktop Test Track',
        artist: 'Desktop Artist',
        coverUrl: '',
        lyrics: '',
        colorValue: 0,
      );

      bool refreshed = false;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: playerProvider),
            ChangeNotifierProvider.value(value: discoverProvider),
            ChangeNotifierProvider.value(value: libraryProvider),
            ChangeNotifierProvider.value(value: authProvider),
            ChangeNotifierProvider.value(value: settingsProvider),
            ChangeNotifierProvider.value(value: sbProvider),
          ],
          child: MaterialApp(
            theme: AppTheme.buildDesktopFluentTheme(
              brightness: Brightness.dark,
              seedColor: Colors.deepPurple,
            ),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('zh')],
            locale: const Locale('zh'),
            home: DesktopLayout(
              selectedIndex: 0,
              pages: const [
                Center(child: Text('Discover Content')),
                Center(child: Text('Library Content')),
                Center(child: Text('Settings Content')),
              ],
              onItemTapped: (_) {},
              activeDiscoverCategory: DiscoverCategoryType.recommend,
              onSelectDiscoverCategory: (_) {},
              onRefresh: () async {
                refreshed = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FluentTitleBar), findsOneWidget);
      expect(find.byType(DesktopTopBar), findsOneWidget);
      expect(find.byType(DesktopSidebar), findsOneWidget);
      expect(find.byType(DesktopPlayerBar), findsNothing);
      expect(find.byType(DesktopPlaylistDrawer), findsNothing);

      // Tap explicit desktop Refresh button
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pumpAndSettle();
      expect(refreshed, isTrue);

      // Switch navigation layout from top to side
      await settingsProvider.setDesktopNavPosition(DesktopNavPosition.side);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.menu), findsOneWidget);

      // Open desktop inline Search and verify Fluent SearchPage stays inside DesktopLayout without mobile MiniPlayer
      await tester.tap(find.text('搜索...'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchPage), findsOneWidget);
      expect(find.byType(FluentTitleBar), findsOneWidget);
      expect(find.byType(FluentSegmentedControl<int>), findsOneWidget);
      expect(find.byType(MiniPlayer), findsNothing);

      // Close inline Search via Fluent back icon button
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(SearchPage), findsNothing);

      // Build DesktopPlayerBar + DesktopPlaylistDrawer directly and verify queue & desktop lyrics toggle
      bool drawerOpen = false;
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: playerProvider),
            ChangeNotifierProvider.value(value: discoverProvider),
            ChangeNotifierProvider.value(value: libraryProvider),
            ChangeNotifierProvider.value(value: authProvider),
            ChangeNotifierProvider.value(value: settingsProvider),
            ChangeNotifierProvider.value(value: sbProvider),
          ],
          child: MaterialApp(
            theme: AppTheme.buildDesktopFluentTheme(
              brightness: Brightness.dark,
              seedColor: Colors.deepPurple,
            ),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('zh')],
            locale: const Locale('zh'),
            home: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  body: Stack(
                    children: [
                      const Center(child: Text('Workspace')),
                      if (drawerOpen)
                        Positioned(
                          top: 0,
                          bottom: 0,
                          right: 0,
                          child: DesktopPlaylistDrawer(
                            onClose: () => setState(() => drawerOpen = false),
                          ),
                        ),
                    ],
                  ),
                  bottomNavigationBar: DesktopPlayerBar(
                    song: song,
                    isQueueOpen: drawerOpen,
                    onToggleQueue: () =>
                        setState(() => drawerOpen = !drawerOpen),
                    onExpandPlayer: () {},
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DesktopPlayerBar), findsOneWidget);
      expect(find.byType(DesktopPlaylistDrawer), findsNothing);

      // Toggle Desktop Lyrics button on player bar
      expect(settingsProvider.desktopLyricsEnabled, isFalse);
      await tester.tap(find.byIcon(Icons.subtitles_outlined));
      await tester.pumpAndSettle();
      expect(settingsProvider.desktopLyricsEnabled, isTrue);

      await tester.tap(find.byIcon(Icons.queue_music_rounded).last);
      await tester.pumpAndSettle();
      expect(find.byType(DesktopPlaylistDrawer), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'SettingsPage adapts to Argus Fluent two-pane layout on desktop and classic list on mobile',
    (WidgetTester tester) async {
      final authProvider = AuthProvider();
      final settingsProvider = SettingsProvider();
      final discoverProvider = DiscoverProvider();
      final libraryProvider = LibraryProvider();
      final playerProvider = PlayerProvider();

      Widget wrapSettings({required bool desktop}) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: authProvider),
            ChangeNotifierProvider.value(value: settingsProvider),
            ChangeNotifierProvider.value(value: discoverProvider),
            ChangeNotifierProvider.value(value: libraryProvider),
            ChangeNotifierProvider.value(value: playerProvider),
          ],
          child: MaterialApp(
            theme: desktop
                ? AppTheme.buildDesktopFluentTheme(
                    brightness: Brightness.dark,
                    seedColor: Colors.deepPurple,
                  )
                : AppTheme.buildTheme(
                    brightness: Brightness.dark,
                    seedColor: Colors.deepPurple,
                    enableLiquidGlass: false,
                  ),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('zh')],
            locale: const Locale('zh'),
            home: const SettingsPage(),
          ),
        );
      }

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrapSettings(desktop: true));
      await tester.pumpAndSettle();

      expect(find.byType(AppearanceSettingsPage), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      expect(find.byType(SearchSettingsPage), findsOneWidget);
      expect(find.byType(AppearanceSettingsPage), findsNothing);
      expect(find.byType(AppBar), findsNothing);

      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpWidget(wrapSettings(desktop: false));
      await tester.pumpAndSettle();

      expect(find.byType(SearchSettingsPage), findsNothing);
      expect(find.byType(AppearanceSettingsPage), findsNothing);
    },
  );
}
