import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart' as lge;
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';
import 'package:utopia_music/widgets/common/liquid_glass_container.dart';

bool _useMobileLiquidGlass(BuildContext context) {
  return !FluentTheme.isFluent(context) && AppTheme.isLiquidGlass(context);
}

/// Entry descriptor for anchored [showLiquidGlassMenuOverlay] floating menus.
class LiquidGlassMenuOption<T> {
  final T? value;
  final Widget? child;
  final bool enabled;
  final bool isDivider;
  final bool checked;

  const LiquidGlassMenuOption({
    this.value,
    this.child,
    this.enabled = true,
    this.isDivider = false,
    this.checked = false,
  });

  const LiquidGlassMenuOption.divider()
      : value = null,
        child = null,
        enabled = false,
        isDivider = true,
        checked = false;
}

/// Computes anchor [Rect] for a widget's [BuildContext] relative to the overlay.
Rect? _anchorRectForContext(BuildContext context) {
  final RenderObject? ro = context.findRenderObject();
  final OverlayState? overlay = Overlay.maybeOf(context);
  final RenderObject? overlayRo = overlay?.context.findRenderObject();
  if (ro is! RenderBox || !ro.attached || !ro.hasSize) return null;
  if (overlayRo is! RenderBox || !overlayRo.attached) {
    final Offset topLeft = ro.localToGlobal(Offset.zero);
    return topLeft & ro.size;
  }
  final Offset topLeft = ro.localToGlobal(Offset.zero, ancestor: overlayRo);
  return topLeft & ro.size;
}

