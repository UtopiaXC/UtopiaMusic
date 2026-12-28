import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utopia_music/connection/user/login.dart';
import 'package:utopia_music/connection/utils/api.dart';
import 'package:utopia_music/connection/utils/bili_id.dart';
import 'package:utopia_music/connection/utils/request.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  final bool failNetwork;
  final bool return412Html;
  final bool failFirstWithMinus101;
  int targetHits = 0;
  int buvidActiveHits = 0;
  int navHits = 0;

  _StubHttpClientAdapter({
    this.failNetwork = false,
    this.return412Html = false,
    this.failFirstWithMinus101 = false,
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (failNetwork) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Simulated offline mode',
      );
    }

    if (options.path.contains(Api.urlFingerSpi)) {
      return ResponseBody.fromString(
        jsonEncode({
          'code': 0,
          'data': {'b_3': 'TEST_BUVID3_VALUE', 'b_4': 'TEST_BUVID4_VALUE'},
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }

    if (options.path.contains(Api.urlExClimbWuzhi)) {
      buvidActiveHits++;
      return ResponseBody.fromString(
        jsonEncode({'code': 0}),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }

    if (options.path.contains(Api.urlNav)) {
      navHits++;
      if (failFirstWithMinus101 && navHits == 1) {
        return ResponseBody.fromString(
          jsonEncode({'code': -101, 'message': '账号未登录'}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        jsonEncode({
          'code': -101,
          'data': {
            'wbi_img': {
              'img_url': 'https://i0.hdslb.com/bfs/wbi/test_img.png',
              'sub_url': 'https://i0.hdslb.com/bfs/wbi/test_sub.png',
            },
          },
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }

    if (return412Html && options.path.contains(Api.urlUserVideo)) {
      targetHits++;
      return ResponseBody.fromString(
        '<!DOCTYPE html><html><head><title>412</title></head><body>412</body></html>',
        412,
        headers: {
          Headers.contentTypeHeader: ['text/html; charset=utf-8'],
        },
      );
    }

    return ResponseBody.fromString(
      jsonEncode({
        'code': 0,
        'data': {'ok': true},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Guest cold-start cookie initialization completes without deadlocking', () async {
    final tempDir = Directory.systemTemp.createTempSync('utopia_req_test_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final request = Request.createForTest(
      cookieDir: tempDir,
      httpClientAdapter: _StubHttpClientAdapter(),
    );

    final jar = await request.cookieJar.timeout(const Duration(seconds: 3));
    final baseCookies = await jar.loadForRequest(Uri.parse(Api.urlBase));
    final liveCookies = await jar.loadForRequest(Uri.parse(Api.urlLiveBase));

    expect(
      baseCookies.any((c) => c.name == 'buvid3' && c.value == 'TEST_BUVID3_VALUE'),
      isTrue,
    );
    expect(
      baseCookies.any((c) => c.name == 'b_nut' && c.value.isNotEmpty),
      isTrue,
    );
    expect(
      liveCookies.any((c) => c.name == 'buvid3' && c.value == 'TEST_BUVID3_VALUE'),
      isTrue,
    );

    final navResp = await request
        .get(Api.urlNav)
        .timeout(const Duration(seconds: 3));
    expect(navResp, isA<Map>());
    expect(navResp['code'], -101);
  });

  test('Guest offline cold-start falls back to generated buvid3 without hanging', () async {
    final tempDir = Directory.systemTemp.createTempSync('utopia_req_offline_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final request = Request.createForTest(
      cookieDir: tempDir,
      httpClientAdapter: _StubHttpClientAdapter(failNetwork: true),
    );

    final jar = await request.cookieJar.timeout(const Duration(seconds: 3));
    final baseCookies = await jar.loadForRequest(Uri.parse(Api.urlBase));

    expect(
      baseCookies.any((c) => c.name == 'buvid3' && c.value.isNotEmpty),
      isTrue,
    );
    expect(
      baseCookies.any((c) => c.name == 'b_nut' && c.value.isNotEmpty),
      isTrue,
    );
  });

  test('HTTP 412 HTML WAF response stops retrying after single refresh', () async {
    final tempDir = Directory.systemTemp.createTempSync('utopia_req_412_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final adapter = _StubHttpClientAdapter(return412Html: true);
    final request = Request.createForTest(
      cookieDir: tempDir,
      httpClientAdapter: adapter,
    );

    final resp = await request
        .get(
          Api.urlUserVideo,
          baseUrl: Api.urlBase,
          params: {'mid': 25876945},
          suppressErrorDialog: true,
        )
        .timeout(const Duration(seconds: 5));

    expect(resp, isA<String>());
    expect(resp.toString(), contains('<!DOCTYPE html>'));
    expect(adapter.targetHits, 2);
  });

  test('b_lsid, ExClimbWuzhi activation, auth cookie check, and token refresh hook', () async {
    final lsid = BiliIdUtils.generateBLsid(0x1234ABCD);
    expect(RegExp(r'^[0-9A-F]{8}_1234ABCD$').hasMatch(lsid), isTrue);

    final bundle = LoginApi.parseTokenInfo({
      'access_token': 'acc_123',
      'refresh_token': 'ref_456',
      'expires_in': 86400 * 10,
      'mid': 42,
    });
    expect(bundle, isNotNull);
    final restored = OAuthTokenBundle.fromJson(bundle!.toJson());
    expect(restored.accessToken, 'acc_123');
    expect(restored.refreshToken, 'ref_456');
    expect(restored.mid, 42);
    expect(restored.remainingDays, greaterThanOrEqualTo(9));

    final tempDir = Directory.systemTemp.createTempSync('utopia_req_auth_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final adapter = _StubHttpClientAdapter(failFirstWithMinus101: true);
    final request = Request.createForTest(
      cookieDir: tempDir,
      httpClientAdapter: adapter,
    );

    final jar = await request.cookieJar.timeout(const Duration(seconds: 3));
    final cookies = await jar.loadForRequest(Uri.parse(Api.urlBase));
    expect(cookies.any((c) => c.name == 'b_lsid' && c.value.isNotEmpty), isTrue);

    await request.setManualCookies('Cookie: DedeUserID=999');
    expect(request.isUserLoggedIn, isFalse);

    await request.setManualCookies('Cookie: DedeUserID=999; SESSDATA=abc');
    expect(request.isUserLoggedIn, isTrue);
    expect(adapter.buvidActiveHits, 1);

    int refreshCalls = 0;
    request.onTokenExpiredRefresh = () async {
      refreshCalls++;
      return true;
    };
    adapter.navHits = 0;

    final navResp = await request
        .get(Api.urlNav, suppressErrorDialog: true)
        .timeout(const Duration(seconds: 3));
    expect(refreshCalls, 1);
    expect(adapter.navHits, 2);
    expect(navResp, isA<Map>());
    expect(navResp['code'], -101);
  });
}
