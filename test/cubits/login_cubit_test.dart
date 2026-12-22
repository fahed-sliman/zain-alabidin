import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/cubits/login/login_cubit.dart';
import 'package:my_masjid/cubits/login/login_state.dart';

import '../support/fakes.dart';

void main() {
  group('LoginCubit.emailChanged', () {
    test('trims whitespace and resets the status', () async {
      final cubit = LoginCubit(authRepository: FakeAuthRepository());
      addTearDown(cubit.close);

      cubit.emailChanged('  parent@example.com  ');

      expect(cubit.state.email, 'parent@example.com');
      expect(cubit.state.status, LoginStatus.initial);
      expect(cubit.state.isValidEmail, isTrue);
    });
  });

  group('LoginCubit.sendVerificationCode', () {
    test('rejects an invalid email without hitting the API', () async {
      final repository = FakeAuthRepository();
      final cubit = LoginCubit(authRepository: repository);
      addTearDown(cubit.close);

      cubit.emailChanged('not-an-email');
      await cubit.sendVerificationCode();

      expect(cubit.state.status, LoginStatus.failure);
      expect(cubit.state.errorMessage, AppStrings.emailInvalidError);
      expect(repository.requestOtpCalls, 0);
    });

    test('loading -> success and forwards the trimmed email', () async {
      final repository = FakeAuthRepository();
      final cubit = LoginCubit(authRepository: repository);
      addTearDown(cubit.close);

      final statuses = <LoginStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

      cubit.emailChanged('parent@example.com');
      await cubit.sendVerificationCode();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(
        statuses,
        containsAllInOrder(<LoginStatus>[
          LoginStatus.loading,
          LoginStatus.success,
        ]),
      );
      expect(cubit.state.status, LoginStatus.success);
      expect(repository.requestOtpCalls, 1);
      expect(repository.requestedEmails, <String>['parent@example.com']);
    });

    test('forwards the login role and resend cooldown to the state', () async {
      final repository = FakeAuthRepository(
        loginRole: 'super_admin',
        resendAfterSeconds: 120,
      );
      final cubit = LoginCubit(authRepository: repository);
      addTearDown(cubit.close);

      cubit.emailChanged('fahed@example.com');
      await cubit.sendVerificationCode();

      expect(cubit.state.status, LoginStatus.success);
      expect(cubit.state.role, 'super_admin');
      expect(cubit.state.resendAfterSeconds, 120);
    });

    test('maps an AppException to its failure message', () async {
      final repository = FakeAuthRepository(
        requestOtpError: appError('تعذّر إرسال الرمز'),
      );
      final cubit = LoginCubit(authRepository: repository);
      addTearDown(cubit.close);

      cubit.emailChanged('parent@example.com');
      await cubit.sendVerificationCode();

      expect(cubit.state.status, LoginStatus.failure);
      expect(cubit.state.errorMessage, 'تعذّر إرسال الرمز');
    });

    test('uses the generic message for unexpected errors', () async {
      final repository = FakeAuthRepository(requestOtpError: Exception('boom'));
      final cubit = LoginCubit(authRepository: repository);
      addTearDown(cubit.close);

      cubit.emailChanged('parent@example.com');
      await cubit.sendVerificationCode();

      expect(cubit.state.status, LoginStatus.failure);
      expect(cubit.state.errorMessage, AppStrings.sendOtpError);
    });
  });
}
