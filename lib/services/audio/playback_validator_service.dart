import 'dart:async';
import 'package:utopia_music/connection/utils/api.dart';
import 'package:utopia_music/connection/utils/request.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/services/database_service.dart';
import 'package:utopia_music/utils/log.dart';

const String _tag = "PLAYBACK_VALIDATOR";

enum PlaybackValidationStatus { valid, invalid, unknown }

enum PlaybackInvalidCategory { charging, regionLocked, deleted, unknown }

class PlaybackValidationResult {
  final PlaybackValidationStatus status;
  final PlaybackInvalidCategory? category;
  final String? reason;

  const PlaybackValidationResult(
    this.status, {
    this.category,
    this.reason,
  });

  bool get isInvalid => status == PlaybackValidationStatus.invalid;

  /// Only permanently deleted/unavailable resources should be removed from the
  /// queue; charging and region-locked tracks are account/network-dependent so
  /// we skip them without deleting them.
  bool get shouldRemoveFromQueue =>
      isInvalid && category == PlaybackInvalidCategory.deleted;

  String describeForUser(String title) {
    final label = title.isNotEmpty ? '「$title」' : '当前曲目';
    switch (category) {
      case PlaybackInvalidCategory.charging:
        return '$label为充电专属视频，未解锁已自动跳过';
      case PlaybackInvalidCategory.regionLocked:
        return '$label受地区限制，当前地区无法播放，已自动跳过';
      case PlaybackInvalidCategory.deleted:
        return '$label已删除或失效，已自动跳过并清理';
      case PlaybackInvalidCategory.unknown:
      case null:
        return '$label无法播放，已自动跳过';
    }
  }
}

class _CacheEntry {
  final PlaybackValidationResult result;
  final DateTime expiresAt;

  _CacheEntry(this.result, this.expiresAt);
}

/// Validates upcoming tracks one-by-one through a serialized throttled queue
/// to detect genuinely unplayable resources (404 / copyright / paid courses /
/// unpurchased charging-exclusive videos) without flooding Bilibili APIs or
/// tripping risk control.
class PlaybackValidatorService {
  static final PlaybackValidatorService _instance =
      PlaybackValidatorService._internal();
  factory PlaybackValidatorService() => _instance;
  PlaybackValidatorService._internal();

  static const Duration _cacheTtl = Duration(minutes: 15);
  static const Duration _minProbeGap = Duration(milliseconds: 650);
  static const int _maxCacheEntries = 200;

  // Bilibili terminal error codes indicating removed, invisible, region-locked,
  // paid/course-restricted, or charging-locked resources.
  static const Set<int> _terminalDetailCodes = {
    -404,
    -403,
    -400,
    62002,
    62004,
    62012,
  };

  static const Set<int> _terminalPlayUrlCodes = {
    -404,
    -403,
    -688,
    -689,
    -10403,
    62002,
    62004,
    87007,
    87008,
  };

  /// Classifies a Bilibili API error code/message into one of the three
  /// user-facing invalid-resource categories (charging, region-locked, deleted).
  static PlaybackInvalidCategory classifyError(int code, String? message) {
    final msg = (message ?? '').toLowerCase();
    if (code == 87007 ||
        code == 87008 ||
        msg.contains('充电') ||
        msg.contains('upower') ||
        msg.contains('付费')) {
      return PlaybackInvalidCategory.charging;
    }
    if (code == -688 ||
        code == -10403 ||
        msg.contains('地区') ||
        msg.contains('区域') ||
        msg.contains('仅限') ||
        msg.contains('region') ||
        msg.contains('area') ||
        msg.contains('geo')) {
      return PlaybackInvalidCategory.regionLocked;
    }
    if (code == -404 ||
        code == -689 ||
        code == 62002 ||
        code == 62004 ||
        code == 62012 ||
        msg.contains('删除') ||
        msg.contains('失效') ||
        msg.contains('版权') ||
        msg.contains('不见了')) {
      return PlaybackInvalidCategory.deleted;
    }
    return PlaybackInvalidCategory.unknown;
  }

  final Map<String, _CacheEntry> _cache = {};
  final Map<String, Future<PlaybackValidationResult>> _inFlight = {};
  Future<void> _queueTail = Future.value();
  DateTime _lastProbeAt = DateTime.fromMillisecondsSinceEpoch(0);

  String _cacheKey(Song song) => '${song.bvid}_${song.cid}';

  void clearCache() {
    _cache.clear();
  }

  /// Validates [song] using the local download index, TTL cache, and a
  /// single-flight throttled probe queue.
  Future<PlaybackValidationResult> validateSong(Song song) async {
    if (song.bvid.isEmpty) {
      return const PlaybackValidationResult(
        PlaybackValidationStatus.invalid,
        reason: 'empty_bvid',
      );
    }

    final downloaded = await DatabaseService().isDownloaded(
      song.bvid,
      song.cid,
    );
    if (downloaded) {
      return const PlaybackValidationResult(PlaybackValidationStatus.valid);
    }

    final key = _cacheKey(song);
    final cached = _cache[key];
    if (cached != null) {
      if (DateTime.now().isBefore(cached.expiresAt)) {
        return cached.result;
      }
      _cache.remove(key);
    }

    final existing = _inFlight[key];
    if (existing != null) {
      return existing;
    }

    final completer = Completer<PlaybackValidationResult>();
    _inFlight[key] = completer.future;

    _queueTail = _queueTail.then((_) async {
      try {
        final result = await _throttledProbe(song);
        if (result.status != PlaybackValidationStatus.unknown) {
          if (_cache.length >= _maxCacheEntries) {
            _cache.remove(_cache.keys.first);
          }
          _cache[key] = _CacheEntry(result, DateTime.now().add(_cacheTtl));
        }
        completer.complete(result);
      } catch (e) {
        Log.w(_tag, 'Probe failed safely for ${song.bvid}: $e');
        completer.complete(
          const PlaybackValidationResult(PlaybackValidationStatus.unknown),
        );
      } finally {
        _inFlight.remove(key);
      }
    });

    return completer.future;
  }

