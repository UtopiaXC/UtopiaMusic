import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/connection/user/login.dart';
import 'package:utopia_music/connection/user/user.dart';
import 'package:utopia_music/connection/utils/api.dart';
import 'package:utopia_music/connection/utils/request.dart';
import 'package:utopia_music/utils/log.dart';
import 'package:dio/dio.dart';

const String _tag = "AUTH_PROVIDER";

enum UserVipType { none, vip, annualVip }

enum LoginStatus { notLoggedIn, loggedIn, expired }

class UserInfo {
  final String name;
  final String avatarUrl;
  final UserVipType vipType;
  final int mid;
  final int level;

  UserInfo({
    required this.name,
    required this.avatarUrl,
    required this.vipType,
    required this.mid,
    required this.level,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'avatarUrl': avatarUrl,
      'vipType': vipType.index,
      'mid': mid,
      'level': level,
    };
  }

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      name: json['name'],
      avatarUrl: json['avatarUrl'],
      vipType: UserVipType.values[json['vipType'] ?? 0],
      mid: json['mid'],
      level: json['level'],
    );
  }
}

class AuthProvider extends ChangeNotifier {
  UserInfo? _userInfo;
  LoginStatus _loginStatus = LoginStatus.notLoggedIn;
  OAuthTokenBundle? _oauthToken;
  final LoginApi _loginApi = LoginApi();
  Future<bool>? _refreshInFlight;

  static const String _loginTypeKey = 'auth_login_type';
  static const String _userInfoKey = 'auth_user_info';
  static const String _oauthTokenKey = 'auth_oauth_token';
  static const int _autoRefreshThresholdDays = 5;

  bool get isLoggedIn =>
      _loginStatus == LoginStatus.loggedIn ||
      _loginStatus == LoginStatus.expired;

  bool get isSessionExpired => _loginStatus == LoginStatus.expired;

  bool get canAutoRefreshToken => _oauthToken?.isValid ?? false;

  int? get tokenExpiresAt => _oauthToken?.expiresAt;

  int? get tokenRemainingDays => _oauthToken?.remainingDays;

  UserInfo? get userInfo => _userInfo;

  LoginStatus get loginStatus => _loginStatus;

