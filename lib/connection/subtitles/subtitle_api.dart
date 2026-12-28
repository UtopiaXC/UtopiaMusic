import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:utopia_music/connection/utils/api.dart';
import 'package:utopia_music/connection/utils/constants.dart';
import 'package:utopia_music/connection/utils/request.dart';
import 'package:utopia_music/connection/video/search.dart';
import 'package:utopia_music/models/subtitle.dart';
import 'package:utopia_music/utils/log.dart';

const String _tag = "SUBTITLE_API";

class SubtitleApi {
  int _cachedUpMid = 0;
  int _resolvedCid = 0;
  bool _requiresLogin = false;

  Future<SubtitleResult> getSubtitleResult(String bvid, int cid) async {
    Log.v(_tag, "Fetching subtitles for $bvid / $cid");
    _cachedUpMid = 0;
    _resolvedCid = 0;
    _requiresLogin = false;

    List<SubtitleTrack> tracks = await _fetchTracksFromViewApi(bvid, cid);

    int effectiveCid = cid > 0 ? cid : _resolvedCid;

    if (tracks.isEmpty) {
      Log.d(_tag, "View API failed or empty, trying Player API");
      if (effectiveCid <= 0 && bvid.isNotEmpty) {
        try {
          effectiveCid = await SearchApi().fetchCid(bvid);
        } catch (e) {
          Log.w(_tag, "Failed to resolve CID for player subtitle API: $e");
        }
      }
      if (effectiveCid > 0) {
        tracks = await _fetchTracksFromPlayerApi(bvid, effectiveCid);
      }
    }

    if (tracks.isNotEmpty) {
      int preferredIndex = tracks.indexWhere(
        (t) => t.type == SubtitleType.manual,
      );
      if (preferredIndex == -1) preferredIndex = 0;

      await _loadTrackContent(tracks[preferredIndex]);
      if ((tracks[preferredIndex].cachedItems == null ||
              tracks[preferredIndex].cachedItems!.isEmpty) &&
          tracks.length > 1) {
        for (int i = 0; i < tracks.length; i++) {
          if (i == preferredIndex) continue;
          await _loadTrackContent(tracks[i]);
          if (tracks[i].cachedItems != null &&
              tracks[i].cachedItems!.isNotEmpty) {
            preferredIndex = i;
            break;
          }
        }
      }
      return SubtitleResult(tracks: tracks, selectedIndex: preferredIndex);
    }

    if (_requiresLogin) {
      Log.w(
        _tag,
        "Subtitles require login for $bvid / $effectiveCid (need_login_subtitle=true)",
      );
      return SubtitleResult(tracks: [], requiresLogin: true);
    }

    Log.d(_tag, "No subtitle tracks found, trying AI conclusion");
    if (effectiveCid <= 0 && bvid.isNotEmpty) {
      try {
        effectiveCid = await SearchApi().fetchCid(bvid);
      } catch (_) {}
    }
    if (effectiveCid > 0) {
      final aiItems = await _fetchAiConclusion(
        bvid,
        effectiveCid,
        _cachedUpMid,
      );
      if (aiItems.isNotEmpty) {
        return SubtitleResult(
          tracks: [],
          hasAiConclusion: true,
          aiConclusionItems: aiItems,
        );
      }
    }

    return SubtitleResult(tracks: [], requiresLogin: _requiresLogin);
  }

  Future<List<SubtitleItem>> getSubtitles(String bvid, int cid) async {
    final result = await getSubtitleResult(bvid, cid);
    return result.currentItems ?? [];
  }

  Future<void> loadTrackContent(SubtitleTrack track) async {
    await _loadTrackContent(track);
  }

  String _normalizeSubtitleUrl(String url) {
    if (url.startsWith('//')) return 'https:$url';
    if (url.startsWith('http://')) return url.replaceFirst('http://', 'https://');
    return url;
  }

  Future<List<SubtitleTrack>> _fetchTracksFromViewApi(
    String bvid,
    int cid,
  ) async {
    try {
      final data = await Request().get(
        Api.urlVideoDetail,
        baseUrl: Api.urlBase,
        params: {'bvid': bvid, if (cid > 0) 'cid': cid},
        options: Options(
          headers: {'Referer': 'https://www.bilibili.com/video/$bvid/'},
        ),
        suppressErrorDialog: true,
      );

      if (data is Map && data['code'] == 0 && data['data'] is Map) {
        final payload = data['data'] as Map;
        final rawCid = payload['cid'];
        if (rawCid is num && rawCid.toInt() > 0) {
          _resolvedCid = rawCid.toInt();
        }
        final owner = payload['owner'];
        if (owner is Map) {
          _cachedUpMid = (owner['mid'] as num?)?.toInt() ?? 0;
          Log.v(_tag, "Captured UpMid: $_cachedUpMid");
        }

        final subtitleData = payload['subtitle'];
        if (subtitleData is Map) {
          return _parseViewApiTracks(subtitleData['list']);
        }
      } else if (data is Map && data['code'] != 0) {
        Log.w(_tag, "View API returned code ${data['code']} for $bvid");
      } else if (data is String) {
        Log.w(_tag, "View API returned non-JSON response for $bvid");
      }
    } catch (e) {
      Log.w(_tag, "View API error: $e");
    }
    return [];
  }