  Future<void> _respectRateLimit() async {
    final elapsed = DateTime.now().difference(_lastProbeAt);
    if (elapsed < _minProbeGap) {
      await Future.delayed(_minProbeGap - elapsed);
    }
    _lastProbeAt = DateTime.now();
  }

  Future<PlaybackValidationResult> _throttledProbe(Song song) async {
    await _respectRateLimit();

    dynamic viewResp;
    try {
      viewResp = await Request().get(
        Api.urlVideoDetail,
        baseUrl: Api.urlBase,
        params: {'bvid': song.bvid},
        suppressErrorDialog: true,
      );
    } catch (_) {
      return const PlaybackValidationResult(PlaybackValidationStatus.unknown);
    }

    if (viewResp is! Map) {
      return const PlaybackValidationResult(PlaybackValidationStatus.unknown);
    }

    final int viewCode = viewResp['code'] is int ? viewResp['code'] as int : 0;
    final String viewMsg = viewResp['message']?.toString() ?? '';
    if (viewCode != 0) {
      if (_terminalDetailCodes.contains(viewCode)) {
        return PlaybackValidationResult(
          PlaybackValidationStatus.invalid,
          category: classifyError(viewCode, viewMsg),
          reason: 'view_code_$viewCode',
        );
      }
      return const PlaybackValidationResult(PlaybackValidationStatus.unknown);
    }

    final detail = viewResp['data'];
    if (detail is! Map) {
      return const PlaybackValidationResult(PlaybackValidationStatus.unknown);
    }

    final int state = detail['state'] is int ? detail['state'] as int : 0;
    if (state < 0) {
      return PlaybackValidationResult(
        PlaybackValidationStatus.invalid,
        category: PlaybackInvalidCategory.deleted,
        reason: 'video_state_$state',
      );
    }

    final redirectUrl = detail['redirect_url']?.toString() ?? '';
    final rights = detail['rights'] is Map ? detail['rights'] as Map : const {};
    final bool isUgcPay = rights['ugc_pay'] == 1;
    final bool isArcPay = rights['arc_pay'] == 1;
    final bool isCharging = detail['is_upower_exclusive'] == true;
    final bool isChargingPlayable = detail['is_upower_play'] == true;
    final bool isCourseRedirect = redirectUrl.contains('cheese');

    int resolvedCid = song.cid;
    if (resolvedCid == 0 && detail['cid'] is int) {
      resolvedCid = detail['cid'] as int;
    }

    if (resolvedCid == 0) {
      return const PlaybackValidationResult(PlaybackValidationStatus.unknown);
    }

    // Check playurl for charging videos (to distinguish unlocked supporter
    // videos from locked ones), paid courses/UGC pay, or overseas blocks.
    final bool needsStreamVerification =
        isCharging || isUgcPay || isArcPay || isCourseRedirect;
    if (needsStreamVerification && isCharging && isChargingPlayable) {
      return const PlaybackValidationResult(PlaybackValidationStatus.valid);
    }

    await _respectRateLimit();
    dynamic playResp;
    try {
      playResp = await Request().get(
        Api.urlPlayUrlWbi,
        params: {
          'bvid': song.bvid,
          'cid': resolvedCid,
          'qn': 16,
          'fnval': 4048,
          'fnver': 0,
          'fourk': 0,
        },
        useWbi: true,
        suppressErrorDialog: true,
      );
    } catch (_) {
      return const PlaybackValidationResult(PlaybackValidationStatus.unknown);
    }

    if (playResp is! Map) {
      return const PlaybackValidationResult(PlaybackValidationStatus.unknown);
    }

    final int playCode = playResp['code'] is int ? playResp['code'] as int : 0;
    final String playMsg = playResp['message']?.toString() ?? '';
    if (playCode != 0) {
      if (_terminalPlayUrlCodes.contains(playCode)) {
        return PlaybackValidationResult(
          PlaybackValidationStatus.invalid,
          category: classifyError(playCode, playMsg),
          reason: 'playurl_code_$playCode',
        );
      }
      return const PlaybackValidationResult(PlaybackValidationStatus.unknown);
    }

    final playData = playResp['data'];
    if (playData is! Map) {
      return const PlaybackValidationResult(PlaybackValidationStatus.unknown);
    }

    final bool isPreview =
        playData['is_preview'] == 1 || playData['is_preview'] == true;
    if (isPreview && (isCharging || isUgcPay || isArcPay || isCourseRedirect)) {
      return const PlaybackValidationResult(
        PlaybackValidationStatus.invalid,
        category: PlaybackInvalidCategory.charging,
        reason: 'preview_only_paid_or_charging',
      );
    }

    final dash = playData['dash'];
    final hasAudio = dash is Map &&
        dash['audio'] is List &&
        (dash['audio'] as List).isNotEmpty;
    if (!hasAudio && needsStreamVerification) {
      return PlaybackValidationResult(
        PlaybackValidationStatus.invalid,
        category: isCharging || isUgcPay || isArcPay || isCourseRedirect
            ? PlaybackInvalidCategory.charging
            : PlaybackInvalidCategory.deleted,
        reason: 'no_playable_audio_stream',
      );
    }

    return const PlaybackValidationResult(PlaybackValidationStatus.valid);
  }
}
