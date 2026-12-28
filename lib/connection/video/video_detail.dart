import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/connection/utils/api.dart';
import 'package:utopia_music/connection/utils/request.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:dio/dio.dart';

const String _tag = "VIDEO_DETAIL_API";

class VideoDetailApi {
  final HtmlUnescape _unescape = HtmlUnescape();

  Future<Map<String, dynamic>?> getVideoDetail(String bvid) async {
    try {
      final data = await Request().get(
        Api.urlVideoDetail,
        baseUrl: Api.urlBase,
        params: {'bvid': bvid},
      );

      if (data != null && data is Map && data['code'] == 0) {
        return data['data'];
      }

      final wbiData = await Request().get(
        Api.urlVideoDetailWbi,
        baseUrl: Api.urlBase,
        params: {'bvid': bvid},
        useWbi: true,
      );
      if (wbiData != null && wbiData is Map && wbiData['code'] == 0) {
        return wbiData['data'];
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching video detail: $e');
    }
    return null;
  }

  Future<List<Song>> getRelatedVideos(BuildContext context, String bvid) async {
    try {
      final data = await Request().get(
        Api.urlArchiveRelated,
        baseUrl: Api.urlBase,
        params: {'bvid': bvid},
      );

      if (data != null && data is Map && data['code'] == 0) {
        final List<dynamic> list = data['data'] ?? [];
        return list.map((item) => _mapToSong(context, item)).toList();
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching related videos: $e');
    }
    return [];
  }

  Future<List<Song>> getVideoCollection(
    BuildContext context,
    String bvid,
    int aid,
  ) async {
    try {
      final detail = await getVideoDetail(bvid);
      if (detail != null) {
        return extractCollectionFromDetail(detail);
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching video collection: $e');
    }
    return [];
  }

  List<Song> extractCollectionFromDetail(Map<String, dynamic> detail) {
    final ugcSeason = detail['ugc_season'];
    if (ugcSeason == null) return [];
    final sections = ugcSeason['sections'];
    if (sections is! List) return [];

    String ownerName = '';
    if (detail['owner'] != null) {
      ownerName = _unescape.convert(detail['owner']['name']?.toString() ?? '');
    }

    final List<Song> allSongs = [];
    for (var section in sections) {
      final episodes = section['episodes'];
      if (episodes is List) {
        allSongs.addAll(
          episodes
              .map((e) => _mapEpisodeToSong(e, fallbackArtist: ownerName))
              .toList(),
        );
      }
    }
    return allSongs;
  }

  Future<List<Song>> getVideoParts(BuildContext context, String bvid) async {
    try {
      final detail = await getVideoDetail(bvid);
      if (detail != null) {
        return extractPartsFromDetail(detail, bvidOverride: bvid);
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching video parts: $e');
    }
    return [];
  }

  List<Song> extractPartsFromDetail(
    Map<String, dynamic> detail, {
    String? bvidOverride,
  }) {
    final pages = detail['pages'];
    if (pages is! List || pages.length <= 1) return [];

    final String bvid = bvidOverride ?? detail['bvid']?.toString() ?? '';
    String title = _unescape.convert(detail['title']?.toString() ?? '');
    String cover = detail['pic']?.toString() ?? '';
    if (cover.startsWith('http://')) {
      cover = cover.replaceFirst('http://', 'https://');
    }
    String artist = '';
    if (detail['owner'] != null) {
      artist = _unescape.convert(detail['owner']['name']?.toString() ?? '');
    }

    return pages.map((page) {
      final String partTitle = _unescape.convert(
        page['part']?.toString() ?? '',
      );
      final int pageNum = page['page'] ?? 1;

      return Song(
        title: '$title - ${pageNum}P $partTitle',
        artist: artist,
        coverUrl: cover,
        lyrics: '',
        colorValue: 0xFF2196F3,
        bvid: bvid,
        cid: page['cid'] ?? 0,
      );
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getVideoReplies(
    String bvid, {
    int page = 1,
  }) async {
    try {
      int aid = 0;
      final detail = await getVideoDetail(bvid);
      if (detail != null) {
        aid = detail['aid'] ?? 0;
      }

      if (aid == 0) return [];

      final data = await Request().get(
        Api.urlVideoReply,
        baseUrl: Api.urlBase,
        params: {
          'type': 1,
          'oid': aid,
          'pn': page,
          'ps': 20,
          'sort':
              1, // 1 for time, 2 for hot? usually 1 or 0. Let's use default or 1.
        },
      );

      if (data != null && data is Map && data['code'] == 0) {
        final replies = data['data']['replies'];
        if (replies is List) {
          return List<Map<String, dynamic>>.from(replies);
        }
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching replies: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getReplyReplies(
    int oid,
    int rpid, {
    int page = 1,
  }) async {
    try {
      final data = await Request().get(
        Api.urlVideoReplyReply,
        baseUrl: Api.urlBase,
        params: {'type': 1, 'oid': oid, 'root': rpid, 'pn': page, 'ps': 10},
      );

      if (data != null && data is Map && data['code'] == 0) {
        final replies = data['data']['replies'];
        if (replies is List) {
          return List<Map<String, dynamic>>.from(replies);
        }
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching sub-replies: $e');
    }
    return [];
  }

  Future<bool> actionLike(String bvid, bool like) async {
    try {
      final data = await Request().post(
        Api.urlArchiveLike,
        baseUrl: Api.urlBase,
        data: {
          'bvid': bvid,
          'like': like ? 1 : 2, // 1: like, 2: cancel like
          'csrf': await Request().getCsrf(),
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      return data != null && data is Map && data['code'] == 0;
    } catch (e) {
      Log.e(_tag, 'Error action like: $e');
    }
    return false;
  }

  Future<bool> actionCoin(String bvid, {int count = 1}) async {
    try {
      final data = await Request().post(
        Api.urlArchiveCoin,
        baseUrl: Api.urlBase,
        data: {
          'bvid': bvid,
          'multiply': count,
          'csrf': await Request().getCsrf(),
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      return data != null && data is Map && data['code'] == 0;
    } catch (e) {
      Log.e(_tag, 'Error action coin: $e');
    }
    return false;
  }

  Future<bool> actionFav(
    int aid,
    int addMediaId, {
    List<int>? delMediaIds,
  }) async {
    return actionFavList(
      aid,
      addMediaIds: [addMediaId],
      delMediaIds: delMediaIds,
    );
  }

  Future<bool> actionFavList(
    int aid, {
    List<int>? addMediaIds,
    List<int>? delMediaIds,
  }) async {
    try {
      String addIds = '';
      if (addMediaIds != null && addMediaIds.isNotEmpty) {
        addIds = addMediaIds.join(',');
      }

      String delIds = '';
      if (delMediaIds != null && delMediaIds.isNotEmpty) {
        delIds = delMediaIds.join(',');
      }

      final data = await Request().post(
        Api.urlArchiveFav,
        baseUrl: Api.urlBase,
        data: {
          'rid': aid,
          'type': 2,
          'add_media_ids': addIds,
          'del_media_ids': delIds,
          'csrf': await Request().getCsrf(),
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      return data != null && data is Map && data['code'] == 0;
    } catch (e) {
      Log.e(_tag, 'Error action fav: $e');
    }
    return false;
  }

  Song _mapToSong(BuildContext context, dynamic item) {
    String cover = item['pic'] ?? '';
    if (cover.startsWith('http://')) {
      cover = cover.replaceFirst('http://', 'https://');
    }

    String title = item['title'] ?? '';
    title = _unescape.convert(title);

    String artist = '';
    if (item['owner'] != null) {
      artist = item['owner']['name'] ?? '';
    }
    artist = _unescape.convert(artist);

    return Song(
      title: title,
      artist: artist,
      coverUrl: cover,
      lyrics: '',
      colorValue: 0xFF2196F3,
      bvid: item['bvid'] ?? '',
      cid: item['cid'] ?? 0,
      isCharging:
          Song.detectChargingFlag(item) ||
          Song.detectChargingFlag(item['arc']),
    );
  }

  Song _mapEpisodeToSong(dynamic item, {String fallbackArtist = ''}) {
    String cover = item['arc']?['pic']?.toString() ?? '';
    if (cover.startsWith('http://')) {
      cover = cover.replaceFirst('http://', 'https://');
    }

    String title = _unescape.convert(item['title']?.toString() ?? '');
    String artist =
        item['arc']?['author']?['name']?.toString() ?? fallbackArtist;
    artist = _unescape.convert(artist);

    return Song(
      title: title,
      artist: artist,
      coverUrl: cover,
      lyrics: '',
      colorValue: 0xFF2196F3,
      bvid: item['bvid'] ?? '',
      cid: item['cid'] ?? 0,
      isCharging:
          Song.detectChargingFlag(item) ||
          Song.detectChargingFlag(item['arc']),
    );
  }
}
