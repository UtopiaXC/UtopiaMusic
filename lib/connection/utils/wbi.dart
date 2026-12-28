import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/connection/utils/api.dart';
import 'package:utopia_music/connection/utils/request.dart';
import 'package:utopia_music/utils/log.dart';

const String _tag = "WBI_UTIL";

class WbiUtil {
  static const String _imgKeyPref = 'wbi_img_key';
  static const String _subKeyPref = 'wbi_sub_key';
  static const String _updatedAtPref = 'wbi_updated_at';

  static String? _imgKey;
  static String? _subKey;
  static DateTime? _lastRefreshTime;
  static DateTime? _cooldownUntil;
  static bool _loadedFromDisk = false;

  static const Duration _keyValidDuration = Duration(minutes: 30);
  static const Duration _failCooldown = Duration(seconds: 30);

  static Completer<void>? _refreshCompleter;

  static const List<int> _mixinKeyEncTab = [
    46,
    47,
    18,
    2,
    53,
    8,
    23,
    32,
    15,
    50,
    10,
    31,
    58,
    3,
    45,
    35,
    27,
    43,
    5,
    49,
    33,
    9,
    42,
    19,
    29,
    28,
    14,
    39,
    12,
    38,
    41,
    13,
    37,
    48,
    7,
    16,
    24,
    55,
    40,
    61,
    26,
    17,
    0,
    1,
    60,
    51,
    30,
    4,
    22,
    25,
    54,
    21,
    56,
    59,
    6,
    63,
    57,
    62,
    11,
    36,
    20,
    34,
    44,
    52,
  ];

  static bool _isKeyExpired() {
    if (_imgKey == null || _subKey == null || _lastRefreshTime == null) {
      return true;
    }
    return DateTime.now().difference(_lastRefreshTime!) > _keyValidDuration;
  }

