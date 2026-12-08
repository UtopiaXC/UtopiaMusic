import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/connection/subtitles/danmaku_api.dart';
import 'package:utopia_music/connection/video/search.dart';
import 'package:utopia_music/models/danmaku.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/utils/log.dart';

const String _tag = "DANMAKU_SERVICE";

/// Central service managing danmaku preloading, LRU caching, local filters,
/// and Bilibili cloud blocklist synchronization.
class DanmakuService extends ChangeNotifier {
  static final DanmakuService _instance = DanmakuService._internal();
  factory DanmakuService() => _instance;
  DanmakuService._internal() {
    _loadPrefs();
  }

  static const int _maxCacheEntries = 8;
  static const String _syncCloudKey = 'dm_sync_cloud_filters';
  static const String _blockScrollKey = 'dm_block_scroll';
  static const String _blockTopKey = 'dm_block_top';
  static const String _blockBottomKey = 'dm_block_bottom';
  static const String _blockColorKey = 'dm_block_color';
  static const String _mergeSameOnScreenKey = 'dm_merge_same_on_screen';
  static const String _localKeywordsKey = 'dm_local_blocked_keywords';
  static const String _localUsersKey = 'dm_local_blocked_users';
  static const String _cloudKeywordsKey = 'dm_cloud_blocked_keywords';
  static const String _cloudRegexesKey = 'dm_cloud_blocked_regexes';
  static const String _cloudUsersKey = 'dm_cloud_blocked_users';

  final DanmakuApi _api = DanmakuApi();
  final SearchApi _searchApi = SearchApi();
  final Map<String, List<DanmakuItem>> _cache = {};
  final Map<String, Future<List<DanmakuItem>>> _inFlight = {};

  bool _prefsLoaded = false;
  bool _syncCloudFilters = true;
  bool _blockScroll = false;
  bool _blockTop = false;
  bool _blockBottom = false;
  bool _blockColor = false;
  bool _mergeSameOnScreen = true;
  List<String> _localKeywords = [];
  List<String> _localUsers = [];
  List<String> _cloudKeywords = [];
  List<String> _cloudRegexes = [];
  List<String> _cloudUsers = [];
  List<RegExp> _compiledCloudRegexes = [];
  bool _isSyncingCloud = false;
  DateTime? _lastCloudSyncAt;

  bool get enableCloudSync => _syncCloudFilters;
  bool get blockScroll => _blockScroll;
  bool get blockTop => _blockTop;
  bool get blockBottom => _blockBottom;
  bool get blockColor => _blockColor;
  bool get mergeSameOnScreen => _mergeSameOnScreen;
  List<String> get localKeywords => List.unmodifiable(_localKeywords);
  List<String> get localUsers => List.unmodifiable(_localUsers);
  List<String> get cloudKeywords => List.unmodifiable(_cloudKeywords);
  List<String> get cloudRegexes => List.unmodifiable(_cloudRegexes);
  List<String> get cloudUsers => List.unmodifiable(_cloudUsers);
  bool get isSyncingCloud => _isSyncingCloud;
  DateTime? get lastCloudSyncAt => _lastCloudSyncAt;

  String _cacheKey(String bvid, int cid) => '${bvid}_$cid';

  List<DanmakuItem>? getCached(String bvid, int cid) {
    final key = _cacheKey(bvid, cid);
    final data = _cache.remove(key);
    if (data != null) {
      _cache[key] = data;
    }
    return data;
  }

