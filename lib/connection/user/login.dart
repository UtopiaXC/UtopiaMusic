import 'dart:io';
import 'package:dio/dio.dart' hide ResponseType;
import 'package:utopia_music/connection/utils/api.dart';
import 'package:utopia_music/connection/utils/request.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:utopia_music/utils/log.dart';

const String _tag = "LOGIN_API";

/// OAuth2 token pair returned by Bilibili TV QR login and token refresh APIs.
class OAuthTokenBundle {
  final String accessToken;
  final String refreshToken;
  final int? expiresAt;
  final int? mid;

  const OAuthTokenBundle({
    required this.accessToken,
    required this.refreshToken,
    this.expiresAt,
    this.mid,
  });

  bool get isValid => accessToken.isNotEmpty && refreshToken.isNotEmpty;

  int? get remainingDays {
    if (expiresAt == null) return null;
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return (expiresAt! - nowSec) ~/ Duration.secondsPerDay;
  }

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    if (expiresAt != null) 'expires_at': expiresAt,
    if (mid != null) 'mid': mid,
  };

  factory OAuthTokenBundle.fromJson(Map<String, dynamic> json) {
    return OAuthTokenBundle(
      accessToken: json['access_token']?.toString() ?? '',
      refreshToken: json['refresh_token']?.toString() ?? '',
      expiresAt: (json['expires_at'] as num?)?.toInt(),
      mid: (json['mid'] as num?)?.toInt(),
    );
  }
}

class LoginApi {
  static int get _nowSec => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  static OAuthTokenBundle? parseTokenInfo(dynamic tokenInfo) {
    if (tokenInfo is! Map) return null;
    final accessToken = tokenInfo['access_token']?.toString() ?? '';
    final refreshToken = tokenInfo['refresh_token']?.toString() ?? '';
    if (accessToken.isEmpty || refreshToken.isEmpty) return null;
    final expiresIn = (tokenInfo['expires_in'] as num?)?.toInt();
    final mid = (tokenInfo['mid'] as num?)?.toInt();
    return OAuthTokenBundle(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresIn != null ? _nowSec + expiresIn : null,
      mid: mid,
    );
  }

  Future<Map<String, dynamic>?> generateTvQrCode() async {
    try {
      final params = {
        'appkey': Api.tvAppKey,
        'local_id': '0',
        'ts': '$_nowSec',
      };

      final signedParams = Request().signParams(params);
      final data = await Request().post(
        Api.urlTvLoginQRCodeAuthCode,
        baseUrl: Api.passportTvBase,
        data: signedParams,
        options: Options(contentType: Headers.formUrlEncodedContentType),
        suppressErrorDialog: true,
      );

      if (data is Map && data['code'] == 0) {
        return data['data'] as Map<String, dynamic>?;
      }
    } catch (e) {
      Log.e(_tag, 'Error generating TV QR code: $e');
    }
    return null;
  }

  Future<Map<String, dynamic>?> pollTvQrCode(String authCode) async {
    try {
      final params = {
        'appkey': Api.tvAppKey,
        'auth_code': authCode,
        'local_id': '0',
        'ts': '$_nowSec',
      };

      final signedParams = Request().signParams(params);

      final data = await Request().post(
        Api.urlTvLoginQRCodePoll,
        baseUrl: Api.passportTvBase,
        data: signedParams,
        options: Options(contentType: Headers.formUrlEncodedContentType),
        suppressErrorDialog: true,
      );
      if (data is Map) {
        final code = data['code'];
        if (code == 0) {
          final resultData = data['data'];
          OAuthTokenBundle? tokenBundle;
          if (resultData is Map) {
            tokenBundle = parseTokenInfo(resultData['token_info']);
            final cookieInfo = resultData['cookie_info'];
            if (cookieInfo is Map && cookieInfo['cookies'] is List) {
              final cookieList = cookieInfo['cookies'] as List;
              final newCookies = <Cookie>[];
              for (final item in cookieList) {
                if (item is Map && item['name'] != null) {
                  newCookies.add(
                    Cookie(
                      item['name'].toString(),
                      item['value']?.toString() ?? '',
                    ),
                  );
                }
              }
              await Request().syncCookiesToAllDomains(newCookies);
              await Request().ensureBuvidCookies();
              await Request().refreshLoginState();

              Log.i(
                _tag,
                "Login Success: Cookies synced (${newCookies.length}), token=${tokenBundle != null}.",
              );
            }
          }

          return {
            'code': 0,
            'data': resultData,
            if (tokenBundle != null) 'token_bundle': tokenBundle,
          };
        } else {
          return {'code': code, 'message': data['message']};
        }
      }
    } catch (e) {
      Log.e(_tag, 'Error polling TV QR code: $e');
    }
    return null;
  }

