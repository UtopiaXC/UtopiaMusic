import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:utopia_music/theme/fluent_theme.dart';

/// Base entry in a Fluent right-click context menu.
sealed class FluentContextMenuEntry {
  const FluentContextMenuEntry();
}

class FluentContextMenuDivider extends FluentContextMenuEntry {
  const FluentContextMenuDivider();
}

class FluentContextMenuItem extends FluentContextMenuEntry {
  final IconData icon;
  final String label;
  final String? shortcut;
  final bool isDestructive;
  final bool enabled;
  final VoidCallback onTap;

  const FluentContextMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.shortcut,
    this.isDestructive = false,
    this.enabled = true,
  });
}

/// Shows a crisp Fluent Design floating context menu anchored at [globalPosition].
Future<void> showFluentContextMenu({
  required BuildContext context,
  required Offset globalPosition,
  required List<FluentContextMenuEntry> items,
}) async {
  if (items.isEmpty) return;

  final overlay = Overlay.of(context, rootOverlay: true);
  final mediaSize = MediaQuery.of(context).size;
  const double menuWidth = 228.0;
  final double estimatedHeight = items.fold<double>(
    12.0,
    (acc, entry) => acc + (entry is FluentContextMenuDivider ? 9.0 : 34.0),
  );

  double left = globalPosition.dx;
  double top = globalPosition.dy;
  if (left + menuWidth > mediaSize.width - 8) {
    left = (mediaSize.width - menuWidth - 8).clamp(8.0, mediaSize.width);
  }
  if (top + estimatedHeight > mediaSize.height - 8) {
    top = (globalPosition.dy - estimatedHeight).clamp(8.0, mediaSize.height);
  }

  late OverlayEntry entry;
  bool dismissed = false;

  void closeMenu() {
    if (!dismissed) {
      dismissed = true;
      entry.remove();
    }
  }

  entry = OverlayEntry(
    builder: (overlayContext) {
      final isFluent = FluentTheme.isFluent(overlayContext);
      final fluent = FluentTheme.of(overlayContext);
      final colorScheme = Theme.of(overlayContext).colorScheme;
      final isDark = Theme.of(overlayContext).brightness == Brightness.dark;

      final Color bg = isFluent
          ? fluent.elevatedSurface
          : colorScheme.surfaceContainerHigh;
      final Color border = isFluent
          ? fluent.borderStrong
          : colorScheme.outlineVariant;
      final Color textColor = isFluent
          ? fluent.textPrimary
          : colorScheme.onSurface;
      final Color secondaryColor = isFluent
          ? fluent.textSecondary
          : colorScheme.onSurfaceVariant;
      final Color hoverColor = isFluent
          ? fluent.controlHover
          : colorScheme.primary.withValues(alpha: 0.12);

      return FocusScope(
        autofocus: true,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): closeMenu,
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: (_) => closeMenu(),
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned(
                left: left,
                top: top,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: menuWidth,
                    padding: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 5,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(
                        isFluent ? fluent.radiusLarge : 10,
                      ),
                      border: Border.all(color: border, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.48 : 0.16,
                          ),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: items.map((item) {
                        if (item is FluentContextMenuDivider) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 6,
                            ),
                            child: Divider(
                              height: 1,
                              thickness: 1,
                              color: isFluent
                                  ? fluent.borderSubtle
                                  : colorScheme.outlineVariant.withValues(
                                      alpha: 0.35,
                                    ),
                            ),
                          );
                        }
                        final menuItem = item as FluentContextMenuItem;
                        final Color itemFg = menuItem.isDestructive
                            ? colorScheme.error
                            : textColor;
                        return _ContextMenuRow(
                          item: menuItem,
                          textColor: itemFg,
                          secondaryColor: secondaryColor,
                          hoverColor: hoverColor,
                          radius: isFluent ? fluent.radiusSmall + 1 : 6,
                          onSelect: () {
                            closeMenu();
                            menuItem.onTap();
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  overlay.insert(entry);
}

class _ContextMenuRow extends StatefulWidget {
  final FluentContextMenuItem item;
  final Color textColor;
  final Color secondaryColor;
  final Color hoverColor;
  final double radius;
  final VoidCallback onSelect;

  const _ContextMenuRow({
    required this.item,
    required this.textColor,
    required this.secondaryColor,
    required this.hoverColor,
    required this.radius,
    required this.onSelect,
  });

  @override
  State<_ContextMenuRow> createState() => _ContextMenuRowState();
}

class _ContextMenuRowState extends State<_ContextMenuRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.item.enabled;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? widget.onSelect : null,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.45,
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: _hovered && enabled
                  ? widget.hoverColor
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: Row(
              children: [
                Icon(widget.item.icon, size: 15, color: widget.textColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: widget.textColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                if (widget.item.shortcut != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    widget.item.shortcut!,
                    style: TextStyle(
                      fontSize: 11,
                      color: widget.secondaryColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
