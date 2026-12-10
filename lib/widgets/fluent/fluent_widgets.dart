import 'package:flutter/material.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/platform_utils.dart';
import 'package:utopia_music/widgets/common/mobile_bottom_sheet.dart';

/// Crisp Fluent Design card matching Argus Task Manager's surface style.
class FluentCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final VoidCallback? onSecondaryTap;
  final GestureTapDownCallback? onSecondaryTapDown;
  final Color? color;
  final BorderRadius? borderRadius;

  const FluentCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.onSecondaryTap,
    this.onSecondaryTapDown,
    this.color,
    this.borderRadius,
  });

  @override
  State<FluentCard> createState() => _FluentCardState();
}

class _FluentCardState extends State<FluentCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final isInteractive =
        widget.onTap != null ||
        widget.onSecondaryTap != null ||
        widget.onSecondaryTapDown != null;
    final radius =
        widget.borderRadius ?? BorderRadius.circular(fluent.radiusLarge);
    final Color bg =
        widget.color ??
        (_hovered && isInteractive ? fluent.cardHover : fluent.cardSurface);

    Widget content = Container(
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(
          color: _hovered && isInteractive
              ? fluent.borderStrong
              : fluent.borderSubtle,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: widget.child,
    );

    if (isInteractive) {
      content = MouseRegion(
        cursor: widget.onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onSecondaryTap: widget.onSecondaryTap,
          onSecondaryTapDown: widget.onSecondaryTapDown,
          child: content,
        ),
      );
    }

    return content;
  }
}

/// Argus-style setting card row with leading icon, title/description, and trailing widget.
class FluentSettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool enabled;

  const FluentSettingTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.trailing,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    return Opacity(
      opacity: enabled ? 1.0 : 0.48,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: FluentCard(
          onTap: enabled ? onTap : null,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Icon(icon, size: 20, color: fluent.textSecondary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: fluent.textPrimary,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: fluent.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Argus-style segmented pill selector (e.g. "Follow System | Light | Dark", "Side | Top").
class FluentSegmentedControl<T> extends StatelessWidget {
  final T value;
  final List<FluentSegmentItem<T>> items;
  final ValueChanged<T> onChanged;

  const FluentSegmentedControl({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: fluent.layerSurface,
        borderRadius: BorderRadius.circular(fluent.radiusMedium),
        border: Border.all(color: fluent.borderSubtle, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items.map((item) {
          final bool selected = item.value == value;
          return _SegmentButton(
            label: item.label,
            icon: item.icon,
            selected: selected,
            onTap: () => onChanged(item.value),
          );
        }).toList(),
      ),
    );
  }
}

class FluentSegmentItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const FluentSegmentItem({
    required this.value,
    required this.label,
    this.icon,
  });
}

class _SegmentButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_SegmentButton> createState() => _SegmentButtonState();
}

class _SegmentButtonState extends State<_SegmentButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final Color bg = widget.selected
        ? fluent.controlHover
        : (_hovered
              ? fluent.controlFill.withValues(alpha: 0.7)
              : Colors.transparent);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(fluent.radiusSmall + 1),
            border: widget.selected
                ? Border.all(color: fluent.borderStrong, width: 1)
                : Border.all(color: Colors.transparent, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: 14,
                  color: widget.selected
                      ? fluent.textPrimary
                      : fluent.textSecondary,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: widget.selected
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: widget.selected
                      ? fluent.textPrimary
                      : fluent.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Crisp Fluent bordered action button.
class FluentButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final bool primary;
  final EdgeInsetsGeometry? padding;

  const FluentButton({
    super.key,
    required this.child,
    this.onPressed,
    this.primary = false,
    this.padding,
  });

  @override
  State<FluentButton> createState() => _FluentButtonState();
}

class _FluentButtonState extends State<FluentButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final bool enabled = widget.onPressed != null;
    final Color bg = widget.primary
        ? (_hovered ? fluent.accent.withValues(alpha: 0.88) : fluent.accent)
        : (_hovered ? fluent.controlHover : fluent.controlFill);
    final Color fg = widget.primary
        ? colorScheme.onPrimary
        : fluent.textPrimary;

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.45,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            padding:
                widget.padding ??
                const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(fluent.radiusMedium),
              border: Border.all(
                color: widget.primary ? fluent.accent : fluent.borderStrong,
                width: 1,
              ),
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
              child: IconTheme.merge(
                data: IconThemeData(size: 16, color: fg),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact Fluent icon button with subtle hover fill and tooltip.
class FluentIconButton extends StatefulWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final VoidCallback? onSecondaryTap;
  final bool active;
  final double size;
  final double iconSize;
  final Color? activeColor;

  const FluentIconButton({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
    this.onSecondaryTap,
    this.active = false,
    this.size = 32,
    this.iconSize = 17,
    this.activeColor,
  });

  @override
  State<FluentIconButton> createState() => _FluentIconButtonState();
}

class _FluentIconButtonState extends State<FluentIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    final bool enabled =
        widget.onPressed != null || widget.onSecondaryTap != null;
    final Color accent = widget.activeColor ?? fluent.accent;
    final Color bg = widget.active
        ? accent.withValues(alpha: 0.16)
        : (_hovered && enabled
              ? fluent.controlHover.withValues(alpha: 0.7)
              : Colors.transparent);
    final Color fg = !enabled
        ? fluent.textSecondary.withValues(alpha: 0.4)
        : (widget.active ? accent : fluent.textPrimary);

    Widget btn = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onSecondaryTap: widget.onSecondaryTap,
        child: Container(
          width: widget.size,
          height: widget.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(fluent.radiusMedium),
            border: widget.active
                ? Border.all(color: accent.withValues(alpha: 0.35), width: 1)
                : null,
          ),
          child: Icon(widget.icon, size: widget.iconSize, color: fg),
        ),
      ),
    );

    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      btn = Tooltip(message: widget.tooltip!, child: btn);
    }
    return btn;
  }
}

