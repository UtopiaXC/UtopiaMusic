import 'dart:async';
import 'package:flutter/material.dart';

/// A single-line text widget that stays static when it fits and gently scrolls
/// horizontally when overflowing, pausing cleanly at both the start and the end
/// so long titles remain easy to read.
///
/// To minimize battery drain, scrolling stops after [maxCycles] loops and only
/// allocates a [ShaderMask] layer while actively scrolling.
class AutoScrollText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final double velocity;
  final Duration pauseDuration;
  final int maxCycles;

  const AutoScrollText({
    super.key,
    required this.text,
    this.style,
    this.textAlign = TextAlign.start,
    this.velocity = 22.0,
    this.pauseDuration = const Duration(milliseconds: 2200),
    this.maxCycles = 2,
  });

  @override
  State<AutoScrollText> createState() => _AutoScrollTextState();
}

class _AutoScrollTextState extends State<AutoScrollText> {
  final ScrollController _scrollController = ScrollController();
  Timer? _pauseTimer;
  int _cycleId = 0;
  int _completedCycles = 0;
  bool _isOverflowing = false;
  bool _isActivelyScrolling = false;
  double _lastMaxWidth = -1;
  String _lastText = '';
  TextStyle? _lastStyle;

  String? _measuredText;
  TextStyle? _measuredStyle;
  double _measuredMaxWidth = -1;
  TextScaler? _measuredTextScaler;
  TextDirection? _measuredDirection;
  bool _cachedMeasuredOverflow = false;

  @override
  void initState() {
    super.initState();
    _lastText = widget.text;
    _lastStyle = widget.style;
  }

  @override
  void didUpdateWidget(covariant AutoScrollText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.style != widget.style ||
        oldWidget.velocity != widget.velocity ||
        oldWidget.pauseDuration != widget.pauseDuration ||
        oldWidget.maxCycles != widget.maxCycles) {
      _cancelCycle();
      _completedCycles = 0;
      _isActivelyScrolling = false;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _lastText = widget.text;
      _lastStyle = widget.style;
      if (TickerMode.of(context)) {
        _scheduleCycle();
      }
    }
  }

  @override
  void dispose() {
    _cancelCycle();
    _scrollController.dispose();
    super.dispose();
  }

  void _cancelCycle() {
    _cycleId++;
    _pauseTimer?.cancel();
    _pauseTimer = null;
  }

  void _scheduleCycle() {
    if (!_isOverflowing || _completedCycles >= widget.maxCycles) return;
    _cancelCycle();
    final currentCycle = _cycleId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _waitAndScrollForward(currentCycle);
    });
  }

  void _waitAndScrollForward(int cycleId) {
    if (!mounted || _cycleId != cycleId || !_isOverflowing) return;
    if (_completedCycles >= widget.maxCycles) return;
    if (!TickerMode.of(context)) return;

    _pauseTimer?.cancel();
    _pauseTimer = Timer(widget.pauseDuration, () async {
      if (!mounted ||
          _cycleId != cycleId ||
          !_scrollController.hasClients ||
          !TickerMode.of(context)) {
        return;
      }
      final maxExtent = _scrollController.position.maxScrollExtent;
      if (maxExtent <= 1.0) return;

      if (!_isActivelyScrolling && mounted) {
        setState(() => _isActivelyScrolling = true);
      }

      final ms = ((maxExtent / widget.velocity) * 1000).round().clamp(
        600,
        30000,
      );
      try {
        await _scrollController.animateTo(
          maxExtent,
          duration: Duration(milliseconds: ms),
          curve: Curves.linear,
        );
      } catch (_) {
        return;
      }
      _waitAndScrollBackward(cycleId, ms);
    });
  }

  void _waitAndScrollBackward(int cycleId, int forwardMs) {
    if (!mounted || _cycleId != cycleId || !_isOverflowing) return;
    if (!TickerMode.of(context)) return;

    _pauseTimer?.cancel();
    _pauseTimer = Timer(widget.pauseDuration, () async {
      if (!mounted ||
          _cycleId != cycleId ||
          !_scrollController.hasClients ||
          !TickerMode.of(context)) {
        return;
      }
      final backMs = (forwardMs * 0.45).round().clamp(400, 10000);
      try {
        await _scrollController.animateTo(
          0,
          duration: Duration(milliseconds: backMs),
          curve: Curves.easeOutCubic,
        );
      } catch (_) {
        return;
      }
      _completedCycles++;
      if (_isActivelyScrolling && mounted && _cycleId == cycleId) {
        setState(() => _isActivelyScrolling = false);
      }
      if (_completedCycles < widget.maxCycles) {
        _waitAndScrollForward(cycleId);
      }
    });
  }

  bool _measureOverflow(double maxWidth, TextStyle effectiveStyle) {
    if (!maxWidth.isFinite || maxWidth <= 0 || widget.text.isEmpty) {
      return false;
    }
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    if (_measuredText == widget.text &&
        _measuredStyle == effectiveStyle &&
        (_measuredMaxWidth - maxWidth).abs() <= 0.5 &&
        _measuredTextScaler == scaler &&
        _measuredDirection == direction) {
      return _cachedMeasuredOverflow;
    }
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: effectiveStyle),
      maxLines: 1,
      textDirection: direction,
      textScaler: scaler,
    )..layout(maxWidth: double.infinity);
    _measuredText = widget.text;
    _measuredStyle = effectiveStyle;
    _measuredMaxWidth = maxWidth;
    _measuredTextScaler = scaler;
    _measuredDirection = direction;
    _cachedMeasuredOverflow = painter.width > maxWidth + 0.5;
    return _cachedMeasuredOverflow;
  }

  @override
  Widget build(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context).style;
    final effectiveStyle = defaultStyle.merge(widget.style);
    final bool tickerEnabled = TickerMode.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        if (!maxWidth.isFinite || maxWidth <= 0) {
          return Text(
            widget.text,
            style: effectiveStyle,
            textAlign: widget.textAlign,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        }

        final shouldOverflow = _measureOverflow(maxWidth, effectiveStyle);
        final needsRestart =
            shouldOverflow != _isOverflowing ||
            (maxWidth - _lastMaxWidth).abs() > 1.0 ||
            _lastText != widget.text ||
            _lastStyle != widget.style;

        _isOverflowing = shouldOverflow;
        _lastMaxWidth = maxWidth;
        _lastText = widget.text;
        _lastStyle = widget.style;

        if (!shouldOverflow || !tickerEnabled) {
          _cancelCycle();
          _isActivelyScrolling = false;
          return SizedBox(
            width: maxWidth,
            child: Text(
              widget.text,
              style: effectiveStyle,
              textAlign: widget.textAlign,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }

        if (_completedCycles >= widget.maxCycles) {
          return SizedBox(
            width: maxWidth,
            child: Text(
              widget.text,
              style: effectiveStyle,
              textAlign: widget.textAlign,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }

        if (needsRestart) {
          _scheduleCycle();
        }

        final Widget scrollText = SingleChildScrollView(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: Text(
            widget.text,
            style: effectiveStyle,
            maxLines: 1,
            softWrap: false,
          ),
        );

        return SizedBox(
          width: maxWidth,
          child: _isActivelyScrolling
              ? ShaderMask(
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.transparent,
                        Colors.white,
                        Colors.white,
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.02, 0.94, 1.0],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.dstIn,
                  child: scrollText,
                )
              : scrollText,
        );
      },
    );
  }
}