  Future<List<SubtitleTrack>> _fetchTracksFromPlayerApi(
    String bvid,
    int cid,
  ) async {
    final options = Options(
      headers: {'Referer': 'https://www.bilibili.com/video/$bvid/'},
    );
    for (final endpoint in const [
      (path: '/x/player/wbi/v2', useWbi: true),
      (path: '/x/player/v2', useWbi: false),
    ]) {
      try {
        final data = await Request().get(
          endpoint.path,
          baseUrl: Api.urlBase,
          params: {'bvid': bvid, 'cid': cid},
          useWbi: endpoint.useWbi,
          options: options,
          suppressErrorDialog: true,
        );

        if (data is Map && data['code'] == 0 && data['data'] is Map) {
          final payload = data['data'] as Map;
          if (payload['need_login_subtitle'] == true) {
            _requiresLogin = true;
          }
          final subData = payload['subtitle'];
          if (subData is Map) {
            final parsed = _parsePlayerApiTracks(subData['subtitles']);
            if (parsed.isNotEmpty) {
              return parsed;
            }
          }
          if (_requiresLogin) {
            return [];
          }
        } else if (data is Map && data['code'] == -101) {
          _requiresLogin = true;
          return [];
        } else if (data is Map && data['code'] != 0) {
          Log.w(
            _tag,
            "Player API ${endpoint.path} returned code ${data['code']} for $bvid",
          );
        }
      } catch (e) {
        Log.w(_tag, "Player API ${endpoint.path} error: $e");
      }
    }
    return [];
  }

  List<SubtitleTrack> _parseViewApiTracks(dynamic list) {
    if (list is! List || list.isEmpty) return [];

    Log.d(_tag, "Found ${list.length} subtitle tracks from View API");

    final tracks = <SubtitleTrack>[];

    for (var item in list) {
      if (item is! Map) continue;
      final rawUrl = item['subtitle_url']?.toString() ?? '';
      if (rawUrl.isEmpty) {
        _requiresLogin = true;
        continue;
      }

      final String url = _normalizeSubtitleUrl(rawUrl);
      final bool isAi = _isAiSubtitle(item, url);
      final String lan = item['lan'] ?? '';

      final track = SubtitleTrack(
        id: (item['id'] ?? '').toString(),
        displayName: item['lan_doc'] ?? item['lan'] ?? 'Unknown',
        languageCode: lan.startsWith('ai-') ? lan.substring(3) : lan,
        lanDoc: item['lan_doc'] ?? item['lan'] ?? 'Unknown',
        type: isAi ? SubtitleType.ai : SubtitleType.manual,
        subtitleUrl: url,
      );

      tracks.add(track);
      Log.v(
        _tag,
        "Track: ${track.shortName} (${track.typeLabel}) - lan: $lan - URL: $url",
      );
    }

    return tracks;
  }

  bool _isAiSubtitle(dynamic item, String url) {
    final String lan = item['lan'] ?? '';
    if (lan.startsWith('ai-')) {
      return true;
    }

    final int type = item['type'] ?? 0;
    if (type == 1) {
      return true;
    }

    if (url.contains('/ai_subtitle/')) {
      return true;
    }

    return false;
  }

  List<SubtitleTrack> _parsePlayerApiTracks(dynamic list) {
    if (list is! List || list.isEmpty) return [];

    Log.d(_tag, "Found ${list.length} subtitle tracks from Player API");

    final tracks = <SubtitleTrack>[];

    for (var item in list) {
      if (item is! Map) continue;
      final rawUrl = item['subtitle_url']?.toString() ?? '';
      if (rawUrl.isEmpty) {
        _requiresLogin = true;
        continue;
      }

      final String url = _normalizeSubtitleUrl(rawUrl);

      final bool isAi = _isAiSubtitle(item, url);
      final String lan = item['lan'] ?? '';

      final track = SubtitleTrack(
        id: (item['id'] ?? item['id_str'] ?? '').toString(),
        displayName: item['lan_doc'] ?? item['lan'] ?? 'Unknown',
        // Remove "ai-" prefix from language code for display
        languageCode: lan.startsWith('ai-') ? lan.substring(3) : lan,
        lanDoc: item['lan_doc'] ?? item['lan'] ?? 'Unknown',
        type: isAi ? SubtitleType.ai : SubtitleType.manual,
        subtitleUrl: url,
      );

      tracks.add(track);
      Log.v(
        _tag,
        "Track: ${track.shortName} (${track.typeLabel}) - lan: $lan - URL: $url",
      );
    }

    return tracks;
  }

