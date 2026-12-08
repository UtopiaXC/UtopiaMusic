import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/utils/platform_utils.dart';

/// Wraps a horizontal scrollable widget (`ListView` or `PageView`) on desktop
/// with left/right hover navigation arrows and mouse-wheel horizontal scrolling.
class DesktopHorizontalScroller extends StatefulWidget {
  final ScrollController controller;
  final Widget child;
  final double stepFraction;

  const DesktopHorizontalScroller({
    super.key,
    required this.controller,
    required this.child,
    this.stepFraction = 0.72,
  });

  @override
  State<DesktopHorizontalScroller> createState() =>
      _DesktopHorizontalScrollerState();
}

class _DesktopHorizontalScrollerState extends State<DesktopHorizontalScroller> {
  bool _hovered = false;
  bool _canScrollLeft = false;
  bool _canScrollRight = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_updateExtent);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateExtent());
  }

  @override
  void didUpdateWidget(covariant DesktopHorizontalScroller oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_updateExtent);
      widget.controller.addListener(_updateExtent);
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateExtent());
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateExtent);
    super.dispose();
  }

  void _updateExtent() {
    if (!mounted || !widget.controller.hasClients) return;
    final pos = widget.controller.position;
    if (!pos.hasContentDimensions) return;
    final left = pos.pixels > pos.minScrollExtent + 2.0;
    final right = pos.pixels < pos.maxScrollExtent - 2.0;
    if (left != _canScrollLeft || right != _canScrollRight) {
      setState(() {
        _canScrollLeft = left;
        _canScrollRight = right;
      });
    }
  }

  void _scrollBy(int direction) {
    if (!widget.controller.hasClients) return;
    final ctrl = widget.controller;
    if (ctrl is PageController) {
      if (direction < 0) {
        ctrl.previousPage(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      } else {
        ctrl.nextPage(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }

    final pos = ctrl.position;
    final step = (pos.viewportDimension * widget.stepFraction).clamp(
      180.0,
      900.0,
    );
    final target = (pos.pixels + direction * step).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    ctrl.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        PlatformUtils.isDesktop || FluentTheme.isFluent(context);
    if (!isDesktop) return widget.child;

    final fluent = FluentTheme.of(context);

    return MouseRegion(
      onEnter: (_) {
        _updateExtent();
        setState(() => _hovered = true);
      },
      onExit: (_) => setState(() => _hovered = false),
      child: Listener(
        onPointerSignal: (event) {
          if (event is PointerScrollEvent && widget.controller.hasClients) {
            final delta = event.scrollDelta.dx.abs() > event.scrollDelta.dy.abs()
                ? event.scrollDelta.dx
                : event.scrollDelta.dy;
            if (delta != 0) {
              final pos = widget.controller.position;
              final next = (pos.pixels + delta).clamp(
                pos.minScrollExtent,
                pos.maxScrollExtent,
              );
              if (next != pos.pixels) {
                widget.controller.jumpTo(next);
              }
            }
          }
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            widget.child,
            if (_hovered && _canScrollLeft)
              Positioned(
                left: 6,
                child: _ScrollArrowButton(
                  icon: Icons.chevron_left_rounded,
                  fluent: fluent,
                  onTap: () => _scrollBy(-1),
                ),
              ),
            if (_hovered && _canScrollRight)
              Positioned(
                right: 6,
                child: _ScrollArrowButton(
                  icon: Icons.chevron_right_rounded,
                  fluent: fluent,
                  onTap: () => _scrollBy(1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScrollArrowButton extends StatefulWidget {
  final IconData icon;
  final FluentThemeExtension fluent;
  final VoidCallback onTap;

  const _ScrollArrowButton({
    required this.icon,
    required this.fluent,
    required this.onTap,
  });

  @override
  State<_ScrollArrowButton> createState() => _ScrollArrowButtonState();
}

class _ScrollArrowButtonState extends State<_ScrollArrowButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 32,
          height: 52,
          decoration: BoxDecoration(
            color: (_hovered
                    ? widget.fluent.elevatedSurface
                    : widget.fluent.layerSurface)
                .withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(widget.fluent.radiusMedium),
            border: Border.all(
              color: _hovered
                  ? widget.fluent.borderStrong
                  : widget.fluent.borderSubtle,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            widget.icon,
            size: 20,
            color: _hovered
                ? widget.fluent.textPrimary
                : widget.fluent.textSecondary,
          ),
        ),
      ),
    );
  }
}
