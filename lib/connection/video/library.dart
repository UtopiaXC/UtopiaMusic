import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/connection/utils/api.dart';
import 'package:utopia_music/connection/utils/request.dart';
import 'package:utopia_music/models/song.dart';
import 'package:utopia_music/generated/l10n.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:utopia_music/providers/settings_provider.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:dio/dio.dart';

const String _tag = "LIBRARY_API";

class LibraryApi {
  final HtmlUnescape _unescape = HtmlUnescape();

  Future<List<dynamic>> getFavoriteFolders(int mid) async {
    try {
      final data = await Request().get(
        Api.urlFavFolderCreatedListAll,
        baseUrl: Api.urlBase,
        params: {'up_mid': mid, 'platform': 'web'},
      );
      if (data != null && data['code'] == 0) {
        return data['data']['list'] ?? [];
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching favorite folders: $e');
    }
    return [];
  }

  Future<Map<String, dynamic>?> getFavoriteFolderInfo(String mediaId) async {
    try {
      final data = await Request().get(
        Api.urlFavFolderInfo,
        baseUrl: Api.urlBase,
        params: {'media_id': mediaId, 'platform': 'web'},
      );

      if (data != null && data['code'] == 0) {
        return data['data'];
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching favorite folder info: $e');
    }
    return null;
  }

  Future<List<dynamic>> getCollections(int mid) async {
    try {
      List<dynamic> allCollections = [];
      int page = 1;
      bool hasMore = true;

      while (hasMore) {
        final data = await Request().get(
          Api.urlFavFolderCollectedList,
          baseUrl: Api.urlBase,
          params: {'up_mid': mid, 'pn': page, 'ps': 40, 'platform': 'web'},
        );

        if (data != null && data['code'] == 0) {
          final list = data['data']['list'] ?? [];
          final count = data['data']['count'] ?? 0;

          if (list.isEmpty) {
            hasMore = false;
          } else {
            allCollections.addAll(list);
            if (allCollections.length >= count) {
              hasMore = false;
            } else {
              page++;
            }
          }
        } else {
          hasMore = false;
        }
      }
      return allCollections;
    } catch (e) {
      Log.w(_tag, 'Error fetching collections: $e');
    }
    return [];
  }

  /// Scans all user-created favorite folders with bounded concurrency and
  /// returns deduplicated entries for multi-P videos (`page > 1`).
  Future<List<Map<String, dynamic>>> getMultiPartVideosFromFavorites(
    int mid,
  ) async {
    try {
      final folders = await getFavoriteFolders(mid);
      if (folders.isEmpty) return [];

      final List<Map<String, dynamic>> multiPartItems = [];
      final Set<String> seenBvids = {};

      Future<List<Map<String, dynamic>>> scanFolder(dynamic folder) async {
        final mediaId = folder['id']?.toString() ?? '';
        if (mediaId.isEmpty) return const [];
        final List<Map<String, dynamic>> found = [];
        int page = 1;
        bool hasMore = true;
        int pageSafety = 0;

        while (hasMore && pageSafety < 20) {
          pageSafety++;
          final data = await Request().get(
            Api.urlFavoriteResourceList,
            baseUrl: Api.urlBase,
            params: {
              'media_id': mediaId,
              'pn': page,
              'ps': 40,
              'platform': 'web',
            },
          );
          if (data != null && data['code'] == 0) {
            final List<dynamic> medias = data['data']?['medias'] ?? [];
            final hasMoreData = data['data']?['has_more'] ?? false;
            for (final item in medias) {
              if (item is! Map) continue;
              final int pageCount = item['page'] is int ? item['page'] : 1;
              final String bvid = item['bvid']?.toString() ?? '';
              final String rawTitle = item['title']?.toString() ?? '';
              if (pageCount > 1 &&
                  bvid.isNotEmpty &&
                  rawTitle != '已失效视频') {
                String cover = item['cover']?.toString() ?? '';
                if (cover.startsWith('http://')) {
                  cover = cover.replaceFirst('http://', 'https://');
                }
                found.add({
                  'id': bvid,
                  'title': _unescape.convert(rawTitle),
                  'cover': cover,
                  'media_count': pageCount,
                  'isMultiPart': true,
                  'bvid': bvid,
                  'owner': item['upper']?['name']?.toString() ?? '',
                });
              }
            }
            if (medias.isEmpty || !hasMoreData) {
              hasMore = false;
            } else {
              page++;
            }
          } else {
            hasMore = false;
          }
        }
        return found;
      }

      const int batchSize = 3;
      for (int i = 0; i < folders.length; i += batchSize) {
        final batch = folders.skip(i).take(batchSize).toList();
        final results = await Future.wait(batch.map(scanFolder));
        for (final list in results) {
          for (final item in list) {
            final bvid = item['bvid'] as String;
            if (seenBvids.add(bvid)) {
              multiPartItems.add(item);
            }
          }
        }
      }
      return multiPartItems;
    } catch (e) {
      Log.w(_tag, 'Error scanning multi-part videos from favorites: $e');
      return [];
    }
  }

  /// Checks [songs] (e.g. from local playlists) in bounded batches via
  /// `/x/player/pagelist` and returns deduplicated multi-P entries (`pages.length > 1`).
  Future<List<Map<String, dynamic>>> getMultiPartVideosFromSongs(
    List<Song> songs, {
    Set<String> excludeBvids = const {},
  }) async {
    try {
      final List<Song> uniqueSongs = [];
      final Set<String> seenBvids = Set<String>.from(excludeBvids);
      for (final song in songs) {
        if (song.bvid.isEmpty) continue;
        if (seenBvids.add(song.bvid)) {
          uniqueSongs.add(song);
        }
      }
      if (uniqueSongs.isEmpty) return [];

      final List<Map<String, dynamic>> multiPartItems = [];

      Future<Map<String, dynamic>?> checkSong(Song song) async {
        try {
          final data = await Request().get(
            Api.urlVideoPageList,
            baseUrl: Api.urlBase,
            params: {'bvid': song.bvid},
            suppressErrorDialog: true,
          );
          if (data is Map && data['code'] == 0 && data['data'] is List) {
            final pages = data['data'] as List;
            if (pages.length > 1) {
              final rawTitle = song.originTitle.isNotEmpty
                  ? song.originTitle
                  : song.title;
              String cover = song.coverUrl;
              if (cover.startsWith('http://')) {
                cover = cover.replaceFirst('http://', 'https://');
              }
              return {
                'id': song.bvid,
                'title': _unescape.convert(rawTitle),
                'cover': cover,
                'media_count': pages.length,
                'isMultiPart': true,
                'bvid': song.bvid,
                'owner': song.artist,
              };
            }
          }
        } catch (e) {
          Log.w(_tag, 'Error checking pagelist for ${song.bvid}: $e');
        }
        return null;
      }

      const int batchSize = 4;
      for (int i = 0; i < uniqueSongs.length; i += batchSize) {
        final batch = uniqueSongs.skip(i).take(batchSize).toList();
        final results = await Future.wait(batch.map(checkSong));
        for (final item in results) {
          if (item != null) {
            multiPartItems.add(item);
          }
        }
      }
      return multiPartItems;
    } catch (e) {
      Log.w(_tag, 'Error scanning multi-part videos from songs: $e');
      return [];
    }
  }

  Future<List<Song>> getCollectionResources(
    String mediaId,
    BuildContext context,
  ) async {
    try {
      List<Song> allSongs = [];
      int page = 1;
      bool hasMore = true;

      while (hasMore) {
        final data = await Request().get(
          Api.urlCollectionResourceList,
          baseUrl: Api.urlBase,
          params: {
            'season_id': mediaId,
            'pn': page,
            'ps': 40,
            'web_location': '0.0',
          },
        );

        if (data != null && data['code'] == 0) {
          final List<dynamic> medias = data['data']['medias'] ?? [];
          final hasMoreData = data['data']['has_more'] ?? false;

          if (medias.isEmpty) {
            hasMore = false;
          } else {
            allSongs.addAll(
              medias.map((item) => _mapToSong(context, item)).toList(),
            );
            if (!hasMoreData) {
              hasMore = false;
            } else {
              page++;
            }
          }
        } else {
          hasMore = false;
        }
      }
      return allSongs;
    } catch (e) {
      Log.w(_tag, 'Error fetching collection resources: $e');
    }
    return [];
  }

  Future<List<Song>> getFavoriteResources(
    String mediaId,
    BuildContext context,
  ) async {
    try {
      List<Song> allSongs = [];
      int page = 1;
      bool hasMore = true;

      while (hasMore) {
        final data = await Request().get(
          Api.urlFavoriteResourceList,
          baseUrl: Api.urlBase,
          params: {
            'media_id': mediaId,
            'pn': page,
            'ps': 40,
            'platform': 'web',
          },
        );

        if (data != null && data['code'] == 0) {
          final List<dynamic> medias = data['data']['medias'] ?? [];
          final hasMoreData = data['data']['has_more'] ?? false;

          if (medias.isEmpty) {
            hasMore = false;
          } else {
            allSongs.addAll(
              medias.map((item) => _mapToSong(context, item)).toList(),
            );
            if (!hasMoreData) {
              hasMore = false;
            } else {
              page++;
            }
          }
        } else {
          hasMore = false;
        }
      }
      return allSongs;
    } catch (e) {
      Log.w(_tag, 'Error fetching favorite resources: $e');
    }
    return [];
  }

  Song _mapToSong(BuildContext context, dynamic item) {
    String artist = S.of(context).common_unknown;
    if (item['owner'] != null) {
      artist = item['owner']['name'];
    } else if (item['author'] != null) {
      artist = item['author'];
    } else if (item['upper'] != null) {
      artist = item['upper']['name'];
    }

    String cover = item['pic'] ?? item['cover'] ?? '';
    if (cover.startsWith('http://')) {
      cover = cover.replaceFirst('http://', 'https://');
    }
    return Song(
      title: _unescape.convert(item['title'] ?? S.of(context).common_no_title),
      artist: _unescape.convert(artist),
      coverUrl: cover,
      lyrics: S.of(context).common_no_lyrics,
      colorValue: 0xFF2196F3,
      bvid: item['bvid'] ?? '',
      cid: item['cid'] ?? 0,
      isCharging: Song.detectChargingFlag(item),
    );
  }

  Future<Map<String, dynamic>?> getFolderInfo(int mediaId) async {
    try {
      final data = await Request().get(
        Api.urlFavFolderInfo,
        baseUrl: Api.urlBase,
        params: {'media_id': mediaId},
      );

      if (data != null && data['code'] == 0) {
        return data['data'];
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching folder info: $e');
    }
    return null;
  }

  Future<bool> editFolder(
    int mediaId,
    String title,
    String intro,
    bool isPublic,
  ) async {
    try {
      final data = await Request().post(
        Api.urlFavFolderEdit,
        baseUrl: Api.urlBase,
        data: {
          'media_id': mediaId,
          'title': title,
          'intro': intro,
          'privacy': isPublic ? 0 : 1,
          'csrf': await Request().getCsrf(),
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      if (data != null && data['code'] == 0) {
        return true;
      }
    } catch (e) {
      Log.e(_tag, 'Error editing folder: $e');
    }
    return false;
  }

  Future<Map<String, dynamic>?> getVideoDetailForAid(String bvid) async {
    try {
      final data = await Request().get(
        Api.urlVideoDetail,
        baseUrl: Api.urlBase,
        params: {'bvid': bvid},
      );

      if (data != null && data['code'] == 0) {
        return data['data'];
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching video detail for aid: $e');
    }
    return null;
  }

  Future<bool> removeResource(int mediaId, int aid) async {
    try {
      final data = await Request().post(
        Api.urlBatchDel,
        baseUrl: Api.urlBase,
        data: {
          'media_id': mediaId,
          'resources': '$aid:2',
          'csrf': await Request().getCsrf(),
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      if (data != null && data['code'] == 0) {
        return true;
      }
    } catch (e) {
      Log.e(_tag, 'Error removing resource: $e');
    }
    return false;
  }
}
