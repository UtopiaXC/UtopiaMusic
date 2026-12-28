class Song {
  final String title;
  final String originTitle;
  final String artist;
  final String coverUrl;
  final String lyrics;
  final int colorValue;
  final String bvid;
  final int cid;
  final int? durationSeconds;
  final int? viewCount;
  final int? danmakuCount;
  final bool isFollowed;
  final bool isCharging;

  const Song({
    required this.title,
    String? originTitle,
    required this.artist,
    required this.coverUrl,
    required this.lyrics,
    required this.colorValue,
    required this.bvid,
    required this.cid,
    this.durationSeconds,
    this.viewCount,
    this.danmakuCount,
    this.isFollowed = false,
    this.isCharging = false,
  }) : originTitle = originTitle ?? title;

  /// Detects Bilibili charging-exclusive flags directly from list API JSON
  /// payloads (App `badges`, Web `is_charging_arc` / `is_upower_exclusive`)
  /// with zero extra network requests per video.
  static bool detectChargingFlag(dynamic item) {
    if (item is! Map) return false;
    if (item['is_charging_arc'] == true ||
        item['is_charging_arc'] == 1 ||
        item['is_upower_exclusive'] == true ||
        item['is_upower_exclusive'] == 1) {
      return true;
    }
    final rights = item['rights'];
    if (rights is Map && rights['arc_pay'] == 1) {
      return true;
    }
    final singleBadge = item['badge'];
    if (singleBadge is Map) {
      final text = singleBadge['text']?.toString() ?? '';
      if (text.contains('充电')) return true;
    } else if (singleBadge is String && singleBadge.contains('充电')) {
      return true;
    }
    final badges = item['badges'];
    if (badges is List) {
      for (final b in badges) {
        if (b is Map) {
          final text = b['text']?.toString() ?? '';
          if (text.contains('充电')) return true;
        } else if (b is String && b.contains('充电')) {
          return true;
        }
      }
    }
    return false;
  }

  Song copyWith({
    String? title,
    String? originTitle,
    String? artist,
    String? coverUrl,
    String? lyrics,
    int? colorValue,
    String? bvid,
    int? cid,
    int? durationSeconds,
    int? viewCount,
    int? danmakuCount,
    bool? isFollowed,
    bool? isCharging,
  }) {
    return Song(
      title: title ?? this.title,
      originTitle: originTitle ?? this.originTitle,
      artist: artist ?? this.artist,
      coverUrl: coverUrl ?? this.coverUrl,
      lyrics: lyrics ?? this.lyrics,
      colorValue: colorValue ?? this.colorValue,
      bvid: bvid ?? this.bvid,
      cid: cid ?? this.cid,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      viewCount: viewCount ?? this.viewCount,
      danmakuCount: danmakuCount ?? this.danmakuCount,
      isFollowed: isFollowed ?? this.isFollowed,
      isCharging: isCharging ?? this.isCharging,
    );
  }
}