  Future<void> ensureInitialized() async {
    if (_prefsLoaded) return;
    await _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _syncCloudFilters = prefs.getBool(_syncCloudKey) ?? true;
      _blockScroll = prefs.getBool(_blockScrollKey) ?? false;
      _blockTop = prefs.getBool(_blockTopKey) ?? false;
      _blockBottom = prefs.getBool(_blockBottomKey) ?? false;
      _blockColor = prefs.getBool(_blockColorKey) ?? false;
      _mergeSameOnScreen = prefs.getBool(_mergeSameOnScreenKey) ?? true;
      _localKeywords = prefs.getStringList(_localKeywordsKey) ?? [];
      _localUsers = prefs.getStringList(_localUsersKey) ?? [];
      _cloudKeywords = prefs.getStringList(_cloudKeywordsKey) ?? [];
      _cloudRegexes = prefs.getStringList(_cloudRegexesKey) ?? [];
      _cloudUsers = prefs.getStringList(_cloudUsersKey) ?? [];
      _rebuildRegexCache();
      _prefsLoaded = true;
      notifyListeners();
    } catch (e) {
      Log.w(_tag, 'Failed to load danmaku filter prefs: $e');
    }
  }

  void _rebuildRegexCache() {
    final compiled = <RegExp>[];
    for (final raw in _cloudRegexes) {
      var pattern = raw;
      if (pattern.length >= 2 &&
          pattern.startsWith('/') &&
          pattern.endsWith('/')) {
        pattern = pattern.substring(1, pattern.length - 1);
      }
      if (pattern.isEmpty) continue;
      try {
        compiled.add(RegExp(pattern, caseSensitive: false));
      } catch (_) {}
    }
    _compiledCloudRegexes = compiled;
  }

  Future<List<DanmakuItem>> loadDanmakus({
    required String bvid,
    required int cid,
  }) async {
    await ensureInitialized();
    final key = _cacheKey(bvid, cid);
    final cached = getCached(bvid, cid);
    if (cached != null) return cached;

    final pending = _inFlight[key];
    if (pending != null) return pending;

    final completer = Completer<List<DanmakuItem>>();
    _inFlight[key] = completer.future;

    () async {
      try {
        int resolvedCid = cid;
        if (resolvedCid == 0 && bvid.isNotEmpty) {
          resolvedCid = await _searchApi.fetchCid(bvid);
        }
        List<DanmakuItem> items = [];
        if (resolvedCid != 0) {
          items = await _api.getDanmaku(resolvedCid);
          items.sort((a, b) => a.time.compareTo(b.time));
        }
        if (items.isNotEmpty) {
          if (_cache.length >= _maxCacheEntries) {
            _cache.remove(_cache.keys.first);
          }
          _cache[key] = items;
          if (resolvedCid != cid) {
            _cache[_cacheKey(bvid, resolvedCid)] = items;
          }
        }
        completer.complete(items);
      } catch (e) {
        Log.w(_tag, 'loadDanmakus error for $key: $e');
        completer.complete([]);
      } finally {
        _inFlight.remove(key);
      }
    }();

    return completer.future;
  }

  /// Preloads danmaku in the background for [song] so switching to the Danmaku
  /// view later has instant mid-flight rendering.
  Future<void> preloadForSong(Song song) async {
    if (song.bvid.isEmpty) return;
    await ensureInitialized();
    unawaited(loadDanmakus(bvid: song.bvid, cid: song.cid));
    if (_syncCloudFilters &&
        (_lastCloudSyncAt == null ||
            DateTime.now().difference(_lastCloudSyncAt!) >
                const Duration(minutes: 30))) {
      unawaited(syncCloudFilters());
    }
  }

  Future<bool> syncCloudFilters({bool force = false}) async {
    if (_isSyncingCloud) return false;
    if (!force &&
        _lastCloudSyncAt != null &&
        DateTime.now().difference(_lastCloudSyncAt!) <
            const Duration(minutes: 5)) {
      return true;
    }
    _isSyncingCloud = true;
    notifyListeners();
    try {
      final rules = await _api.fetchUserFilterRules();
      if (rules == null) {
        return false;
      }
      _cloudKeywords = rules.keywords;
      _cloudRegexes = rules.regexes;
      _cloudUsers = rules.users;
      _lastCloudSyncAt = DateTime.now();
      _rebuildRegexCache();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_cloudKeywordsKey, _cloudKeywords);
      await prefs.setStringList(_cloudRegexesKey, _cloudRegexes);
      await prefs.setStringList(_cloudUsersKey, _cloudUsers);
      return true;
    } finally {
      _isSyncingCloud = false;
      notifyListeners();
    }
  }

  Future<void> setEnableCloudSync(bool value) async {
    _syncCloudFilters = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_syncCloudKey, value);
    if (value) {
      unawaited(syncCloudFilters(force: true));
    }
  }

  Future<void> setMergeSameOnScreen(bool value) async {
    _mergeSameOnScreen = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mergeSameOnScreenKey, value);
  }

  /// Merges identical danmaku contents within a single screen/tick batch,
  /// returning representative items paired with their occurrence count.
  static List<({DanmakuItem item, int count})> mergeBatch(
    List<DanmakuItem> items, {
    bool mergeSame = true,
  }) {
    if (items.isEmpty) return const [];
    if (!mergeSame) {
      return items.map((e) => (item: e, count: 1)).toList(growable: false);
    }
    final byText = <String, ({DanmakuItem item, int count})>{};
    final order = <String>[];
    for (final d in items) {
      final key = d.content.trim();
      final existing = byText[key];
      if (existing != null) {
        byText[key] = (item: existing.item, count: existing.count + 1);
      } else {
        byText[key] = (item: d, count: 1);
        order.add(key);
      }
    }
    return [for (final k in order) byText[k]!];
  }

  Future<void> setTypeFilter({
    bool? scroll,
    bool? top,
    bool? bottom,
    bool? color,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (scroll != null) {
      _blockScroll = scroll;
      await prefs.setBool(_blockScrollKey, scroll);
    }
    if (top != null) {
      _blockTop = top;
      await prefs.setBool(_blockTopKey, top);
    }
    if (bottom != null) {
      _blockBottom = bottom;
      await prefs.setBool(_blockBottomKey, bottom);
    }
    if (color != null) {
      _blockColor = color;
      await prefs.setBool(_blockColorKey, color);
    }
    notifyListeners();
  }

  Future<void> addBlockedKeyword(String keyword) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty || _localKeywords.contains(trimmed)) return;
    _localKeywords = [..._localKeywords, trimmed];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_localKeywordsKey, _localKeywords);
  }

  Future<void> removeBlockedKeyword(String keyword) async {
    _localKeywords = _localKeywords.where((k) => k != keyword).toList();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_localKeywordsKey, _localKeywords);
  }

  Future<void> addBlockedUser(String userHash) async {
    final trimmed = userHash.trim();
    if (trimmed.isEmpty || _localUsers.contains(trimmed)) return;
    _localUsers = [..._localUsers, trimmed];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_localUsersKey, _localUsers);
  }

  Future<void> removeBlockedUser(String userHash) async {
    _localUsers = _localUsers.where((u) => u != userHash).toList();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_localUsersKey, _localUsers);
  }

  List<DanmakuItem> applyFilters(List<DanmakuItem> raw) {
    if (raw.isEmpty) return const [];
    final allKeywords = <String>[
      ..._localKeywords,
      if (_syncCloudFilters) ..._cloudKeywords,
    ].map((e) => e.toLowerCase()).where((e) => e.isNotEmpty).toList();
    final allUsers = <String>{
      ..._localUsers,
      if (_syncCloudFilters) ..._cloudUsers,
    };

    return raw.where((item) {
      final mode = item.mode;
      if (_blockTop && mode == 5) return false;
      if (_blockBottom && mode == 4) return false;
      if (_blockScroll && (mode == 1 || mode == 2 || mode == 3 || mode == 6)) {
        return false;
      }
      if (_blockColor && (item.color & 0xFFFFFF) != 0xFFFFFF) {
        return false;
      }
      if (item.userHash.isNotEmpty && allUsers.contains(item.userHash)) {
        return false;
      }
      final lower = item.content.toLowerCase();
      for (final kw in allKeywords) {
        if (lower.contains(kw)) return false;
      }
      if (_syncCloudFilters) {
        for (final rx in _compiledCloudRegexes) {
          if (rx.hasMatch(item.content)) return false;
        }
      }
      return true;
    }).toList();
  }
}