/// Displays a genuine optical [LiquidGlassContainer] (`lge.LiquidGlassLens`)
/// floating menu anchored to [anchorRect] (or [context]'s render box).
Future<T?> showLiquidGlassMenuOverlay<T>({
  required BuildContext context,
  required List<LiquidGlassMenuOption<T>> items,
  Rect? anchorRect,
  T? selectedValue,
  bool showSelectionCheck = false,
  double minWidth = 168.0,
  double maxWidth = 280.0,
}) {
  final Rect resolvedAnchor =
      anchorRect ??
      _anchorRectForContext(context) ??
      Rect.fromCenter(
        center: MediaQuery.sizeOf(context).center(Offset.zero),
        width: 40,
        height: 40,
      );

  final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  );

  return navigator.push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 210),
      reverseTransitionDuration: const Duration(milliseconds: 145),
      pageBuilder: (routeContext, animation, secondaryAnimation) {
        final size = MediaQuery.sizeOf(routeContext);
        final padding = MediaQuery.paddingOf(routeContext);
        const double edgeMargin = 12.0;
        final double safeTop = padding.top + edgeMargin;
        final double safeBottom = size.height - padding.bottom - edgeMargin;
        final double safeLeft = edgeMargin;
        final double safeRight = size.width - edgeMargin;
        final double maxMenuHeight = math.max(
          160.0,
          (safeBottom - safeTop) * 0.62,
        );

        final bool openBelow =
            (safeBottom - resolvedAnchor.bottom) >= 180.0 ||
            (safeBottom - resolvedAnchor.bottom) >=
                (resolvedAnchor.top - safeTop);
        final bool alignRight = resolvedAnchor.center.dx > size.width * 0.48;

        final LiquidGlassQuality quality = AppTheme.liquidGlassQualityOf(
          routeContext,
        );
        final bool isHigh = quality == LiquidGlassQuality.high;
        final bool isLowPower = quality == LiquidGlassQuality.lowPower;

        final CurvedAnimation curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        // Estimate natural width without IntrinsicWidth double-pass layout so
        // the route opens smoothly without stalling on the first frame.
        final double resolvedMenuWidth = math.min(
          math.max(minWidth, math.min(maxWidth, 232.0)),
          safeRight - safeLeft,
        );

        final Widget menuCard = RepaintBoundary(
          child: Material(
            type: MaterialType.transparency,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: math.min(minWidth, safeRight - safeLeft),
                maxWidth: resolvedMenuWidth,
                maxHeight: maxMenuHeight,
              ),
              child: LiquidGlassContainer(
                borderRadius: BorderRadius.circular(20),
                highContrastScrim: true,
                elevated: true,
                blurSigma: isLowPower ? 1.5 : (isHigh ? 10.0 : 5.5),
                refractionStrength: isHigh ? 12.0 : 7.0,
                bezelWidth: isHigh ? 10.0 : 7.0,
                chromaticAberration: isHigh ? 1.0 : 0.0,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: const Interval(0.05, 0.9, curve: Curves.easeOut),
                      reverseCurve: Curves.easeIn,
                    ),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: items.map((item) {
                        if (item.isDivider) {
                          return const Divider(height: 8, thickness: 0.6);
                        }
                        final bool isSelected =
                            (showSelectionCheck &&
                                selectedValue != null &&
                                item.value == selectedValue) ||
                            item.checked;
                        final colorScheme = Theme.of(routeContext).colorScheme;
                        final isDark =
                            Theme.of(routeContext).brightness == Brightness.dark;

                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: item.enabled
                              ? () => Navigator.of(routeContext).pop(item.value)
                              : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: isSelected
                                ? BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: colorScheme.primary.withValues(
                                      alpha: isDark ? 0.24 : 0.14,
                                    ),
                                  )
                                : null,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Expanded(
                                  child: DefaultTextStyle.merge(
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: !item.enabled
                                          ? Theme.of(routeContext).disabledColor
                                          : (isSelected
                                                ? colorScheme.primary
                                                : colorScheme.onSurface),
                                    ),
                                    child: IconTheme.merge(
                                      data: IconThemeData(
                                        size: 19,
                                        color: isSelected
                                            ? colorScheme.primary
                                            : colorScheme.onSurfaceVariant,
                                      ),
                                      child:
                                          item.child ?? const SizedBox.shrink(),
                                    ),
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.check_rounded,
                                    size: 17,
                                    color: colorScheme.primary,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final double? topPos = openBelow
            ? math.max(safeTop, resolvedAnchor.bottom + 6)
            : null;
        final double? bottomPos = openBelow
            ? null
            : math.max(
                padding.bottom + edgeMargin,
                size.height - resolvedAnchor.top + 6,
              );
        final double? leftPos = alignRight
            ? null
            : resolvedAnchor.left.clamp(
                safeLeft,
                math.max(safeLeft, safeRight - minWidth),
              );
        final double? rightPos = alignRight
            ? (size.width - resolvedAnchor.right).clamp(
                edgeMargin,
                math.max(edgeMargin, size.width - safeLeft - minWidth),
              )
            : null;

        final Alignment scaleOrigin = Alignment(
          alignRight ? 0.85 : -0.85,
          openBelow ? -0.9 : 0.9,
        );

        return themes.wrap(
          Stack(
            children: [
              Positioned.fill(
                child: FadeTransition(
                  opacity: curved,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => Navigator.of(routeContext).pop(),
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: 0.14),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: topPos,
                bottom: bottomPos,
                left: leftPos,
                right: rightPos,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(0, openBelow ? -0.04 : 0.04),
                    end: Offset.zero,
                  ).animate(curved),
                  child: ScaleTransition(
                    alignment: scaleOrigin,
                    scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
                    child: menuCard,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// Adaptive drop-in replacement for [DropdownButton] that renders as an optical
/// Liquid Glass capsule trigger opening a refractive floating glass menu on
/// mobile Liquid Glass themes.
class LiquidGlassDropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>>? items;
  final ValueChanged<T?>? onChanged;
  final Widget? underline;
  final AlignmentGeometry alignment;
  final bool isExpanded;
  final Widget? hint;
  final TextStyle? style;

  const LiquidGlassDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.underline,
    this.alignment = AlignmentDirectional.centerStart,
    this.isExpanded = false,
    this.hint,
    this.style,
  });

  Widget _resolveSelectedChild(BuildContext context) {
    final list = items ?? const [];
    for (final item in list) {
      if (item.value == value) {
        return item.child;
      }
    }
    return hint ?? const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    if (!_useMobileLiquidGlass(context)) {
      return DropdownButton<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        underline: underline,
        alignment: alignment,
        isExpanded: isExpanded,
        hint: hint,
        style: style,
      );
    }

    final bool enabled = onChanged != null && (items?.isNotEmpty ?? false);
    final colorScheme = Theme.of(context).colorScheme;

    return Builder(
      builder: (triggerContext) {
        final content = Row(
          mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: DefaultTextStyle.merge(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    style ??
                    TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: enabled
                          ? colorScheme.onSurface
                          : Theme.of(context).disabledColor,
                    ),
                child: _resolveSelectedChild(triggerContext),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: enabled
                  ? colorScheme.onSurfaceVariant
                  : Theme.of(context).disabledColor,
            ),
          ],
        );

        return Opacity(
          opacity: enabled ? 1.0 : 0.48,
          child: LiquidGlassContainer(
            borderRadius: BorderRadius.circular(18),
            blurSigma: 5.5,
            refractionStrength: 16.0,
            bezelWidth: 11.0,
            chromaticAberration: 1.6,
            tintColor: AppTheme.frostedGlassBase(context),
            touch: enabled
                ? const lge.LiquidGlassTouch.flexing(
                    lge.LiquidGlassFlex(
                      holdScale: 0.04,
                      tapScale: 0.06,
                      stretch: 8,
                    ),
                  )
                : null,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: !enabled
                  ? null
                  : () async {
                      final selected = await showLiquidGlassMenuOverlay<T>(
                        context: triggerContext,
                        selectedValue: value,
                        showSelectionCheck: true,
                        items: (items ?? const []).map((item) {
                          return LiquidGlassMenuOption<T>(
                            value: item.value,
                            enabled: item.enabled,
                            child: item.child,
                          );
                        }).toList(),
                      );
                      if (selected != null && onChanged != null) {
                        onChanged!(selected);
                      }
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: content,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Adaptive drop-in replacement for [PopupMenuButton] rendering an optical
/// [LiquidGlassContainer] (`lge.LiquidGlassLens`) overlay menu under mobile
/// Liquid Glass mode.
class LiquidGlassPopupMenuButton<T> extends StatelessWidget {
  final Widget? icon;
  final Widget? child;
  final String? tooltip;
  final EdgeInsetsGeometry padding;
  final BoxConstraints? constraints;
  final T? initialValue;
  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T>? onSelected;
  final ShapeBorder? shape;
  final bool enabled;
  final bool compact;

  const LiquidGlassPopupMenuButton({
    super.key,
    this.icon,
    this.child,
    this.tooltip,
    this.padding = const EdgeInsets.all(8.0),
    this.constraints,
    this.initialValue,
    required this.itemBuilder,
    this.onSelected,
    this.shape,
    this.enabled = true,
    this.compact = false,
  });

  List<LiquidGlassMenuOption<T>> _convertEntries(BuildContext context) {
    final entries = itemBuilder(context);
    return entries.map((entry) {
      if (entry is PopupMenuDivider) {
        return LiquidGlassMenuOption<T>.divider();
      }
      if (entry is CheckedPopupMenuItem<T>) {
        return LiquidGlassMenuOption<T>(
          value: entry.value,
          enabled: entry.enabled,
          checked: entry.checked,
          child: entry.child,
        );
      }
      if (entry is PopupMenuItem<T>) {
        return LiquidGlassMenuOption<T>(
          value: entry.value,
          enabled: entry.enabled,
          child: entry.child,
        );
      }
      return LiquidGlassMenuOption<T>(enabled: false, child: entry);
    }).toList();
  }

  Future<void> _openGlassMenu(BuildContext triggerContext) async {
    final options = _convertEntries(triggerContext);
    if (options.isEmpty) return;
    final selected = await showLiquidGlassMenuOverlay<T>(
      context: triggerContext,
      selectedValue: initialValue,
      showSelectionCheck: initialValue != null,
      items: options,
    );
    if (selected != null) {
      onSelected?.call(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_useMobileLiquidGlass(context)) {
      return PopupMenuButton<T>(
        icon: icon,
        tooltip: tooltip,
        padding: padding,
        constraints: constraints,
        initialValue: initialValue,
        itemBuilder: itemBuilder,
        onSelected: onSelected,
        shape: shape,
        enabled: enabled,
        child: child,
      );
    }

    return Builder(
      builder: (triggerContext) {
        if (child != null) {
          return LiquidGlassContainer(
            borderRadius: BorderRadius.circular(18),
            blurSigma: 1.8,
            refractionStrength: 18.0,
            bezelWidth: 10.0,
            chromaticAberration: 1.5,
            touch: enabled
                ? const lge.LiquidGlassTouch.flexing(
                    lge.LiquidGlassFlex(
                      holdScale: 0.04,
                      tapScale: 0.06,
                      stretch: 8,
                    ),
                  )
                : null,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: enabled ? () => _openGlassMenu(triggerContext) : null,
              child: child,
            ),
          );
        }

        return LiquidGlassIconButton(
          size: compact ? 26.0 : 38.0,
          tooltip: tooltip,
          onPressed: enabled ? () => _openGlassMenu(triggerContext) : null,
          icon: icon ?? const Icon(Icons.more_vert),
        );
      },
    );
  }
}

enum LiquidGlassButtonVariant { primary, tonal, outlined, text }

/// Adaptive capsule button rendering as optical Liquid Glass on mobile
/// Liquid Glass mode and Material button variants otherwise.
class LiquidGlassActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget? icon;
  final Widget label;
  final LiquidGlassButtonVariant variant;
  final EdgeInsetsGeometry padding;

  const LiquidGlassActionButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.variant = LiquidGlassButtonVariant.primary,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
  });

  const LiquidGlassActionButton.primary({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
  }) : variant = LiquidGlassButtonVariant.primary;

  const LiquidGlassActionButton.tonal({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
  }) : variant = LiquidGlassButtonVariant.tonal;

  const LiquidGlassActionButton.outlined({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
  }) : variant = LiquidGlassButtonVariant.outlined;

  const LiquidGlassActionButton.text({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
  }) : variant = LiquidGlassButtonVariant.text;

  @override
  Widget build(BuildContext context) {
    if (!_useMobileLiquidGlass(context)) {
      switch (variant) {
        case LiquidGlassButtonVariant.primary:
          return icon != null
              ? FilledButton.icon(onPressed: onPressed, icon: icon!, label: label)
              : FilledButton(onPressed: onPressed, child: label);
        case LiquidGlassButtonVariant.tonal:
          return icon != null
              ? FilledButton.tonalIcon(
                  onPressed: onPressed,
                  icon: icon!,
                  label: label,
                )
              : FilledButton.tonal(onPressed: onPressed, child: label);
        case LiquidGlassButtonVariant.outlined:
          return icon != null
              ? OutlinedButton.icon(
                  onPressed: onPressed,
                  icon: icon!,
                  label: label,
                )
              : OutlinedButton(onPressed: onPressed, child: label);
        case LiquidGlassButtonVariant.text:
          return icon != null
              ? TextButton.icon(onPressed: onPressed, icon: icon!, label: label)
              : TextButton(onPressed: onPressed, child: label);
      }
    }

    final colorScheme = Theme.of(context).colorScheme;
    final bool enabled = onPressed != null;

    Color tint;
    Color fg;
    switch (variant) {
      case LiquidGlassButtonVariant.primary:
        tint = AppTheme.frostedGlassAccent(
          context,
          colorScheme.primary,
          lightAlpha: 0.24,
          darkAlpha: 0.36,
        );
        fg = colorScheme.primary;
        break;
      case LiquidGlassButtonVariant.tonal:
        tint = AppTheme.frostedGlassAccent(
          context,
          colorScheme.primary,
          lightAlpha: 0.14,
          darkAlpha: 0.22,
        );
        fg = colorScheme.primary;
        break;
      case LiquidGlassButtonVariant.outlined:
        tint = AppTheme.frostedGlassBase(context);
        fg = colorScheme.onSurface;
        break;
      case LiquidGlassButtonVariant.text:
        tint = AppTheme.frostedGlassBase(context);
        fg = colorScheme.primary;
        break;
    }

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[icon!, const SizedBox(width: 8)],
        Flexible(child: label),
      ],
    );

    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: LiquidGlassContainer(
        borderRadius: BorderRadius.circular(999),
        blurSigma: 1.8,
        refractionStrength: 20.0,
        bezelWidth: 12.0,
        chromaticAberration: 1.8,
        tintColor: tint,
        touch: enabled
            ? const lge.LiquidGlassTouch.flexing(
                lge.LiquidGlassFlex(holdScale: 0.05, tapScale: 0.07, stretch: 9),
              )
            : null,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onPressed,
          child: Padding(
            padding: padding,
            child: DefaultTextStyle.merge(
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: fg, size: 18),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Adaptive slider using `lge.LiquidGlassSlider` under mobile Liquid Glass
/// mode and standard Material [Slider] otherwise.
class LiquidGlassSliderControl extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final Color? activeColor;

  const LiquidGlassSliderControl({
    super.key,
    required this.value,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.activeColor,
  });

  double _snap(double raw) {
    final clamped = raw.clamp(min, max);
    if (divisions == null || divisions! <= 0 || max <= min) return clamped;
    final step = (max - min) / divisions!;
    final index = ((clamped - min) / step).round();
    return (min + index * step).clamp(min, max);
  }

  @override
  Widget build(BuildContext context) {
    final quality = AppTheme.liquidGlassQualityOf(context);
    if (!_useMobileLiquidGlass(context) ||
        quality == LiquidGlassQuality.lowPower) {
      return Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        activeColor: activeColor,
        onChanged: onChanged,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color resolvedActive = activeColor ?? colorScheme.primary;
    final Color inactiveColor = isDark
        ? Colors.white.withValues(alpha: 0.18)
        : Colors.black.withValues(alpha: 0.10);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth.isFinite
            ? math.max(80.0, constraints.maxWidth)
            : 220.0;
        final double safeMax = max > min ? max : min + 1.0;
        return Opacity(
          opacity: onChanged != null ? 1.0 : 0.45,
          child: IgnorePointer(
            ignoring: onChanged == null,
            child: lge.LiquidGlassSlider(
              width: width,
              height: 36,
              value: value.clamp(min, safeMax),
              minimumValue: min,
              maximumValue: safeMax,
              activeColor: resolvedActive,
              inactiveColor: inactiveColor,
              pixelRatio: quality == LiquidGlassQuality.high ? 1.0 : 0.75,
              onChanged: (v) => onChanged?.call(_snap(v)),
              onChangeStart: (v) => onChangeStart?.call(_snap(v)),
              onChangeEnd: (v) => onChangeEnd?.call(_snap(v)),
            ),
          ),
        );
      },
    );
  }
}

/// Adaptive capsule segmented switcher built with [LiquidGlassContainer] on
/// mobile Liquid Glass mode and Material [SegmentedButton] otherwise.
class LiquidGlassSegmentedControl<T> extends StatelessWidget {
  final List<({T value, String label})> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  const LiquidGlassSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (!_useMobileLiquidGlass(context)) {
      return SegmentedButton<T>(
        segments: segments
            .map(
              (s) => ButtonSegment<T>(value: s.value, label: Text(s.label)),
            )
            .toList(),
        selected: {selected},
        onSelectionChanged: (selection) => onChanged(selection.first),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return LiquidGlassContainer(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(4),
      blurSigma: 5.5,
      refractionStrength: 16.0,
      bezelWidth: 12.0,
      chromaticAberration: 1.6,
      tintColor: AppTheme.frostedGlassBase(context),
      child: Row(
        children: segments.map((s) {
          final isSelected = s.value == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(s.value),
              child: isSelected
                  ? LiquidGlassContainer(
                      borderRadius: BorderRadius.circular(20),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      blurSigma: 4.5,
                      refractionStrength: 16.0,
                      bezelWidth: 10.0,
                      tintColor: AppTheme.frostedGlassAccent(
                        context,
                        colorScheme.primary,
                        lightAlpha: 0.18,
                        darkAlpha: 0.30,
                      ),
                      touch: const lge.LiquidGlassTouch.flexing(
                        lge.LiquidGlassFlex(
                          holdScale: 0.04,
                          tapScale: 0.05,
                          stretch: 6,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          s.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Center(
                        child: Text(
                          s.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Dialog wrapper rendering as an optical [LiquidGlassContainer] under mobile
/// Liquid Glass mode and a Material [Dialog] otherwise.
class LiquidGlassDialogCard extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final double? maxHeight;
  final EdgeInsetsGeometry padding;

  const LiquidGlassDialogCard({
    super.key,
    required this.child,
    this.maxWidth = 380,
    this.maxHeight,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    if (!_useMobileLiquidGlass(context)) {
      return Dialog(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: maxHeight ?? double.infinity,
          ),
          child: Padding(padding: padding, child: child),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: maxHeight ?? double.infinity,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: LiquidGlassContainer(
              borderRadius: BorderRadius.circular(28),
              highContrastScrim: true,
              elevated: true,
              blurSigma: 3.4,
              refractionStrength: 22.0,
              bezelWidth: 16.0,
              chromaticAberration: 2.2,
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Presents a dialog using [ScaleTransition] (no Fade layer so live optical
/// glass refraction keeps running throughout the transition) on mobile Liquid
/// Glass mode, or standard [showDialog] otherwise.
Future<T?> showAdaptiveAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) {
  if (!_useMobileLiquidGlass(context)) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      builder: builder,
    );
  }

  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRootNavigator).context,
  );

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black.withValues(alpha: 0.36),
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    useRootNavigator: useRootNavigator,
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return SafeArea(child: themes.wrap(builder(dialogContext)));
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final CurvedAnimation curved = CurvedAnimation(
        parent: animation,
        curve: const Cubic(0.16, 1.0, 0.3, 1.0),
        reverseCurve: const Cubic(0.7, 0.0, 0.84, 0.0),
      );
      return ScaleTransition(
        scale: Tween<double>(begin: 0.86, end: 1.0).animate(curved),
        child: child,
      );
    },
  );
}

/// Presents a concise confirmation or info dialog with [LiquidGlassDialogCard]
/// and [LiquidGlassActionButton]s on mobile Liquid Glass mode, or standard
/// [AlertDialog] otherwise.
Future<bool?> showAdaptiveConfirmDialog({
  required BuildContext context,
  required Widget title,
  required Widget content,
  required List<Widget> Function(BuildContext dialogContext) actionsBuilder,
  bool barrierDismissible = true,
}) {
  return showAdaptiveAppDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) {
      if (!_useMobileLiquidGlass(dialogContext)) {
        return AlertDialog(
          title: title,
          content: content,
          actions: actionsBuilder(dialogContext),
        );
      }

      return LiquidGlassDialogCard(
        maxWidth: 360,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DefaultTextStyle.merge(
              style: Theme.of(dialogContext).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
              child: title,
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: DefaultTextStyle.merge(
                  style: Theme.of(dialogContext).textTheme.bodyMedium,
                  child: content,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: actionsBuilder(dialogContext),
            ),
          ],
        ),
      );
    },
  );
}
