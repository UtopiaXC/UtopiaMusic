import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/providers/auth_provider.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/widgets/fluent/fluent_widgets.dart';
import 'package:utopia_music/widgets/login/login_dialog.dart';
import 'package:utopia_music/widgets/user/space_sheet.dart';

/// Argus-inspired Fluent desktop navigation & toolbar strip.
///
/// When [navPosition] is [DesktopNavPosition.top], renders primary tab pills
/// (`Discover`, `Library`, `Downloads`, `Settings`) with underline accent
/// indicators on the left, and Search + Refresh + Profile controls on the right.
/// When [navPosition] is [DesktopNavPosition.side], displays the active section
/// title and the same desktop-native toolbar controls on the right.
class DesktopTopBar extends StatelessWidget {
  final String title;
  final int selectedIndex;
  final DesktopNavPosition navPosition;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenSearch;
  final GlobalKey? searchKey;
  final VoidCallback onRefresh;
  final bool isRefreshing;
  final VoidCallback? onToggleDesktopLyrics;
  final bool desktopLyricsEnabled;

  const DesktopTopBar({
    super.key,
    required this.title,
    required this.selectedIndex,
    required this.navPosition,
    required this.onSelectTab,
    required this.onOpenSearch,
    this.searchKey,
    required this.onRefresh,
    this.isRefreshing = false,
    this.onToggleDesktopLyrics,
    this.desktopLyricsEnabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final authProvider = Provider.of<AuthProvider>(context);

    final tabs = <(int, String, String)>[
      (0, S.of(context).pages_tag_discover, '${S.of(context).pages_tag_discover} (Ctrl+1)'),
      (1, S.of(context).pages_tag_library, '${S.of(context).pages_tag_library} (Ctrl+2)'),
      (2, S.of(context).desktop_sidebar_downloads, '${S.of(context).desktop_sidebar_downloads} (Ctrl+3)'),
      (3, S.of(context).pages_tag_settings, '${S.of(context).pages_tag_settings} (Ctrl+4)'),
    ];

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: fluent.titleBarBg,
        border: Border(
          bottom: BorderSide(color: fluent.borderSubtle, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (navPosition == DesktopNavPosition.top) ...[
            for (final tab in tabs)
              _TopNavTab(
                label: tab.$2,
                tooltip: tab.$3,
                selected: selectedIndex == tab.$1,
                onTap: () => onSelectTab(tab.$1),
              ),
          ] else ...[
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: fluent.textPrimary,
              ),
            ),
          ],
          const Spacer(),
          KeyedSubtree(
            key: searchKey,
            child: _SearchCapsule(onTap: onOpenSearch),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: '${S.of(context).common_refresh} (F5 / Ctrl+R)',
            child: _RefreshButton(
              isRefreshing: isRefreshing,
              onPressed: onRefresh,
            ),
          ),
          if (onToggleDesktopLyrics != null) ...[
            const SizedBox(width: 4),
            FluentIconButton(
              icon: Icons.subtitles_outlined,
              tooltip: '${S.of(context).desktop_lyrics_section} (Ctrl+L)',
              active: desktopLyricsEnabled,
              onPressed: onToggleDesktopLyrics,
            ),
          ],
          const SizedBox(width: 8),
          _UserPill(authProvider: authProvider),
        ],
      ),
    );
  }
}

