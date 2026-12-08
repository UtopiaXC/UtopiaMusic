import 'package:utopia_music/connection/utils/api.dart';
import 'package:utopia_music/connection/utils/request.dart';
import 'package:utopia_music/connection/video/search.dart';
import 'package:utopia_music/utils/quality_utils.dart';
import 'package:utopia_music/connection/utils/wbi.dart';
import 'package:utopia_music/utils/log.dart';

const String _tag = "AUDIO_STREAM";

class AudioStreamInfo {
  final String url;
  final List<String> backupUrls;
  final int quality;
  final String extension;
  final List<int> availableQualities;
  final int? lastPlayTime;

  AudioStreamInfo({
    required this.url,
    this.backupUrls = const [],
    required this.quality,
    required this.extension,
    required this.availableQualities,
    this.lastPlayTime,
  });

  String get mimeType {
    if (quality == QualityUtils.qualityHiRes) {
      Log.i(_tag, "quality is hires, return flac");
      return 'audio/flac';
    }
    switch (extension) {
      case 'flac':
        Log.i(_tag, "getMimeType return flac");
        return 'audio/flac';
      case 'mp3':
        Log.i(_tag, "getMimeType extension is mp3, return mp3");
        return 'audio/mpeg';
      case 'mp4':
        Log.i(_tag, "getMimeType extension is mp4, return mp4");
        return 'audio/mp4';
      case 'm4s':
        Log.i(_tag, "getMimeType extension is m4s, return mp4");
        return 'audio/mp4';
      default:
        Log.i(_tag, "getMimeType extension unknow, return mp4");
        return 'audio/mp4';
    }
  }
}

class AudioStreamApi {
  Future<AudioStreamInfo?> getAudioStream(
    String bvid,
    int cid, {
    int qn = 16,
    int preferredQuality = QualityUtils.quality192k,
  }) async {
    return await _getAudioStreamInternal(
      bvid,
      cid,
      qn,
      preferredQuality,
      isRetry: false,
    );
  }

