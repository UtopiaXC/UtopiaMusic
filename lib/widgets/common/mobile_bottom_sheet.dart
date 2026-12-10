import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';

/// Unified draggable mobile bottom sheet with a centered top handle bar.
///
/// Behavior:
/// - Opens at [initialChildSize] (defaults to [minChildSize]).
/// - Dragging the top handle bar (or sheet) upward expands smoothly up to the
///   top of the screen (respecting the top status bar inset).
/// - Dragging downward below [minChildSize] (or flinging downward) dismisses
///   the sheet automatically.
class MobileDraggableSheet extends StatefulWidget {
  final Widget Function(BuildContext context, ScrollController scrollController)
      builder;
  final double minChildSize;
  final double? minChildHeight;
  final double? initialChildSize;
  final double maxChildSize;
  final BorderRadius borderRadius;
  final Color? fallbackColor;
  final bool adjustForKeyboard;

  const MobileDraggableSheet({
    super.key,
    required this.builder,
    this.minChildSize = 0.55,
    this.minChildHeight,
    this.initialChildSize,
    this.maxChildSize = 1.0,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(24)),
    this.fallbackColor,
    this.adjustForKeyboard = true,
  });

  @override
  State<MobileDraggableSheet> createState() => _MobileDraggableSheetState();
}

class _MobileDraggableSheetState extends State<MobileDraggableSheet> {
  final DraggableScrollableController _controller =
      DraggableScrollableController();
  bool _isClosing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _closeSheet() {
    if (_isClosing || !mounted) return;
    _isClosing = true;
    Navigator.of(context).maybePop();
  }

  double _effectiveMax(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final topPadding = MediaQuery.paddingOf(context).top;
    if (size.height <= 0) return widget.maxChildSize;
    final safeTopFraction = ((size.height - topPadding) / size.height).clamp(
      0.75,
      1.0,
    );
    return math.min(widget.maxChildSize, safeTopFraction);
  }

  void _handleDragUpdate(DragUpdateDetails details, double maxExtent) {
    if (_isClosing || !_controller.isAttached) return;
    final screenHeight = MediaQuery.sizeOf(context).height;
    if (screenHeight <= 0) return;
    final deltaFraction = details.delta.dy / screenHeight;
    final next = (_controller.size - deltaFraction).clamp(0.0, maxExtent);
    _controller.jumpTo(next);
  }

  void _handleDragEnd(DragEndDetails details, double minExtent, double maxExtent) {
    if (_isClosing || !_controller.isAttached) return;
    final velocity = details.primaryVelocity ?? 0.0;
    final current = _controller.size;

    if (velocity > 420 || current < minExtent) {
      _closeSheet();
      return;
    }

    if (velocity < -420) {
      _controller.animateTo(
        maxExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double maxExtent = _effectiveMax(context);
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double bottomSafePadding = MediaQuery.paddingOf(context).bottom;
    final double resolvedMinFraction =
        (widget.minChildHeight != null && screenHeight > 0)
        ? (widget.minChildHeight! + bottomSafePadding) / screenHeight
        : widget.minChildSize;
    final double minExtent = resolvedMinFraction.clamp(0.18, maxExtent);
    final double initialExtent = (widget.initialChildSize ?? minExtent).clamp(
      minExtent,
      maxExtent,
    );
    final double bottomInset = widget.adjustForKeyboard
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0.0;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color handleColor = isDark
        ? Colors.white.withValues(alpha: 0.36)
        : Colors.black.withValues(alpha: 0.24);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _closeSheet,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: NotificationListener<ScrollEndNotification>(
              onNotification: (notification) {
                if (!_isClosing &&
                    _controller.isAttached &&
                    _controller.size < minExtent) {
                  _closeSheet();
                  return true;
                }
                return false;
              },
              child: DraggableScrollableSheet(
                controller: _controller,
                initialChildSize: initialExtent,
                minChildSize: 0.0,
                maxChildSize: maxExtent,
                shouldCloseOnMinExtent: true,
                expand: false,
                builder: (sheetContext, scrollController) {
                  return LiquidGlassSheetSurface(
                    fallbackColor:
                        widget.fallbackColor ??
                        Theme.of(sheetContext).colorScheme.surface,
                    borderRadius: widget.borderRadius,
                    child: Column(
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onVerticalDragUpdate: (d) =>
                              _handleDragUpdate(d, maxExtent),
                          onVerticalDragEnd: (d) =>
                              _handleDragEnd(d, minExtent, maxExtent),
                          child: SizedBox(
                            width: double.infinity,
                            height: 26,
                            child: Center(
                              child: Container(
                                width: 38,
                                height: 4.5,
                                decoration: BoxDecoration(
                                  color: handleColor,
                                  borderRadius: BorderRadius.circular(2.5),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: widget.builder(sheetContext, scrollController),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Presents a unified draggable mobile bottom sheet with a centered top drag
/// handle, minimum height enforcement, auto-dismiss below minimum height, and
/// upward expansion to the top of the screen.
Future<T?> showMobileBottomSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext context, ScrollController scrollController)
      builder,
  double minChildSize = 0.55,
  double? minChildHeight,
  double? initialChildSize,
  double maxChildSize = 1.0,
  BorderRadius borderRadius = const BorderRadius.vertical(
    top: Radius.circular(24),
  ),
  Color? fallbackColor,
  bool adjustForKeyboard = true,
  bool isDismissible = true,
  bool useRootNavigator = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: false,
    useSafeArea: false,
    useRootNavigator: useRootNavigator,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (sheetContext) => MobileDraggableSheet(
      minChildSize: minChildSize,
      minChildHeight: minChildHeight,
      initialChildSize: initialChildSize,
      maxChildSize: maxChildSize,
      borderRadius: borderRadius,
      fallbackColor: fallbackColor,
      adjustForKeyboard: adjustForKeyboard,
      builder: builder,
    ),
  );
}
