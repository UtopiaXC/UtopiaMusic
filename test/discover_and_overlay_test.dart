import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/pages/main/discover/music_player_discover_page.dart';
import 'package:utopia_music/pages/main/library/library_page.dart';
import 'package:utopia_music/pages/main/settings/fragments/appearance_settings_page.dart';
import 'package:utopia_music/pages/search/search_overlay.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/utils/file_export_service.dart';
import 'package:utopia_music/utils/scroll_collapse_tracker.dart';
import 'package:utopia_music/widgets/song_list/song_list.dart';

class _FakeBuildContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

FixedScrollMetrics _metrics(double pixels) => FixedScrollMetrics(
  minScrollExtent: 0.0,
  maxScrollExtent: 1200.0,
  pixels: pixels,
  viewportDimension: 600.0,
  axisDirection: AxisDirection.down,
  devicePixelRatio: 1.0,
);

ScrollUpdateNotification _dragUpdate(double pixels, double delta) {
  return ScrollUpdateNotification(
    metrics: _metrics(pixels),
    context: _FakeBuildContext(),
    scrollDelta: delta,
    dragDetails: DragUpdateDetails(globalPosition: Offset.zero),
  );
}

ScrollEndNotification _scrollEnd(double pixels) {
  return ScrollEndNotification(
    metrics: _metrics(pixels),
    context: _FakeBuildContext(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const fileExportChannel = MethodChannel(
    'com.utopiaxc.utopia.music/file_export',
  );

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

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(fileExportChannel, null);
  });

  test(
    'ScrollCollapseTracker tracks drag pixel-by-pixel and snaps on release',
    () {
      final tracker = ScrollCollapseTracker(
        collapseDistance: 240.0,
        expandThreshold: 140.0,
        expandDistance: 200.0,
        topResetThreshold: 8.0,
      );

      // Dragging halfway tracks continuously to 0.5
      expect(
        tracker.handleNotification(_dragUpdate(120.0, 120.0)),
        ScrollCollapseAction.update,
      );
      expect(tracker.progress, closeTo(0.5, 0.001));

      // Releasing mid-way snaps to finish collapsing instead of stopping mid-air
      expect(
        tracker.handleNotification(_scrollEnd(120.0)),
        ScrollCollapseAction.snapToCollapsed,
      );
      tracker.setProgress(1.0);

      // Small accidental upward drag (80px < 140px threshold) must NOT expand
      expect(
        tracker.handleNotification(_dragUpdate(300.0, -80.0)),
        ScrollCollapseAction.none,
      );
      expect(tracker.progress, closeTo(1.0, 0.001));

      // Deliberate upward drag unlocks expansion (total 190px -> 50px overflow -> 0.75)
      expect(
        tracker.handleNotification(_dragUpdate(190.0, -110.0)),
        ScrollCollapseAction.update,
      );
      expect(tracker.progress, closeTo(0.75, 0.001));

      // Releasing after deliberate upward drag snaps to expand fully
      expect(
        tracker.handleNotification(_scrollEnd(190.0)),
        ScrollCollapseAction.snapToExpanded,
      );
      tracker.setProgress(0.0);

      // Reaching top resets immediately
      tracker.setProgress(0.6);
      expect(
        tracker.handleNotification(_dragUpdate(4.0, -10.0)),
        ScrollCollapseAction.snapToExpanded,
      );
      expect(tracker.progress, equals(0.0));
    },
  );

  test('FileExportService maps native saveFile responses cleanly', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(fileExportChannel, (call) async {
          expect(call.method, 'saveFile');
          final args = call.arguments as Map;
          expect(args['fileName'], 'test.log');
          return {'status': 'saved', 'path': '/tmp/test.log'};
        });

    final result = await FileExportService.saveLogFile(
      fileName: 'test.log',
      bytes: Uint8List.fromList([65, 66, 67]),
    );
    expect(result.isSaved, isTrue);
    expect(result.path, '/tmp/test.log');
  });

  testWidgets('AppearanceSettingsPage no longer shows discover sub-page scroll toggle', (
    tester,
  ) async {
    final settings = SettingsProvider();
    final library = LibraryProvider();
    final discover = DiscoverProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: library),
          ChangeNotifierProvider.value(value: discover),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(
            brightness: Brightness.light,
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
          home: const AppearanceSettingsPage(isAndroidOverride: false),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('发现页子页面支持滚动'), findsNothing);
  });

  testWidgets('Search overlay expands from origin and dismisses on cancel', (
    tester,
  ) async {
    final player = PlayerProvider();
    final settings = SettingsProvider();
    final auth = AuthProvider();
    final discover = DiscoverProvider();
    final library = LibraryProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: player),
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: discover),
          ChangeNotifierProvider.value(value: library),
        ],
        child: MaterialApp(
          theme: AppTheme.buildTheme(
            brightness: Brightness.light,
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
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => showSearchOverlay(
                    context,
                    onSongSelected: (_) {},
                    originContext: context,
                  ),
                  child: const Text('Open Search'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Open Search'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);

    await tester.tap(find.text('取消'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets(
    'Desktop MusicPlayerDiscoverPage renders inline Podcast sub-tabs with IndexedStack (no sliding TabBarView)',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final settings = SettingsProvider();
      final player = PlayerProvider();
      final auth = AuthProvider();
      final discover = DiscoverProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: player),
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: discover),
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
            home: Scaffold(
              body: MusicPlayerDiscoverPage(
                showHeader: false,
                externalSection: MusicDiscoverSection.podcasts,
                onSongSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TabBarView), findsNothing);
      expect(find.byType(IndexedStack), findsWidgets);
      expect(find.text('精选播客'), findsOneWidget);
      expect(find.text('故事电台'), findsOneWidget);
      expect(find.text('科技人文'), findsOneWidget);
      expect(find.text('ACG杂谈'), findsOneWidget);
    },
  );

  testWidgets(
    'Mobile MusicPlayerDiscoverPage shows floating sub-tab capsules for New Music',
    (tester) async {
      tester.view.physicalSize = const Size(420, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final settings = SettingsProvider();
      final player = PlayerProvider();
      final auth = AuthProvider();
      final discover = DiscoverProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: player),
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: discover),
          ],
          child: MaterialApp(
            theme: AppTheme.buildTheme(
              brightness: Brightness.light,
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
            home: Scaffold(
              body: MusicPlayerDiscoverPage(
                showHeader: true,
                externalSection: MusicDiscoverSection.newMusic,
                onSongSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('新歌首发'), findsOneWidget);
      expect(find.text('音乐分区'), findsOneWidget);
      expect(find.text('鬼畜分区'), findsOneWidget);

      // Sub-tab capsules live inside the tab's scrollable content header
      // (below the single-row top bar), not inside the floating top chrome.
      final double primaryTabY = tester.getCenter(find.text('新歌')).dy;
      final double subTabY = tester.getCenter(find.text('新歌首发')).dy;
      expect(subTabY, greaterThan(primaryTabY + 40.0));
      expect(
        find.ancestor(
          of: find.text('新歌首发'),
          matching: find.byType(TabBarView),
        ),
        findsWidgets,
      );
      expect(
        find.ancestor(
          of: find.text('新歌首发'),
          matching: find.byType(SongList),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Mobile LibraryPage uses floating collapsible header with download and more buttons',
    (tester) async {
      tester.view.physicalSize = const Size(420, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final settings = SettingsProvider();
      final auth = AuthProvider();
      final library = LibraryProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: library),
          ],
          child: MaterialApp(
            theme: AppTheme.buildTheme(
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
            home: const MusicPage(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AppBar), findsNothing);
      expect(find.byIcon(Icons.download_rounded), findsOneWidget);
      expect(find.byIcon(Icons.more_vert_rounded), findsOneWidget);
      expect(find.text('曲库'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 11));
    },
  );
}
