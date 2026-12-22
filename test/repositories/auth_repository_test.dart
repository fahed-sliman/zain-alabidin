import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/errors/app_exception.dart';
import 'package:my_masjid/core/network/api_client.dart';
import 'package:my_masjid/data/repositories/auth_repository.dart';

import '../support/fakes.dart';

class StubApiClient extends ApiClient {
  StubApiClient() : super(authService: FakeAuthService());

  dynamic response;
  String? lastPath;
  Object? lastData;

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    lastPath = path;
    return response;
  }

  @override
  Future<dynamic> post(
    String path, {
    Object? data,
    Duration? receiveTimeout,
  }) async {
    lastPath = path;
    lastData = data;
    return response;
  }
}

void main() {
  late StubApiClient api;
  late ApiAuthRepository repository;

  setUp(() {
    api = StubApiClient();
    repository = ApiAuthRepository(api: api, authService: FakeAuthService());
  });

  test('requestOtp reads resendTime and every documented role', () async {
    for (final role in ['admin', 'super_admin', 'parent', 'teacher']) {
      api.response = <String, dynamic>{
        'message': 'OTP sent to your email',
        'resendTime': 120,
        'role': role,
      };

      final result = await repository.requestOtp(email: 'fahed@example.com');

      expect(api.lastPath, '/users/login');
      expect(api.lastData, {'email': 'fahed@example.com'});
      expect(result.resendAfterSeconds, 120);
      expect(result.role, role);
    }
  });

  test(
    'requestOtp accepts resendAfterSeconds and tolerates a missing cooldown',
    () async {
      api.response = <String, dynamic>{
        'resendAfterSeconds': '45',
        'role': 'ADMIN',
      };
      expect(
        (await repository.requestOtp(email: 'a@b.com')).resendAfterSeconds,
        45,
      );

      api.response = const <String, dynamic>{'role': 'parent'};
      final result = await repository.requestOtp(email: 'a@b.com');
      expect(result.resendAfterSeconds, isNull);
      expect(result.role, 'parent');
    },
  );

  test('verifyOtp unwraps a data envelope', () async {
    api.response = <String, dynamic>{
      'data': {'accessToken': 'token-1', 'role': 'super_admin'},
    };

    final session = await repository.verifyOtp(
      email: 'fahed@example.com',
      otp: '123456',
    );

    expect(api.lastPath, '/users/verify-otp');
    expect(session.token, 'token-1');
    expect(session.role, 'super_admin');
    expect(session.isSuperAdmin, isTrue);
  });

  test('verifyOtp rejects a response without a token', () async {
    api.response = const <String, dynamic>{'message': 'ok'};

    expect(
      () => repository.verifyOtp(email: 'a@b.com', otp: '123456'),
      throwsA(isA<AppException>()),
    );
  });
}
