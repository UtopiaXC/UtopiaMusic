import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/services/desktop/desktop_window_service.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/platform_utils.dart';
import 'package:utopia_music/widgets/common/auto_scroll_text.dart';

/// Custom frameless Fluent title bar modeled after Argus Task Manager.
///
/// Features app icon + title, drag-to-move, double-click maximize, Always-on-Top
/// pin toggle, and native-style Minimize / Maximize / Close caption buttons
/// (omitting caption buttons on macOS where native traffic lights are used).
class FluentTitleBar extends StatefulWidget {
  final String? subtitle;

  const FluentTitleBar({super.key, this.subtitle});

  @override
  State<FluentTitleBar> createState() => _FluentTitleBarState();
}

class _FluentTitleBarState extends State<FluentTitleBar> {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    _isMaximized = DesktopWindowService().isMaximized;
  }

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final settings = Provider.of<SettingsProvider>(context);
    final bool isMacOS = PlatformUtils.isMacOS;
    final bool pinned = settings.desktopAlwaysOnTop;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (_) => DesktopWindowService().startDragging(),
      onDoubleTap: () async {
        await DesktopWindowService().toggleMaximize();
        if (mounted) {
          setState(() {
            _isMaximized = DesktopWindowService().isMaximized;
          });
        }
      },
      child: Container(
        height: 36,
        color: fluent.titleBarBg,
        padding: EdgeInsets.only(left: isMacOS ? 76 : 14, right: 0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.asset(
                'assets/images/ic_windows.png',
                width: 18,
                height: 18,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: fluent.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: fluent.accent.withValues(alpha: 0.45),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.graphic_eq_rounded,
                    size: 12,
                    color: fluent.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Text(
              'Utopia Music',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: fluent.textPrimary,
              ),
            ),
            if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 20,
                  child: AutoScrollText(
                    text: '·  ${widget.subtitle}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: fluent.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ] else
              const Spacer(),
            _CaptionButton(
              icon: pinned ? Icons.push_pin : Icons.push_pin_outlined,
              tooltip: S.of(context).desktop_always_on_top,
              active: pinned,
              onTap: () {
                final next = !pinned;
                settings.setDesktopAlwaysOnTop(next);
                DesktopWindowService().setAlwaysOnTop(next);
              },
            ),
            if (!isMacOS) ...[
              _CaptionButton(
                icon: Icons.remove,
                onTap: () => DesktopWindowService().minimize(),
              ),
              _CaptionButton(
                icon: _isMaximized
                    ? Icons.filter_none_rounded
                    : Icons.crop_square_rounded,
                iconSize: _isMaximized ? 12 : 14,
                onTap: () async {
                  await DesktopWindowService().toggleMaximize();
                  if (mounted) {
                    setState(() {
                      _isMaximized = DesktopWindowService().isMaximized;
                    });
                  }
                },
              ),
              _CaptionButton(
                icon: Icons.close,
                isClose: true,
                onTap: () => DesktopWindowService().close(),
              ),
            ] else
              const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _CaptionButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isClose;
  final bool active;
  final String? tooltip;
  final double iconSize;

  const _CaptionButton({
    required this.icon,
    required this.onTap,
    this.isClose = false,
    this.active = false,
    this.tooltip,
    this.iconSize = 15,
  });

  @override
  State<_CaptionButton> createState() => _CaptionButtonState();
}

class _CaptionButtonState extends State<_CaptionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final Color bg = _hovered
        ? (widget.isClose ? const Color(0xFFC42B1C) : fluent.controlHover)
        : Colors.transparent;
    final Color fg = (_hovered && widget.isClose)
        ? Colors.white
        : (widget.active ? fluent.accent : fluent.textPrimary);

    Widget btn = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          width: 44,
          height: 36,
          color: bg,
          alignment: Alignment.center,
          child: Icon(widget.icon, size: widget.iconSize, color: fg),
        ),
      ),
    );

    if (widget.tooltip != null) {
      btn = Tooltip(message: widget.tooltip!, child: btn);
    }
    return btn;
  }
}