class _TopNavTab extends StatefulWidget {
  final String label;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  const _TopNavTab({
    required this.label,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_TopNavTab> createState() => _TopNavTabState();
}

class _TopNavTabState extends State<_TopNavTab> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            margin: const EdgeInsets.only(right: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            height: 46,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 110),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _hovered && !widget.selected
                        ? fluent.controlHover.withValues(alpha: 0.5)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(fluent.radiusMedium),
                  ),
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: widget.selected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: widget.selected
                          ? fluent.textPrimary
                          : (_hovered
                                ? fluent.textPrimary
                                : fluent.textSecondary),
                    ),
                  ),
                ),
                if (widget.selected)
                  Positioned(
                    bottom: 0,
                    left: 8,
                    right: 8,
                    child: Container(
                      height: 2.5,
                      decoration: BoxDecoration(
                        color: fluent.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchCapsule extends StatefulWidget {
  final VoidCallback onTap;

  const _SearchCapsule({required this.onTap});

  @override
  State<_SearchCapsule> createState() => _SearchCapsuleState();
}

class _SearchCapsuleState extends State<_SearchCapsule> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    return Tooltip(
      message: '${S.of(context).pages_search_hint_search_input} (Ctrl+F)',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 240,
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: _hovered ? fluent.controlHover : fluent.controlFill,
              borderRadius: BorderRadius.circular(fluent.radiusMedium),
              border: Border.all(
                color: _hovered ? fluent.borderStrong : fluent.borderSubtle,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.search, size: 15, color: fluent.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    S.of(context).pages_search_hint_search_input,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: fluent.textSecondary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: fluent.layerSurface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: fluent.borderSubtle, width: 1),
                  ),
                  child: Text(
                    'Ctrl+F',
                    style: TextStyle(fontSize: 10, color: fluent.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RefreshButton extends StatefulWidget {
  final bool isRefreshing;
  final VoidCallback onPressed;

  const _RefreshButton({required this.isRefreshing, required this.onPressed});

  @override
  State<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends State<_RefreshButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    if (widget.isRefreshing) _spinController.repeat();
  }

  @override
  void didUpdateWidget(covariant _RefreshButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRefreshing && !_spinController.isAnimating) {
      _spinController.repeat();
    } else if (!widget.isRefreshing && _spinController.isAnimating) {
      _spinController.stop();
      _spinController.reset();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: _hovered ? fluent.controlHover : fluent.controlFill,
            borderRadius: BorderRadius.circular(fluent.radiusMedium),
            border: Border.all(color: fluent.borderSubtle, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RotationTransition(
                turns: _spinController,
                child: Icon(
                  Icons.refresh_rounded,
                  size: 15,
                  color: widget.isRefreshing
                      ? fluent.accent
                      : fluent.textPrimary,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                S.of(context).common_refresh,
                style: TextStyle(fontSize: 12, color: fluent.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserPill extends StatefulWidget {
  final AuthProvider authProvider;

  const _UserPill({required this.authProvider});

  @override
  State<_UserPill> createState() => _UserPillState();
}

class _UserPillState extends State<_UserPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final userInfo = widget.authProvider.userInfo;
    final bool isLoggedIn = widget.authProvider.isLoggedIn && userInfo != null;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          if (isLoggedIn) {
            showAdaptiveSheetOrDialog(
              context: context,
              desktopTitle: userInfo.name,
              builder: (_) => SpaceSheet(mid: userInfo.mid),
            );
          } else {
            showDialog(
              context: context,
              builder: (_) => const LoginDialog(),
            );
          }
        },
        child: Container(
          height: 30,
          padding: const EdgeInsets.fromLTRB(5, 3, 10, 3),
          decoration: BoxDecoration(
            color: _hovered ? fluent.controlHover : fluent.controlFill,
            borderRadius: BorderRadius.circular(fluent.radiusMedium),
            border: Border.all(color: fluent.borderSubtle, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 10,
                backgroundColor: colorScheme.primaryContainer,
                backgroundImage:
                    (isLoggedIn && userInfo.avatarUrl.isNotEmpty)
                    ? NetworkImage(userInfo.avatarUrl)
                    : null,
                child: (!isLoggedIn || userInfo.avatarUrl.isEmpty)
                    ? Icon(
                        Icons.person_outline,
                        size: 13,
                        color: fluent.accent,
                      )
                    : null,
              ),
              const SizedBox(width: 7),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(
                  isLoggedIn
                      ? userInfo.name
                      : S.of(context).pages_library_category_login,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: fluent.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
