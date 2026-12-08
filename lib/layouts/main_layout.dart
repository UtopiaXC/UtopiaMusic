import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:utopia_music/layouts/desktop_layout.dart';
import 'package:utopia_music/layouts/mobile_layout.dart';
import 'package:utopia_music/pages/main/discover/discover_page.dart';
import 'package:utopia_music/pages/main/discover/music_player_discover_page.dart';
import 'package:utopia_music/pages/main/library/library_page.dart';
import 'package:utopia_music/pages/main/settings/settings_page.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/providers/discover_provider.dart';
import 'package:utopia_music/providers/library_provider.dart';
import 'package:utopia_music/providers/player_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/utils/update_util.dart';

const String _tag = "MAIN_LAYOUT";

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  DiscoverCategoryType? _activeDiscoverCategory;
  MusicDiscoverSection _activeMusicSection = MusicDiscoverSection.curated;
  final GlobalKey<DiscoverPageState> _discoverPageKey =
      GlobalKey<DiscoverPageState>();
  bool _isInit = false;

  @override
  void initState() {
    Log.v(_tag, "initState");
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      Log.v(_tag, "PostFrameCallback");
      final settingsProvider = Provider.of<SettingsProvider>(
        context,
        listen: false,
      );
      if (!settingsProvider.isSettingsLoaded) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
      if (mounted) {
        UpdateUtil.checkAndShow(context, isManualCheck: false);
      }
    });
  }

  @override
  void didChangeDependencies() {
    Log.v(_tag, "didChangeDependencies");
    super.didChangeDependencies();
    if (!_isInit) {
      final settingsProvider = Provider.of<SettingsProvider>(context);
      final discoverProvider = Provider.of<DiscoverProvider>(context);
      _activeDiscoverCategory ??= discoverProvider.firstVisibleCategory;
      if (settingsProvider.isSettingsLoaded) {
        int startIndex = settingsProvider.startPageIndex;
        if (startIndex < 0 || startIndex >= 3) {
          startIndex = 0;
        }
        _selectedIndex = startIndex;
        _isInit = true;
      }
    }
  }

  void _onItemTapped(int index) {
    Log.v(_tag, "_onItemTapped");
    if (_selectedIndex == index && index == 0) {
      _discoverPageKey.currentState?.handleBottomTabReselect();
    }

    setState(() {
      _selectedIndex = index;
      final playerProvider = Provider.of<PlayerProvider>(
        context,
        listen: false,
      );
      if (playerProvider.isPlayerExpanded) {
        playerProvider.collapsePlayer();
      }
    });
  }

  void _onSelectDiscoverCategory(DiscoverCategoryType category) {
    setState(() {
      _selectedIndex = 0;
      _activeDiscoverCategory = category;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _discoverPageKey.currentState?.selectCategory(category);
    });
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    if (playerProvider.isPlayerExpanded) {
      playerProvider.collapsePlayer();
    }
  }

  void _onSelectMusicSection(MusicDiscoverSection section) {
    setState(() {
      _selectedIndex = 0;
      _activeMusicSection = section;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _discoverPageKey.currentState?.selectMusicSection(section);
    });
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    if (playerProvider.isPlayerExpanded) {
      playerProvider.collapsePlayer();
    }
  }

  List<Widget> _buildPages({required bool showDiscoverHeader}) {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    return [
      DiscoverPage(
        key: _discoverPageKey,
        showHeader: showDiscoverHeader,
        onSongSelected: playerProvider.playSong,
        activeMusicSection: _activeMusicSection,
        onMusicSectionChanged: (section) {
          if (_activeMusicSection != section && mounted) {
            setState(() {
              _activeMusicSection = section;
            });
          }
        },
        onCategoryChanged: (cat) {
          if (_activeDiscoverCategory != cat) {
            setState(() {
              _activeDiscoverCategory = cat;
            });
          }
        },
      ),
      const MusicPage(),
      const SettingsPage(),
    ];
  }

  Future<void> _refreshActiveDesktopPage() async {
    if (_selectedIndex == 0) {
      await _discoverPageKey.currentState?.refreshCurrent();
    } else if (_selectedIndex == 1) {
      Provider.of<LibraryProvider>(context, listen: false).refreshLibrary();
    } else if (_selectedIndex == 2) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isLoggedIn) {
        await authProvider.login();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Log.v(_tag, "build");
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return DesktopLayout(
            selectedIndex: _selectedIndex,
            pages: _buildPages(showDiscoverHeader: false),
            onItemTapped: _onItemTapped,
            activeDiscoverCategory: _activeDiscoverCategory,
            onSelectDiscoverCategory: _onSelectDiscoverCategory,
            activeMusicSection: _activeMusicSection,
            onSelectMusicSection: _onSelectMusicSection,
            onRefresh: _refreshActiveDesktopPage,
          );
        } else {
          return MobileLayout(
            selectedIndex: _selectedIndex,
            pages: _buildPages(showDiscoverHeader: true),
            onItemTapped: _onItemTapped,
          );
        }
      },
    );
  }
}
