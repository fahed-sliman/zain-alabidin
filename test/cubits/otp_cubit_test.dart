import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/cubits/otp/otp_cubit.dart';
import 'package:my_masjid/cubits/otp/otp_state.dart';

import '../support/fakes.dart';

void main() {
  group('OtpState', () {
    test('isOtpValid requires the full code length', () {
      const state = OtpState();
      expect(state.isOtpValid, isFalse);
      expect(state.copyWith(otpCode: '123').isOtpValid, isFalse);
      expect(state.copyWith(otpCode: '123456').isOtpValid, isTrue);
    });

    test('formattedTimer renders mm:ss', () {
      expect(const OtpState().formattedTimer, '00:00');
      expect(const OtpState(resendTimer: 5).formattedTimer, '00:05');
      expect(const OtpState(resendTimer: 65).formattedTimer, '01:05');
    });
  });

  group('OtpCubit.verifyOtp', () {
    test('writes the token, flips the login flag and succeeds', () async {
      final repository = FakeAuthRepository(token: 'access-abc');
      final authService = FakeAuthService();
      final storage = await createStorageService();
      final cubit = OtpCubit(
        authRepository: repository,
        authService: authService,
        storageService: storage,
        email: 'parent@example.com',
      );
      addTearDown(cubit.close);

      cubit.otpChanged('123456');
      await cubit.verifyOtp();

      expect(cubit.state.status, OtpStatus.success);
      expect(cubit.state.isAdmin, isFalse);
      expect(repository.verifyOtpCalls, 1);
      expect(repository.verifiedOtps, <String>['123456']);
      expect(authService.token, 'access-abc');
      expect(authService.role, '');
      expect(storage.isLoggedIn, isTrue);
    });

    test('persists the admin role and flags the session', () async {
      final repository = FakeAuthRepository(
        token: 'admin-token',
        role: ' Admin ',
      );
      final authService = FakeAuthService();
      final cubit = OtpCubit(
        authRepository: repository,
        authService: authService,
        email: 'admin@example.com',
      );
      addTearDown(cubit.close);

      cubit.otpChanged('123456');
      await cubit.verifyOtp();

      expect(cubit.state.status, OtpStatus.success);
      expect(cubit.state.isAdmin, isTrue);
      expect(authService.token, 'admin-token');
      expect(authService.role, 'admin');
      expect(await authService.isAdmin(), isTrue);
    });

    test('uses the login role when verify-otp omits it', () async {
      final repository = FakeAuthRepository(token: 'admin-token');
      final authService = FakeAuthService();
      final cubit = OtpCubit(
        authRepository: repository,
        authService: authService,
        email: 'fahed@example.com',
        loginRole: 'super_admin',
      );
      addTearDown(cubit.close);

      cubit.otpChanged('123456');
      await cubit.verifyOtp();

      expect(cubit.state.status, OtpStatus.success);
      expect(cubit.state.isAdmin, isTrue);
      expect(authService.token, 'admin-token');
      expect(authService.role, 'super_admin');
      expect(await authService.isSuperAdmin(), isTrue);
    });

    test('a role returned by verify-otp wins over the login role', () async {
      final repository = FakeAuthRepository(
        token: 'parent-token',
        role: 'parent',
      );
      final authService = FakeAuthService();
      final cubit = OtpCubit(
        authRepository: repository,
        authService: authService,
        email: 'fahed@example.com',
        loginRole: 'admin',
      );
      addTearDown(cubit.close);

      cubit.otpChanged('123456');
      await cubit.verifyOtp();

      expect(cubit.state.status, OtpStatus.success);
      expect(cubit.state.isAdmin, isFalse);
      expect(authService.role, 'parent');
    });

    test('teacher accounts are persisted and routed to teacher shell', () async {
      final repository = FakeAuthRepository(token: 'teacher-token');
      final authService = FakeAuthService();
      final storage = await createStorageService();
      final cubit = OtpCubit(
        authRepository: repository,
        authService: authService,
        storageService: storage,
        email: 'teacher@example.com',
        loginRole: 'teacher',
      );
      addTearDown(cubit.close);

      cubit.otpChanged('123456');
      await cubit.verifyOtp();

      expect(cubit.state.status, OtpStatus.success);
      expect(cubit.state.isTeacher, isTrue);
      expect(cubit.state.isAdmin, isFalse);
      expect(authService.token, 'teacher-token');
      expect(authService.role, 'teacher');
      expect(storage.isLoggedIn, isTrue);
    });

    test('rejects a code that is too short without calling the API', () async {
      final repository = FakeAuthRepository();
      final cubit = OtpCubit(
        authRepository: repository,
        email: 'parent@example.com',
      );
      addTearDown(cubit.close);

      cubit.otpChanged('123');
      await cubit.verifyOtp();

      expect(cubit.state.status, OtpStatus.failure);
      expect(cubit.state.errorMessage, AppStrings.otpInvalidError);
      expect(repository.verifyOtpCalls, 0);
    });

    test('fails when no email was supplied', () async {
      final repository = FakeAuthRepository();
      final cubit = OtpCubit(authRepository: repository);
      addTearDown(cubit.close);

      cubit.otpChanged('123456');
      await cubit.verifyOtp();

      expect(cubit.state.status, OtpStatus.failure);
      expect(cubit.state.errorMessage, AppStrings.errorOccurred);
      expect(repository.verifyOtpCalls, 0);
    });

    test('maps an AppException to its failure message', () async {
      final repository = FakeAuthRepository(
        verifyOtpError: appError('رمز خاطئ'),
      );
      final cubit = OtpCubit(
        authRepository: repository,
        email: 'parent@example.com',
      );
      addTearDown(cubit.close);

      cubit.otpChanged('123456');
      await cubit.verifyOtp();

      expect(cubit.state.status, OtpStatus.failure);
      expect(cubit.state.errorMessage, 'رمز خاطئ');
    });

    test('uses the generic message for unexpected errors', () async {
      final repository = FakeAuthRepository(verifyOtpError: Exception('boom'));
      final cubit = OtpCubit(
        authRepository: repository,
        email: 'parent@example.com',
      );
      addTearDown(cubit.close);

      cubit.otpChanged('123456');
      await cubit.verifyOtp();

      expect(cubit.state.status, OtpStatus.failure);
      expect(cubit.state.errorMessage, AppStrings.errorOccurred);
    });
  });

  group('OtpCubit.resendCode', () {
    test('is a no-op while the resend timer is running', () async {
      final repository = FakeAuthRepository();
      final cubit = OtpCubit(
        authRepository: repository,
        email: 'parent@example.com',
      );
      addTearDown(cubit.close);

      expect(cubit.state.canResend, isFalse);
      await cubit.resendCode();

      expect(repository.requestOtpCalls, 0);
    });

    testWidgets('re-requests the OTP once resending is allowed', (
      tester,
    ) async {
      final repository = FakeAuthRepository();
      final cubit = OtpCubit(
        authRepository: repository,
        email: 'parent@example.com',
      );

      await tester.pump(const Duration(seconds: 121));
      expect(cubit.state.canResend, isTrue);
      expect(cubit.state.formattedTimer, '00:00');

      await cubit.resendCode();
      await tester.pump();

      expect(repository.requestOtpCalls, 1);
      expect(repository.requestedEmails, <String>['parent@example.com']);
      expect(cubit.state.canResend, isFalse);

      // Cancel the restarted timer before the binding checks for pending timers.
      await cubit.close();
    });
  });
}
