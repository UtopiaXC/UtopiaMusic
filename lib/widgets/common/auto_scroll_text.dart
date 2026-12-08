import 'dart:async';
import 'package:flutter/material.dart';

/// A single-line text widget that stays static when it fits and gently scrolls
/// horizontally when overflowing, pausing cleanly at both the start and the end
/// so long titles remain easy to read.
class AutoScrollText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final double velocity;
  final Duration pauseDuration;

  const AutoScrollText({
    super.key,
    required this.text,
    this.style,
    this.textAlign = TextAlign.start,
    this.velocity = 22.0,
    this.pauseDuration = const Duration(milliseconds: 2200),
  });

  @override
  State<AutoScrollText> createState() => _AutoScrollTextState();
}

class _AutoScrollTextState extends State<AutoScrollText> {
  final ScrollController _scrollController = ScrollController();
  Timer? _pauseTimer;
  int _cycleId = 0;
  bool _isOverflowing = false;
  double _lastMaxWidth = -1;
  String _lastText = '';
  TextStyle? _lastStyle;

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
        oldWidget.pauseDuration != widget.pauseDuration) {
      _cancelCycle();
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _lastText = widget.text;
      _lastStyle = widget.style;
      _scheduleCycle();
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
    if (!_isOverflowing) return;
    _cancelCycle();
    final currentCycle = _cycleId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _waitAndScrollForward(currentCycle);
    });
  }

  void _waitAndScrollForward(int cycleId) {
    if (!mounted || _cycleId != cycleId || !_isOverflowing) return;
    _pauseTimer?.cancel();
    _pauseTimer = Timer(widget.pauseDuration, () async {
      if (!mounted || _cycleId != cycleId || !_scrollController.hasClients) {
        return;
      }
      final maxExtent = _scrollController.position.maxScrollExtent;
      if (maxExtent <= 1.0) return;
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
    _pauseTimer?.cancel();
    _pauseTimer = Timer(widget.pauseDuration, () async {
      if (!mounted || _cycleId != cycleId || !_scrollController.hasClients) {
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
      _waitAndScrollForward(cycleId);
    });
  }

  bool _measureOverflow(double maxWidth, TextStyle effectiveStyle) {
    if (!maxWidth.isFinite || maxWidth <= 0 || widget.text.isEmpty) {
      return false;
    }
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: effectiveStyle),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: double.infinity);
    return painter.width > maxWidth + 0.5;
  }

  @override
  Widget build(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context).style;
    final effectiveStyle = defaultStyle.merge(widget.style);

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

        if (!shouldOverflow) {
          _cancelCycle();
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

        return SizedBox(
          width: maxWidth,
          child: ShaderMask(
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
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Text(
                widget.text,
                style: effectiveStyle,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        );
      },
    );
  }
}