  static Future<void> _loadCachedKeysIfNeeded() async {
    if (_loadedFromDisk) return;
    _loadedFromDisk = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final img = prefs.getString(_imgKeyPref);
      final sub = prefs.getString(_subKeyPref);
      final ts = prefs.getInt(_updatedAtPref);
      if (img != null &&
          img.isNotEmpty &&
          sub != null &&
          sub.isNotEmpty &&
          ts != null) {
        final updatedAt = DateTime.fromMillisecondsSinceEpoch(ts);
        if (DateTime.now().difference(updatedAt) <= _keyValidDuration) {
          _imgKey = img;
          _subKey = sub;
          _lastRefreshTime = updatedAt;
        }
      }
    } catch (_) {}
  }

  static Future<void> _persistKeys(String img, String sub, DateTime ts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_imgKeyPref, img);
      await prefs.setString(_subKeyPref, sub);
      await prefs.setInt(_updatedAtPref, ts.millisecondsSinceEpoch);
    } catch (_) {}
  }

  static Future<void> _clearPersistedKeys() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_imgKeyPref);
      await prefs.remove(_subKeyPref);
      await prefs.remove(_updatedAtPref);
    } catch (_) {}
  }

  static Future<Map<String, dynamic>> signParams(
    Map<String, dynamic> params,
  ) async {
    await _ensureKeys();
    if (_imgKey == null || _subKey == null) {
      Log.w(_tag, "WBI keys missing, request may fail.");
      return params;
    }
    return _encWbi(params, _imgKey!, _subKey!);
  }

  /// Exposes deterministic WBI encoding for tests without triggering network IO.
  @visibleForTesting
  static Map<String, dynamic> encodeWbiForTest(
    Map<String, dynamic> params,
    String imgKey,
    String subKey, {
    int? timestamp,
  }) {
    return _encWbi(params, imgKey, subKey, timestamp: timestamp);
  }

  static Future<void> _ensureKeys({bool force = false}) async {
    if (!force) {
      await _loadCachedKeysIfNeeded();
      if (!_isKeyExpired()) {
        return;
      }
      final cooldown = _cooldownUntil;
      if (cooldown != null && DateTime.now().isBefore(cooldown)) {
        return;
      }
    }

    final pending = _refreshCompleter;
    if (pending != null) {
      await pending.future;
      return;
    }

    final completer = Completer<void>();
    _refreshCompleter = completer;

    try {
      await _fetchKeys();
      _cooldownUntil = null;
    } catch (e) {
      _cooldownUntil = DateTime.now().add(_failCooldown);
      Log.w(_tag, "Failed to fetch WBI keys (cooldown 30s): $e");
    } finally {
      _refreshCompleter = null;
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }

  static Future<void> _fetchKeys() async {
    final data = await Request().get(
      Api.urlNav,
      baseUrl: Api.urlBase,
      suppressErrorDialog: true,
    );

    if (data is Map &&
        data['data'] is Map &&
        data['data']['wbi_img'] is Map) {
      final wbiImg = data['data']['wbi_img'] as Map;
      final imgUrl = wbiImg['img_url']?.toString() ?? '';
      final subUrl = wbiImg['sub_url']?.toString() ?? '';
      if (imgUrl.isEmpty || subUrl.isEmpty) {
        throw Exception("Empty WBI URLs");
      }

      final now = DateTime.now();
      final imgKey = imgUrl.split('/').last.split('.').first;
      final subKey = subUrl.split('/').last.split('.').first;
      _imgKey = imgKey;
      _subKey = subKey;
      _lastRefreshTime = now;
      await _persistKeys(imgKey, subKey, now);

      Log.i(_tag, "WBI Keys refreshed successfully");
    } else {
      throw Exception("Invalid WBI response");
    }
  }

  static Future<void> invalidateKeys() async {
    Log.i(_tag, "Invalidating WBI keys...");
    _imgKey = null;
    _subKey = null;
    _lastRefreshTime = null;
    _cooldownUntil = null;
    await _clearPersistedKeys();
    await _ensureKeys(force: true);
  }

  static Future<void> preRefresh() async {
    if (_isKeyExpired()) {
      Log.i(_tag, "Pre-refreshing WBI keys...");
      await _ensureKeys(force: true);
    }
  }

  static Future<void> periodicRefresh() async {
    if (_lastRefreshTime != null) {
      final elapsed = DateTime.now().difference(_lastRefreshTime!);
      final remaining = _keyValidDuration - elapsed;
      if (remaining < const Duration(minutes: 5)) {
        Log.i(_tag, "WBI keys expiring soon, refreshing...");
        await _ensureKeys(force: true);
      }
    }
  }

  static String _getMixinKey(String orig) {
    String result = '';
    for (int i in _mixinKeyEncTab) {
      if (i < orig.length) {
        result += orig[i];
      }
    }
    return result.substring(0, 32);
  }

  static Map<String, dynamic> _encWbi(
    Map<String, dynamic> params,
    String imgKey,
    String subKey, {
    int? timestamp,
  }) {
    final mixinKey = _getMixinKey(imgKey + subKey);
    final currTime = timestamp ?? (DateTime.now().millisecondsSinceEpoch ~/ 1000);
    final newParams = Map<String, dynamic>.from(params);
    newParams['wts'] = currTime;
    final sortedKeys = newParams.keys.toList()..sort();
    final filteredParams = <String, String>{};
    for (var k in sortedKeys) {
      final value = newParams[k].toString();
      final filteredValue = value.replaceAll(RegExp(r"[!'()*]"), "");
      filteredParams[k] = filteredValue;
    }
    final query = sortedKeys
        .map(
          (k) => '${Uri.encodeComponent(k)}=${Uri.encodeComponent(filteredParams[k]!)}',
        )
        .join('&');
    final wbiSign = md5.convert(utf8.encode(query + mixinKey)).toString();
    newParams['w_rid'] = wbiSign;
    return newParams;
  }
}