/// Centered Fluent modal dialog shell used on desktop when adapting mobile sheets.
class FluentDialogShell extends StatelessWidget {
  final String? title;
  final Widget child;
  final double maxWidth;
  final double maxHeight;

  const FluentDialogShell({
    super.key,
    this.title,
    required this.child,
    this.maxWidth = 640,
    this.maxHeight = 680,
  });

  @override
  Widget build(BuildContext context) {
    final fluent = FluentTheme.of(context);
    return Dialog(
      backgroundColor: fluent.elevatedSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(fluent.radiusLarge),
        side: BorderSide(color: fluent.borderStrong, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Container(
                height: 44,
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
                decoration: BoxDecoration(
                  color: fluent.layerSurface,
                  border: Border(
                    bottom: BorderSide(color: fluent.borderSubtle, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: fluent.textPrimary,
                        ),
                      ),
                    ),
                    FluentIconButton(
                      icon: Icons.close,
                      iconSize: 16,
                      size: 30,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            Flexible(
              child: Material(type: MaterialType.transparency, child: child),
            ),
          ],
        ),
      ),
    );
  }
}

/// Presents [builder] as a centered Fluent dialog on desktop and a unified
/// draggable bottom sheet on mobile.
Future<T?> showAdaptiveSheetOrDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget Function(BuildContext context, ScrollController scrollController)?
      mobileScrollableBuilder,
  String? desktopTitle,
  double maxWidth = 620,
  double maxHeight = 660,
  double mobileMinChildSize = 0.6,
  double? mobileInitialChildSize,
}) {
  if (PlatformUtils.isDesktop || FluentTheme.isFluent(context)) {
    return showDialog<T>(
      context: context,
      builder: (dialogContext) => FluentDialogShell(
        title: desktopTitle,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        child: builder(dialogContext),
      ),
    );
  }
  return showMobileBottomSheet<T>(
    context: context,
    minChildSize: mobileMinChildSize,
    initialChildSize: mobileInitialChildSize,
    builder: (sheetContext, scrollController) {
      if (mobileScrollableBuilder != null) {
        return mobileScrollableBuilder(sheetContext, scrollController);
      }
      return builder(sheetContext);
    },
  );
}
