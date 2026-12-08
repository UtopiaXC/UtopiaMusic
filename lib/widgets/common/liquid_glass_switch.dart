import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:utopia_music/theme/app_theme.dart';
import 'package:utopia_music/theme/fluent_theme.dart';

/// iOS 26 Liquid Glass toggle switch.
///
/// Resting state shows a sleek elongated white capsule thumb on a vivid green
/// (`#34C759`) or translucent track. While pressed or dragged, the thumb expands
/// slightly beyond the track edges and morphs into a crystal-clear refractive
/// [LiquidGlass.withOwnLayer] droplet showing the track refracting underneath.
class LiquidGlassSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const LiquidGlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<LiquidGlassSwitch> createState() => _LiquidGlassSwitchState();
}

class _LiquidGlassSwitchState extends State<LiquidGlassSwitch>
    with TickerProviderStateMixin {
  static const double _trackWidth = 58.0;
  static const double _trackHeight = 28.0;
  static const double _restThumbWidth = 34.0;
  static const double _restThumbHeight = 24.0;
  static const double _activeThumbWidth = 42.0;
  static const double _activeThumbHeight = 31.0;

  late final AnimationController _posController;
  late final AnimationController _pressController;
  double? _dragPos;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _posController = AnimationController(
      vsync: this,
      value: widget.value ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 220),
    );
    _pressController = AnimationController(
      vsync: this,
      value: 0.0,
      duration: const Duration(milliseconds: 160),
    );
  }

  @override
  void didUpdateWidget(covariant LiquidGlassSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_isDragging) {
      _posController.animateTo(
        widget.value ? 1.0 : 0.0,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _posController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onChanged != null;

  void _setPressed(bool pressed) {
    if (!_enabled) return;
    if (pressed) {
      _pressController.forward();
    } else {
      _pressController.reverse();
    }
  }

  void _handleTap() {
    if (!_enabled) return;
    widget.onChanged!(!widget.value);
  }

  void _handleDragStart(DragStartDetails details) {
    if (!_enabled) return;
    _isDragging = true;
    _dragPos = _posController.value;
    _setPressed(true);
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_enabled || !_isDragging) return;
    final usableTravel = _trackWidth - _restThumbWidth - 4.0;
    final delta = details.delta.dx / usableTravel;
    setState(() {
      _dragPos = ((_dragPos ?? _posController.value) + delta).clamp(0.0, 1.0);
      _posController.value = _dragPos!;
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_enabled || !_isDragging) return;
    final current = _dragPos ?? _posController.value;
    final velocityX = details.primaryVelocity ?? 0.0;
    final bool nextValue;
    if (velocityX.abs() > 150) {
      nextValue = velocityX > 0;
    } else {
      nextValue = current >= 0.5;
    }
    _isDragging = false;
    _dragPos = null;
    _setPressed(false);
    if (nextValue != widget.value) {
      widget.onChanged!(nextValue);
    } else {
      _posController.animateTo(
        widget.value ? 1.0 : 0.0,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool supportsShader = ui.ImageFilter.isShaderFilterSupported;

    final Color offTrack = isDark
        ? Colors.white.withValues(alpha: 0.20)
        : Colors.black.withValues(alpha: 0.14);
    const Color onTrack = Color(0xFF34C759);

    return Semantics(
      toggled: widget.value,
      enabled: _enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onHorizontalDragStart: _handleDragStart,
        onHorizontalDragUpdate: _handleDragUpdate,
        onHorizontalDragEnd: _handleDragEnd,
        onHorizontalDragCancel: () {
          _isDragging = false;
          _dragPos = null;
          _setPressed(false);
          _posController.animateTo(
            widget.value ? 1.0 : 0.0,
            curve: Curves.easeOutCubic,
          );
        },
        child: Opacity(
          opacity: _enabled ? 1.0 : 0.45,
          child: AnimatedBuilder(
            animation: Listenable.merge([_posController, _pressController]),
            builder: (context, _) {
              final double posT = _posController.value;
              final double pressT = Curves.easeOutCubic.transform(
                _pressController.value,
              );

              final double thumbWidth = ui.lerpDouble(
                _restThumbWidth,
                _activeThumbWidth,
                pressT,
              )!;
              final double thumbHeight = ui.lerpDouble(
                _restThumbHeight,
                _activeThumbHeight,
                pressT,
              )!;

              final Color trackColor = Color.lerp(offTrack, onTrack, posT)!;
              final double minLeft = ui.lerpDouble(2.0, -3.0, pressT)!;
              final double maxLeft =
                  _trackWidth - thumbWidth - ui.lerpDouble(2.0, -3.0, pressT)!;
              final double left = ui.lerpDouble(minLeft, maxLeft, posT)!;
              final double top = (_trackHeight - thumbHeight) / 2.0;

              final double whiteOpacity = (1.0 - pressT * 0.88).clamp(0.12, 1.0);
              final BorderRadius thumbRadius = BorderRadius.circular(
                thumbHeight / 2.0,
              );

              final Widget thumbCore = Container(
                width: thumbWidth,
                height: thumbHeight,
                decoration: BoxDecoration(
                  borderRadius: thumbRadius,
                  color: Colors.white.withValues(alpha: whiteOpacity),
                  border: Border.all(
                    color: Colors.white.withValues(
                      alpha: ui.lerpDouble(0.85, 0.72, pressT)!,
                    ),
                    width: ui.lerpDouble(0.5, 1.1, pressT)!,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: ui.lerpDouble(0.18, 0.24, pressT)!,
                      ),
                      blurRadius: ui.lerpDouble(6.0, 12.0, pressT)!,
                      offset: Offset(0, ui.lerpDouble(2.0, 3.0, pressT)!),
                    ),
                  ],
                ),
              );

              final Widget thumbWidget = pressT > 0.05
                  ? LiquidGlass.withOwnLayer(
                      fake: !supportsShader,
                      shape: LiquidRoundedSuperellipse(
                        borderRadius: thumbHeight / 2.0,
                      ),
                      settings: LiquidGlassSettings(
                        frost: 0.5,
                        refractionHeight: 22.0 * pressT,
                        refractionAmount: 55.0 * pressT,
                        dispersion: 0.25 * pressT,
                        highlight: 0.85,
                      ),
                      appearance: LiquidGlassAppearance(
                        tint: Colors.white.withValues(alpha: 0.08),
                      ),
                      child: thumbCore,
                    )
                  : thumbCore;

              return SizedBox(
                width: _trackWidth,
                height: _trackHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: _trackWidth,
                      height: _trackHeight,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(_trackHeight / 2.0),
                        color: trackColor,
                      ),
                    ),
                    Positioned(left: left, top: top, child: thumbWidget),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Drop-in replacement for [SwitchListTile] that renders the iOS 26
/// [LiquidGlassSwitch] when Liquid Glass theme is active and falls back to
/// standard Material [SwitchListTile] otherwise.
class LiquidGlassSwitchListTile extends StatelessWidget {
  final Widget? title;
  final Widget? subtitle;
  final Widget? secondary;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final EdgeInsetsGeometry? contentPadding;
  final bool? dense;

  const LiquidGlassSwitchListTile({
    super.key,
    this.title,
    this.subtitle,
    this.secondary,
    required this.value,
    required this.onChanged,
    this.contentPadding,
    this.dense,
  });

  @override
  Widget build(BuildContext context) {
    if (FluentTheme.isFluent(context)) {
      final fluent = FluentTheme.of(context);
      return InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        borderRadius: BorderRadius.circular(fluent.radiusMedium),
        child: Padding(
          padding:
              contentPadding ??
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (secondary != null) ...[secondary!, const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null)
                      DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: fluent.textPrimary,
                        ),
                        child: title!,
                      ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: 12,
                          color: fluent.textSecondary,
                        ),
                        child: subtitle!,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      );
    }
    if (!AppTheme.isLiquidGlass(context)) {
      return SwitchListTile(
        title: title,
        subtitle: subtitle,
        secondary: secondary,
        value: value,
        onChanged: onChanged,
        contentPadding: contentPadding,
        dense: dense,
      );
    }

    return ListTile(
      leading: secondary,
      title: title,
      subtitle: subtitle,
      contentPadding: contentPadding,
      dense: dense,
      trailing: LiquidGlassSwitch(value: value, onChanged: onChanged),
      onTap: onChanged == null ? null : () => onChanged!(!value),
    );
  }
}
