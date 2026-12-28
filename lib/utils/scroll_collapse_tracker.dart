import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Propagates the floating top-header inset down to scrollable lists inside
/// Discover / Library so items start cleanly below the expanded floating bar
/// while scrolling right behind the transparent header area.
class FloatingHeaderInset extends InheritedWidget {
  final double topInset;

  const FloatingHeaderInset({
    super.key,
    required this.topInset,
    required super.child,
  });

  static double of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<FloatingHeaderInset>()
            ?.topInset ??
        0.0;
  }

  @override
  bool updateShouldNotify(covariant FloatingHeaderInset oldWidget) {
    return oldWidget.topInset != topInset;
  }
}

enum ScrollCollapseAction { none, update, snapToCollapsed, snapToExpanded }

/// Tracks a continuous collapse factor `progress` in `[0.0, 1.0]` driven by
/// vertical [ScrollNotification] events while dragging, and requests a snap to
/// `0.0` or `1.0` when the user releases their finger so bars never stay stuck
/// mid-animation.
class ScrollCollapseTracker {
  final double collapseDistance;
  final double expandThreshold;
  final double expandDistance;
  final double topResetThreshold;
  final double snapThreshold;

  double _progress = 0.0;
  double _upwardAccumulated = 0.0;
  bool _upwardUnlocked = false;
  bool _isDragging = false;
  double _lastDirection = 0.0; // >0 down, <0 up

  ScrollCollapseTracker({
    this.collapseDistance = 240.0,
    this.expandThreshold = 140.0,
    this.expandDistance = 200.0,
    this.topResetThreshold = 8.0,
    this.snapThreshold = 0.35,
  });

  double get progress => _progress;

  bool get isCollapsed => _progress >= 0.9;

  bool get isDragging => _isDragging;

  void reset() {
    _progress = 0.0;
    _upwardAccumulated = 0.0;
    _upwardUnlocked = false;
    _lastDirection = 0.0;
  }

  void setProgress(double value) {
    _progress = value.clamp(0.0, 1.0);
    if (_progress <= 0.0) {
      _upwardAccumulated = 0.0;
      _upwardUnlocked = false;
    }
  }

  /// Processes a vertical [ScrollNotification] and returns whether the caller
  /// should immediately update `controller.value` or snap smoothly to `0`/`1`.
  ScrollCollapseAction handleNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) {
      return ScrollCollapseAction.none;
    }
    final metrics = notification.metrics;

    if (notification is ScrollStartNotification) {
      _isDragging = notification.dragDetails != null;
      return ScrollCollapseAction.none;
    }

    if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.idle) {
        _isDragging = false;
        if (metrics.pixels <= topResetThreshold) {
          if (_progress > 0.0) {
            return ScrollCollapseAction.snapToExpanded;
          }
          return ScrollCollapseAction.none;
        }
        if (_progress > 0.001 && _progress < 0.999) {
          return _resolveSnapTarget();
        }
      }
      return ScrollCollapseAction.none;
    }

    if (notification is ScrollEndNotification) {
      _isDragging = false;
      if (metrics.pixels <= topResetThreshold) {
        if (_progress > 0.0) {
          return ScrollCollapseAction.snapToExpanded;
        }
        return ScrollCollapseAction.none;
      }
      if (_progress > 0.001 && _progress < 0.999) {
        return _resolveSnapTarget();
      }
      return ScrollCollapseAction.none;
    }

    // Immediately restore when back at the very top of the scroll view.
    if (metrics.pixels <= topResetThreshold) {
      final changed = _progress != 0.0;
      reset();
      return changed ? ScrollCollapseAction.snapToExpanded : ScrollCollapseAction.none;
    }

    // Ignore bounce overscroll outside valid bounds.
    if (metrics.pixels < 0 || metrics.pixels > metrics.maxScrollExtent) {
      return ScrollCollapseAction.none;
    }

    if (notification is! ScrollUpdateNotification) {
      return ScrollCollapseAction.none;
    }
    final delta = notification.scrollDelta;
    if (delta == null || delta == 0) return ScrollCollapseAction.none;

    _isDragging = notification.dragDetails != null;
    _lastDirection = delta;

    // On momentum (not dragging), commit smoothly to full collapse/expand.
    if (!_isDragging) {
      if (delta > 0 && _progress < 1.0) {
        return ScrollCollapseAction.snapToCollapsed;
      } else if (delta < 0) {
        final up = -delta;
        if (!_upwardUnlocked) {
          _upwardAccumulated += up;
          if (_upwardAccumulated >= expandThreshold) {
            _upwardUnlocked = true;
            return ScrollCollapseAction.snapToExpanded;
          }
          return ScrollCollapseAction.none;
        }
        if (_progress > 0.0) {
          return ScrollCollapseAction.snapToExpanded;
        }
      }
      return ScrollCollapseAction.none;
    }

    final prev = _progress;
    if (delta > 0) {
      _upwardAccumulated = 0.0;
      _upwardUnlocked = false;
      _progress = (_progress + delta / collapseDistance).clamp(0.0, 1.0);
    } else {
      final up = -delta;
      if (!_upwardUnlocked) {
        _upwardAccumulated += up;
        if (_upwardAccumulated >= expandThreshold) {
          _upwardUnlocked = true;
          final overflow = _upwardAccumulated - expandThreshold;
          if (overflow > 0) {
            _progress = (_progress - overflow / expandDistance).clamp(0.0, 1.0);
          }
        }
      } else {
        _progress = (_progress - up / expandDistance).clamp(0.0, 1.0);
      }
    }

    if (_progress <= 0.0) {
      _upwardAccumulated = 0.0;
      _upwardUnlocked = false;
    }

    return (_progress - prev).abs() > 0.0005
        ? ScrollCollapseAction.update
        : ScrollCollapseAction.none;
  }

  ScrollCollapseAction _resolveSnapTarget() {
    if (_lastDirection > 0 && _progress >= 0.18) {
      return ScrollCollapseAction.snapToCollapsed;
    }
    if (_lastDirection < 0 && _progress <= 0.82) {
      return ScrollCollapseAction.snapToExpanded;
    }
    return _progress >= snapThreshold
        ? ScrollCollapseAction.snapToCollapsed
        : ScrollCollapseAction.snapToExpanded;
  }
}