  Future<AudioStreamInfo?> _getAudioStreamInternal(
    String bvid,
    int cid,
    int qn,
    int preferredQuality, {
    required bool isRetry,
    bool useLegacyFallback = false,
  }) async {
    final params = {
      'bvid': bvid,
      'cid': cid,
      'qn': qn,
      'fnval': 4048,
      'fnver': 0,
      'fourk': 0,
    };

    try {
      final data = await Request().get(
        useLegacyFallback ? Api.urlVideoPlay : Api.urlPlayUrlWbi,
        params: params,
        useWbi: !useLegacyFallback,
        suppressErrorDialog: true,
      );

      if (data != null) {
        if (data['code'] == 0) {
          final dash = data['data']['dash'];
          final lastPlayTime = data['data']['last_play_time'];
          if (dash != null) {
            List<dynamic> allAudio = [];
            if (dash['audio'] != null && dash['audio'] is List) {
              allAudio.addAll(dash['audio']);
            }
            if (dash['dolby'] != null &&
                dash['dolby']['audio'] != null &&
                dash['dolby']['audio'] is List) {
              allAudio.addAll(dash['dolby']['audio']);
            }
            if (dash['flac'] != null && dash['flac']['audio'] != null) {
              if (dash['flac']['audio'] is List) {
                allAudio.addAll(dash['flac']['audio']);
              } else if (dash['flac']['audio'] is Map) {
                allAudio.add(dash['flac']['audio']);
              }
            }

            if (allAudio.isNotEmpty) {
              List<int> availableQualities = [];
              for (var a in allAudio) {
                if (a['id'] != null) {
                  availableQualities.add(a['id'] as int);
                }
              }
              availableQualities = availableQualities.toSet().toList();
              availableQualities.sort(
                (a, b) => getScore(b).compareTo(getScore(a)),
              );

              Log.i(_tag, "availableQualities: $availableQualities");

              int preferredScore = getScore(preferredQuality);
              var candidates = allAudio.where((a) {
                int id = a['id'] as int;
                return getScore(id) <= preferredScore;
              }).toList();

              Map<String, dynamic> selectedAudio;

              if (candidates.isNotEmpty) {
                candidates.sort(
                  (a, b) => getScore(b['id']).compareTo(getScore(a['id'])),
                );
                selectedAudio = candidates.first;
                Log.i(_tag, "selectedAudio: $selectedAudio");
              } else {
                allAudio.sort(
                  (a, b) => getScore(a['id']).compareTo(getScore(b['id'])),
                );
                selectedAudio = allAudio.first;
                Log.i(_tag, "no best match, selectedAudio: $selectedAudio");
              }

              String url = (selectedAudio['baseUrl'] ?? selectedAudio['base_url'] ?? '')
                  .toString();
              if (url.startsWith('http://')) {
                url = url.replaceFirst('http://', 'https://');
              }

              final List<String> backupUrls = [];
              final rawBackups = <dynamic>[
                if (selectedAudio['backupUrl'] is List)
                  ...selectedAudio['backupUrl'] as List,
                if (selectedAudio['backup_url'] is List)
                  ...selectedAudio['backup_url'] as List,
              ];
              for (final raw in rawBackups) {
                var backup = raw?.toString() ?? '';
                if (backup.isEmpty) continue;
                if (backup.startsWith('http://')) {
                  backup = backup.replaceFirst('http://', 'https://');
                }
                if (backup != url && !backupUrls.contains(backup)) {
                  backupUrls.add(backup);
                }
              }

              String extension = 'm4s';
              if (url.contains('.m4s')) {
                extension = 'm4s';
              } else if (url.contains('.mp4')) {
                extension = 'mp4';
              } else if (url.contains('.flac')) {
                extension = 'flac';
              } else if (url.contains('.mp3')) {
                extension = 'mp3';
              }

              return AudioStreamInfo(
                url: url,
                backupUrls: backupUrls,
                quality: selectedAudio['id'] as int,
                extension: extension,
                availableQualities: availableQualities,
                lastPlayTime: lastPlayTime,
              );
            }
          }
        } else {
          Log.w(
            _tag,
            'GetAudioStream Error Code: ${data['code']}, Message: ${data['message']}',
          );
          if (!isRetry && data['code'] == -404) {
            try {
              final resolvedCid = await SearchApi().fetchCid(bvid);
              if (resolvedCid != 0 && resolvedCid != cid) {
                Log.i(
                  _tag,
                  "PlayURL -404 for cid=$cid, resolved real cid=$resolvedCid for $bvid",
                );
                return await _getAudioStreamInternal(
                  bvid,
                  resolvedCid,
                  qn,
                  preferredQuality,
                  isRetry: true,
                  useLegacyFallback: useLegacyFallback,
                );
              }
            } catch (e) {
              Log.w(_tag, "Fallback fetchCid failed on -404: $e");
            }
          }
          if (!isRetry &&
              (data['code'] == -352 ||
                  data['code'] == -403 ||
                  data['code'] == -412 ||
                  data['code'] == -400)) {
            Log.d(
              _tag,
              "WBI signature might be invalid. Refreshing keys and retrying...",
            );
            await Request().ensureBuvidCookies(forceRefresh: true);
            await WbiUtil.invalidateKeys();
            return await _getAudioStreamInternal(
              bvid,
              cid,
              qn,
              preferredQuality,
              isRetry: true,
            );
          }
          if (isRetry && !useLegacyFallback) {
            return await _getAudioStreamInternal(
              bvid,
              cid,
              qn,
              preferredQuality,
              isRetry: true,
              useLegacyFallback: true,
            );
          }
        }
      }
      return null;
    } catch (e) {
      Log.e(_tag, 'Error fetching audio stream: $e');
      if (!isRetry) {
        return await _getAudioStreamInternal(
          bvid,
          cid,
          qn,
          preferredQuality,
          isRetry: true,
        );
      }
      return null;
    }
  }

  Future<List<int>> fetchAvailableQualities(String bvid, int cid) async {
    final params = {
      'bvid': bvid,
      'cid': cid,
      'qn': 16,
      'fnval': 4048,
      'fnver': 0,
      'fourk': 0,
    };

    try {
      final data = await Request().get(
        Api.urlPlayUrlWbi,
        params: params,
        useWbi: true,
        suppressErrorDialog: true,
      );

      Log.v(_tag, "fetchAvailableQualities, code is ${data['code']}");

      if (data != null && data['code'] == 0) {
        final dash = data['data']['dash'];
        if (dash != null) {
          List<dynamic> allAudio = [];

          if (dash['audio'] != null && dash['audio'] is List) {
            allAudio.addAll(dash['audio']);
          }

          if (dash['dolby'] != null &&
              dash['dolby']['audio'] != null &&
              dash['dolby']['audio'] is List) {
            allAudio.addAll(dash['dolby']['audio']);
          }

          if (dash['flac'] != null && dash['flac']['audio'] != null) {
            if (dash['flac']['audio'] is List) {
              allAudio.addAll(dash['flac']['audio']);
            } else if (dash['flac']['audio'] is Map) {
              allAudio.add(dash['flac']['audio']);
            }
          }

          if (allAudio.isNotEmpty) {
            List<int> availableQualities = [];
            for (var a in allAudio) {
              if (a['id'] != null) {
                availableQualities.add(a['id'] as int);
              }
            }
            Log.i(_tag, "all available qualities are $availableQualities");
            return availableQualities.toSet().toList();
          }
        }
      }
      Log.e(_tag, "No available qualities found");
      return [];
    } catch (e) {
      Log.e(_tag, "Error fetching available qualities", e);
      return [];
    }
  }

  int getScore(int id) {
    return QualityUtils.getScore(id);
  }
}