  Future<void> _loadTrackContent(SubtitleTrack track) async {
    if (track.cachedItems != null) return;

    try {
      Log.v(_tag, "Loading content for track: ${track.shortName}");
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          validateStatus: (status) => status != null && status < 500,
          headers: {
            'User-Agent': HttpConstants.userAgent,
            'Referer': HttpConstants.referer,
          },
        ),
      );
      var response = await dio.get(track.subtitleUrl);
      if (response.statusCode == 403) {
        response = await Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            validateStatus: (status) => status != null && status < 500,
          ),
        ).get(track.subtitleUrl);
      }

      if (response.statusCode == 200) {
        dynamic bodyData;
        if (response.data is String) {
          try {
            bodyData = jsonDecode(response.data)['body'];
          } catch (_) {}
        } else if (response.data is Map) {
          bodyData = response.data['body'];
        }

        if (bodyData is List) {
          Log.v(_tag, "Loaded ${bodyData.length} subtitle lines");
          final parsed = <SubtitleItem>[];
          for (final item in bodyData) {
            if (item is! Map) continue;
            final cleaned = SubtitleItem.cleanLyricText(
              item['content']?.toString() ?? '',
            );
            if (cleaned.isEmpty) continue;
            parsed.add(
              SubtitleItem(
                from: (item['from'] as num?)?.toDouble() ?? 0.0,
                to: (item['to'] as num?)?.toDouble() ?? 0.0,
                content: cleaned,
              ),
            );
          }
          track.cachedItems = parsed;
        }
      } else {
        Log.w(
          _tag,
          "Subtitle CDN returned HTTP ${response.statusCode} for ${track.shortName}",
        );
      }
    } catch (e) {
      Log.w(_tag, "Error loading track content: $e");
      track.cachedItems = null;
    }
  }

  Future<List<SubtitleItem>> _fetchAiConclusion(
    String bvid,
    int cid,
    int upMid,
  ) async {
    try {
      final params = {'bvid': bvid, 'cid': cid, 'up_mid': upMid};

      final data = await Request().get(
        '/x/web-interface/view/conclusion/get',
        baseUrl: Api.urlBase,
        params: params,
        useWbi: true,
        suppressErrorDialog: true,
      );

      if (data is Map && data['code'] == 0) {
        final modelResult = data['data']?['model_result'];
        if (modelResult != null && (modelResult['result_type'] ?? 0) > 0) {
          Log.v(_tag, "AI Result Type: ${modelResult['result_type']}");

          final aiSubtitle = modelResult['subtitle'];
          if (aiSubtitle is List && aiSubtitle.isNotEmpty) {
            final List<SubtitleItem> items = [];

            for (var subtitleGroup in aiSubtitle) {
              final partSubtitle = subtitleGroup['part_subtitle'];
              if (partSubtitle is List) {
                for (var item in partSubtitle) {
                  final cleaned = SubtitleItem.cleanLyricText(
                    item['content']?.toString() ?? '',
                  );
                  if (cleaned.isEmpty) continue;
                  items.add(
                    SubtitleItem(
                      from: (item['start_timestamp'] ?? 0.0).toDouble(),
                      to: (item['end_timestamp'] ?? 0.0).toDouble(),
                      content: cleaned,
                    ),
                  );
                }
              }
            }

            if (items.isNotEmpty) {
              Log.d(
                _tag,
                "Using AI Time-synced Subtitles (${items.length} items)",
              );
              return items;
            }
          }

          // Try AI outline
          final outline = modelResult['outline'];
          if (outline is List && outline.isNotEmpty) {
            Log.d(_tag, "Using AI Outline.");
            return outline.map<SubtitleItem>((item) {
              double timestamp = (item['timestamp'] ?? 0).toDouble();
              String content = item['title'] ?? '';

              final partOutline = item['part_outline'];
              if (partOutline is List && partOutline.isNotEmpty) {
                final details = partOutline
                    .map((p) => '• ${p['content'] ?? ''}')
                    .join('\n');
                if (details.isNotEmpty) {
                  content += '\n$details';
                }
              }

              return SubtitleItem(
                from: timestamp,
                to: timestamp + 30.0,
                content: "[AI] $content",
              );
            }).toList();
          }

          final String summary = modelResult['summary'] ?? '';
          if (summary.isNotEmpty) {
            Log.d(_tag, "Using AI Summary as fallback.");
            return [
              SubtitleItem(from: 0.0, to: 9999.0, content: "[AI]\n$summary"),
            ];
          }
        } else {
          Log.w(
            _tag,
            "No AI model result found (result_type: ${modelResult?['result_type']})",
          );
        }
      } else if (data is Map && data['code'] == -101) {
        _requiresLogin = true;
        Log.w(
          _tag,
          "Cannot access AI API (code: -101), this interface needs login",
        );
      } else {
        Log.w(
          _tag,
          "Cannot access AI API (code: ${data is Map ? data['code'] : 'non-JSON'})",
        );
      }
    } catch (e) {
      Log.e(_tag, "Error fetching AI conclusion", e);
    }
    return [];
  }
}
