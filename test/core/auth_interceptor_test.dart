import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/errors/failure.dart';
import 'package:my_masjid/core/network/auth_interceptor.dart';

import '../support/fakes.dart';

class _UnauthorizedAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(
      requestOptions: options,
      response: Response<dynamic>(
        requestOptions: options,
        statusCode: 401,
        data: <String, dynamic>{
          'message': 'البريد الإلكتروني غير صحيح أو غير مسجل',
        },
      ),
      type: DioExceptionType.badResponse,
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late List<Failure> unauthorized;

  void build(FakeAuthService authService) {
    unauthorized = <Failure>[];
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
    dio.httpClientAdapter = _UnauthorizedAdapter();
    dio.interceptors.add(
      AuthInterceptor(
        authService: authService,
        onUnauthorized: (failure) async {
          unauthorized.add(failure);
        },
      ),
    );
  }

  Future<void> request(String path) async {
    await expectLater(
      dio.get<dynamic>(path),
      throwsA(isA<DioException>()),
    );
    await pumpEventQueue();
  }

  test(
    'triggers onUnauthorized when an authenticated request gets 401',
    () async {
      build(FakeAuthService(token: 'token-1'));
      await request('/users/students');

      expect(unauthorized, hasLength(1));
      expect(unauthorized.single.statusCode, 401);
      expect(
        unauthorized.single.message,
        'البريد الإلكتروني غير صحيح أو غير مسجل',
      );
    },
  );

  test('does not trigger onUnauthorized for requests without Authorization '
      'header (P0-4)', () async {
    build(FakeAuthService());
    await request('/users/students');

    expect(unauthorized, isEmpty);
  });

  test('does not trigger onUnauthorized for public login/OTP 401s', () async {
    build(FakeAuthService(token: 'stale-token'));
    await request('/users/login');
    await request('/users/verify-otp');

    expect(unauthorized, isEmpty);
  });

  test('does not trigger when the request opts out', () async {
    build(FakeAuthService(token: 'token-1'));

    await expectLater(
      dio.get<dynamic>(
        '/users/students',
        options: Options(extra: {'skipAuthUnauthorized': true}),
      ),
      throwsA(isA<DioException>()),
    );
    await pumpEventQueue();

    expect(unauthorized, isEmpty);
  });
}