  AuthProvider() {
    Request().onTokenExpiredRefresh = () => refreshTokenIfNeeded(force: true);
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      await _loadUserInfo();
      await _loadOAuthToken();

      final jar = await Request().cookieJar;
      final cookies = await jar.loadForRequest(Uri.parse(Api.urlBase));
      final hasAuth = Request().hasAuthCookies(cookies);
      Request().setLoggedInState(hasAuth);

      if (hasAuth) {
        if (_userInfo != null) {
          _loginStatus = LoginStatus.loggedIn;
          notifyListeners();
        }
        if (canAutoRefreshToken) {
          await refreshTokenIfNeeded();
        }
        await _fetchUserInfo();
      } else {
        _loginStatus = LoginStatus.notLoggedIn;
        _userInfo = null;
        _oauthToken = null;
        await _clearUserInfo();
        await _clearOAuthToken();
        notifyListeners();
      }
    } catch (e) {
      Log.w(_tag, 'Error checking login status: $e');
      if (_userInfo != null) {
        _loginStatus = LoginStatus.expired;
      } else {
        _loginStatus = LoginStatus.notLoggedIn;
      }
      notifyListeners();
    }
  }

  /// Checks token expiration and refreshes the TV OAuth2 token + Web cookies
  /// automatically when less than 5 days remain (or when [force] is true).
  Future<bool> refreshTokenIfNeeded({bool force = false}) {
    final existing = _refreshInFlight;
    if (existing != null) return existing;
    final future = _refreshTokenIfNeededInternal(force: force);
    _refreshInFlight = future;
    future.whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
    return future;
  }

  Future<bool> _refreshTokenIfNeededInternal({required bool force}) async {
    final current = _oauthToken;
    if (current == null || !current.isValid) return false;

    try {
      int? expiresAt = current.expiresAt;
      if (!force && expiresAt == null) {
        expiresAt = await _loginApi.fetchOauthExpiresAt(current.accessToken);
        if (expiresAt != null) {
          _oauthToken = OAuthTokenBundle(
            accessToken: current.accessToken,
            refreshToken: current.refreshToken,
            expiresAt: expiresAt,
            mid: current.mid ?? _userInfo?.mid,
          );
          await _saveOAuthToken(_oauthToken!);
          notifyListeners();
        }
      }

      final remainingDays = _oauthToken?.remainingDays;
      if (!force && (remainingDays == null || remainingDays >= _autoRefreshThresholdDays)) {
        return false;
      }

      final refreshed = await _loginApi.refreshOauthSession(
        _oauthToken!,
        fallbackMid: _userInfo?.mid,
      );
      if (refreshed != null) {
        _oauthToken = refreshed;
        await _saveOAuthToken(refreshed);
        UserApi.resetWebSpaceCooldown();
        _loginStatus = LoginStatus.loggedIn;
        notifyListeners();
        return true;
      }
    } catch (e) {
      Log.w(_tag, 'Error during auto token refresh: $e');
    }
    return false;
  }

  Future<void> _fetchUserInfo({bool allowRefreshRetry = true}) async {
    try {
      final resp = await Request().get(
        Api.urlNav,
        baseUrl: Api.urlBase,
        suppressErrorDialog: true,
      );

      if (resp is Map) {
        final int code = (resp['code'] as num?)?.toInt() ?? -1;
        if (code == 0 && resp['data'] is Map) {
          final accountData = resp['data'] as Map;
          final mid = (accountData['mid'] as num?)?.toInt() ?? 0;
          final name = accountData['uname']?.toString() ?? '';
          final avatarUrl = accountData['face']?.toString() ?? '';
          final vipMap = accountData['vip'] is Map ? accountData['vip'] as Map : null;
          final vipStatus = (vipMap?['status'] as num?)?.toInt() ?? 0;
          final vipTypeInt = (vipMap?['type'] as num?)?.toInt() ?? 0;
          final levelMap = accountData['level_info'] is Map
              ? accountData['level_info'] as Map
              : null;
          final level = (levelMap?['current_level'] as num?)?.toInt() ?? 0;

          UserVipType vipType = UserVipType.none;
          if (vipStatus == 1) {
            if (vipTypeInt == 2) {
              vipType = UserVipType.annualVip;
            } else if (vipTypeInt == 1) {
              vipType = UserVipType.vip;
            }
          }

          _userInfo = UserInfo(
            name: name,
            avatarUrl: avatarUrl,
            vipType: vipType,
            mid: mid,
            level: level,
          );
          await _saveUserInfo(_userInfo!);
          _loginStatus = LoginStatus.loggedIn;
          Request().setLoggedInState(true);
        } else if (code == -101) {
          if (allowRefreshRetry && canAutoRefreshToken) {
            final refreshed = await refreshTokenIfNeeded(force: true);
            if (refreshed) {
              await _fetchUserInfo(allowRefreshRetry: false);
              return;
            }
          }
          _loginStatus = LoginStatus.expired;
          Log.w(_tag, 'Session expired (nav code -101).');
        } else if (_userInfo == null) {
          _loginStatus = LoginStatus.expired;
        }
      }
    } catch (e) {
      Log.w(_tag, 'Error fetching user info (keeping cached state): $e');
      if (_userInfo == null) {
        _loginStatus = LoginStatus.expired;
      }
    }
    notifyListeners();
  }

  Future<void> _saveUserInfo(UserInfo info) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userInfoKey, jsonEncode(info.toJson()));
    } catch (e) {
      Log.w(_tag, 'Error saving user info: $e');
    }
  }

  Future<void> _loadUserInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_userInfoKey);
      if (jsonStr != null) {
        _userInfo = UserInfo.fromJson(jsonDecode(jsonStr));
      }
    } catch (e) {
      Log.w(_tag, 'Error loading user info: $e');
    }
  }

  Future<void> _clearUserInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userInfoKey);
    } catch (e) {
      Log.w(_tag, 'Error clearing user info: $e');
    }
  }

  Future<void> _saveOAuthToken(OAuthTokenBundle token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_oauthTokenKey, jsonEncode(token.toJson()));
    } catch (e) {
      Log.w(_tag, 'Error saving OAuth token: $e');
    }
  }

  Future<void> _loadOAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_oauthTokenKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final decoded = jsonDecode(jsonStr);
        if (decoded is Map<String, dynamic>) {
          final parsed = OAuthTokenBundle.fromJson(decoded);
          _oauthToken = parsed.isValid ? parsed : null;
        }
      }
    } catch (e) {
      Log.w(_tag, 'Error loading OAuth token: $e');
    }
  }

  Future<void> _clearOAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_oauthTokenKey);
    } catch (e) {
      Log.w(_tag, 'Error clearing OAuth token: $e');
    }
  }

  Future<void> saveOAuthToken(OAuthTokenBundle? token) async {
    _oauthToken = (token != null && token.isValid) ? token : null;
    if (_oauthToken != null) {
      await _saveOAuthToken(_oauthToken!);
    } else {
      await _clearOAuthToken();
    }
  }

  Future<void> _setLoginType(String type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_loginTypeKey, type);
  }

  Future<String?> _getLoginType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_loginTypeKey);
  }

  Future<void> login({String type = 'qr', OAuthTokenBundle? oauthToken}) async {
    if (oauthToken != null) {
      await saveOAuthToken(oauthToken);
    } else if (type != 'qr') {
      await saveOAuthToken(null);
    }
    UserApi.resetWebSpaceCooldown();
    await _setLoginType(type);
    await Request().refreshLoginState();
    await _checkLoginStatus();
  }

  Future<void> logout() async {
    try {
      final jar = await Request().cookieJar;
      final loginType = await _getLoginType();
      if (loginType == 'qr') {
        try {
          final cookies = await jar.loadForRequest(Uri.parse(Api.urlBase));
          final biliJct = cookies
              .where((c) => c.name == 'bili_jct' && c.value.isNotEmpty)
              .firstOrNull;

          if (biliJct != null) {
            await Request()
                .post(
                  Api.urlExit,
                  baseUrl: Api.urlLoginBase,
                  data: {'biliCSRF': biliJct.value},
                  options: Options(
                    contentType: Headers.formUrlEncodedContentType,
                  ),
                  suppressErrorDialog: true,
                )
                .timeout(const Duration(seconds: 2))
                .catchError((e) {
                  Log.w(
                    _tag,
                    'Exit API call failed or timed out (ignoring): $e',
                  );
                  return null;
                });
          }
        } catch (e) {
          Log.w(_tag, 'Error during exit API call: $e');
        }
      }

      await jar.deleteAll();
      _userInfo = null;
      _oauthToken = null;
      _loginStatus = LoginStatus.notLoggedIn;
      Request().setLoggedInState(false);
      await _clearUserInfo();
      await _clearOAuthToken();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_loginTypeKey);

      notifyListeners();
      await Request().fetchGuestCookies();
    } catch (e) {
      Log.w(_tag, 'Error during logout: $e');
    }
  }

  Future<void> saveCookies(String cookieString) async {
    await Request().setManualCookies(cookieString);
    final hasAuth = await Request().refreshLoginState();
    if (!hasAuth) {
      throw const FormatException('Missing DedeUserID or SESSDATA cookie');
    }
    await login(type: 'manual');
  }
}