  /// Fetches remaining token lifetime (in seconds) using the TV OAuth appkey.
  Future<int?> fetchOauthExpiresAt(String accessToken) async {
    if (accessToken.isEmpty) return null;
    try {
      final params = Request().signParams({
        'appkey': Api.tvAppKey,
        'access_key': accessToken,
        'ts': '$_nowSec',
      });
      final data = await Request().get(
        Api.urlOauthInfo,
        baseUrl: Api.passportTvBase,
        params: params,
        suppressErrorDialog: true,
      );
      if (data is Map && data['code'] == 0 && data['data'] is Map) {
        final expiresIn = (data['data']['expires_in'] as num?)?.toInt();
        if (expiresIn != null && expiresIn > 0) {
          return _nowSec + expiresIn;
        }
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching OAuth token info: $e');
    }
    return null;
  }

  /// Refreshes a TV OAuth token pair and confirms the new session with Bilibili
  /// (mirroring PiliPlus `refreshTokenIfNeeded`), returning the new bundle and
  /// synced cookies on success.
  Future<OAuthTokenBundle?> refreshOauthSession(
    OAuthTokenBundle current, {
    int? fallbackMid,
  }) async {
    if (!current.isValid) return null;
    try {
      final refreshParams = Request().signParams({
        'appkey': Api.tvAppKey,
        'access_key': current.accessToken,
        'refresh_token': current.refreshToken,
        'ts': '$_nowSec',
      });
      final refreshResp = await Request().post(
        Api.urlRefreshToken,
        baseUrl: Api.passportTvBase,
        params: refreshParams,
        options: Options(contentType: Headers.formUrlEncodedContentType),
        suppressErrorDialog: true,
      );
      if (refreshResp is! Map || refreshResp['code'] != 0) {
        Log.w(
          _tag,
          'OAuth refresh_token failed (code: ${refreshResp is Map ? refreshResp['code'] : 'non-JSON'})',
        );
        return null;
      }

      final payload = refreshResp['data'];
      if (payload is! Map || payload['status'] != 0) {
        Log.w(_tag, 'OAuth refresh_token returned non-zero status');
        return null;
      }

      final cookieInfo = payload['cookie_info'];
      final cookieList = cookieInfo is Map ? cookieInfo['cookies'] : null;
      if (cookieList is! List || cookieList.isEmpty) {
        Log.w(_tag, 'OAuth refresh_token missing cookie_info.cookies');
        return null;
      }

      String newSessdata = '';
      final updatedCookies = <Cookie>[];
      for (final item in cookieList) {
        if (item is! Map || item['name'] == null) continue;
        final name = item['name'].toString();
        final value = item['value']?.toString() ?? '';
        if (value.isEmpty) continue;
        if (name == 'SESSDATA') {
          newSessdata = value;
        }
        updatedCookies.add(Cookie(name, value));
      }
      if (newSessdata.isEmpty) {
        Log.w(_tag, 'OAuth refresh_token missing SESSDATA');
        return null;
      }

      final newBundle = parseTokenInfo(payload['token_info']);
      if (newBundle == null) {
        Log.w(_tag, 'OAuth refresh_token missing token_info');
        return null;
      }

      final mid = newBundle.mid ?? current.mid ?? fallbackMid ?? 0;
      if (mid > 0) {
        final confirmParams = Request().signParams({
          'appkey': Api.tvAppKey,
          'access_key': current.accessToken,
          'refresh_token': current.refreshToken,
          'mid': '$mid',
          'session': newSessdata,
          'ts': '$_nowSec',
        });
        final confirmResp = await Request().post(
          Api.urlConfirmRefresh,
          baseUrl: Api.passportTvBase,
          params: confirmParams,
          options: Options(contentType: Headers.formUrlEncodedContentType),
          suppressErrorDialog: true,
        );
        if (confirmResp is! Map || confirmResp['code'] != 0) {
          Log.w(
            _tag,
            'OAuth confirm/refresh failed (code: ${confirmResp is Map ? confirmResp['code'] : 'non-JSON'})',
          );
          return null;
        }
      }

      updatedCookies.add(Cookie('b_nut', '$_nowSec'));
      await Request().syncCookiesToAllDomains(updatedCookies);
      await Request().refreshLoginState();

      Log.i(_tag, 'OAuth token & cookies refreshed successfully.');
      return OAuthTokenBundle(
        accessToken: newBundle.accessToken,
        refreshToken: newBundle.refreshToken,
        expiresAt: newBundle.expiresAt,
        mid: mid > 0 ? mid : newBundle.mid,
      );
    } catch (e) {
      Log.w(_tag, 'Error refreshing OAuth session: $e');
      return null;
    }
  }
}
