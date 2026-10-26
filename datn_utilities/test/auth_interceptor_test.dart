import 'dart:convert';
import 'dart:typed_data';

import 'package:datn_utilities/index.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Backend giả: `/auth/refresh` và `/secure` (trả lỗi theo [secureError] khi
/// token chưa phải [validToken]).
class _FakeBackend implements HttpClientAdapter {
  String validToken = 'new-access';
  bool refreshOk = true;
  int refreshCalls = 0;

  /// (status, code) trả cho /secure khi token không hợp lệ.
  (int, String) secureError = (401, 'auth.token.invalid');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.endsWith(UrlDatn.authRefresh)) {
      refreshCalls++;
      return refreshOk
          ? _json(200, {
              'success': true,
              'data': {'accessToken': validToken, 'refreshToken': 'new-refresh'},
            })
          : _json(401, {'success': false, 'code': 'auth.refresh.invalid'});
    }
    if (options.headers['Authorization'] == 'Bearer $validToken') {
      return _json(200, {'success': true, 'data': 'ok'});
    }
    final (int status, String code) = secureError;
    return _json(status, {'success': false, 'code': code, 'message': code});
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeBackend backend;
  late Dio dio;
  late List<bool> sessionEnded;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await TokenStorage.save(
      accessToken: 'old-access',
      refreshToken: 'old-refresh',
      persist: true,
    );
    sessionEnded = [];
    SessionManager.onSessionEnded = sessionEnded.add;

    backend = _FakeBackend();
    const String base = 'http://test';
    final Dio plain = Dio(BaseOptions(baseUrl: base))..httpClientAdapter = backend;
    dio = Dio(BaseOptions(baseUrl: base))
      ..httpClientAdapter = backend
      ..interceptors.add(AuthInterceptor(base, plainClient: plain));
  });

  Future<int?> callSecure() async {
    try {
      return (await dio.get<dynamic>('/secure')).statusCode;
    } on DioException catch (e) {
      return e.response?.statusCode;
    }
  }

  test('403 hết hạn: làm mới token rồi gọi lại', () async {
    backend.secureError = (403, 'gateway.token.expired');
    expect(await callSecure(), 200);
    expect(backend.refreshCalls, 1);
    expect(await TokenStorage.accessToken(), 'new-access');
    expect(sessionEnded, isEmpty);
  });

  test('401 do token: làm mới token rồi gọi lại (không đăng xuất ngay)', () async {
    backend.secureError = (401, 'auth.token.invalid');
    expect(await callSecure(), 200);
    expect(backend.refreshCalls, 1);
    expect(sessionEnded, isEmpty);
  });

  test('401 do token + làm mới thất bại: kết thúc phiên', () async {
    backend.refreshOk = false;
    expect(await callSecure(), 401);
    expect(sessionEnded, [true]);
    expect(await TokenStorage.accessToken(), isNull);
  });

  test('401 error.forbidden: trả lỗi, giữ phiên, không làm mới', () async {
    backend.secureError = (401, ApiStatusCode.forbiddenCode);
    expect(await callSecure(), 401);
    expect(backend.refreshCalls, 0);
    expect(sessionEnded, isEmpty);
    expect(await TokenStorage.accessToken(), 'old-access');
  });

  test('401 auth.account.locked: trả lỗi, không làm mới', () async {
    backend.secureError = (401, ApiStatusCode.accountLockedCode);
    expect(await callSecure(), 401);
    expect(backend.refreshCalls, 0);
    expect(sessionEnded, isEmpty);
  });

  test('isSessionError theo code trong body', () {
    expect(ApiStatusCode.isSessionError(403), isTrue);
    expect(ApiStatusCode.isSessionError(401), isTrue);
    expect(ApiStatusCode.isSessionError(401, {'code': 'auth.token.invalid'}), isTrue);
    expect(ApiStatusCode.isSessionError(401, {'code': 'error.forbidden'}), isFalse);
    expect(ApiStatusCode.isSessionError(401, {'code': 'auth.account.locked'}), isFalse);
    expect(ApiStatusCode.isSessionError(500), isFalse);
  });
}
