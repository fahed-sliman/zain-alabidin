import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/app/app_cubit.dart';
import 'package:my_masjid/cubits/app/app_state.dart';

import '../support/fakes.dart';

void main() {
  testWidgets('routes to onboarding when it has not been seen', (tester) async {
    final storage = await createStorageService(
      values: <String, Object>{'show_onboarding': true},
    );
    final cubit = AppCubit(
      storageService: storage,
      authService: FakeAuthService(),
    );

    unawaited(cubit.checkInitialRoute());
    await tester.pump(const Duration(seconds: 2));

    expect(cubit.state, isA<AppNavigateToOnboarding>());
    await cubit.close();
  });

  testWidgets('routes to login when the session is not authenticated', (
    tester,
  ) async {
    final storage = await createStorageService(
      values: <String, Object>{'show_onboarding': false},
    );
    final cubit = AppCubit(
      storageService: storage,
      authService: FakeAuthService(),
    );

    unawaited(cubit.checkInitialRoute());
    await tester.pump(const Duration(seconds: 2));

    expect(cubit.state, isA<AppNavigateToLogin>());
    await cubit.close();
  });

  testWidgets('routes to select-child when no child is stored', (tester) async {
    final storage = await createStorageService(
      values: <String, Object>{'show_onboarding': false},
    );
    final cubit = AppCubit(
      storageService: storage,
      authService: FakeAuthService(token: 'token'),
    );

    unawaited(cubit.checkInitialRoute());
    await tester.pump(const Duration(seconds: 2));

    expect(cubit.state, isA<AppNavigateToSelectChild>());
    await cubit.close();
  });

  testWidgets('routes to the admin shell when the role is admin', (
    tester,
  ) async {
    final storage = await createStorageService(
      values: <String, Object>{'show_onboarding': false},
    );
    final cubit = AppCubit(
      storageService: storage,
      authService: FakeAuthService(token: 'token', role: 'ADMIN'),
    );

    unawaited(cubit.checkInitialRoute());
    await tester.pump(const Duration(seconds: 2));

    expect(cubit.state, isA<AppNavigateToAdmin>());
    await cubit.close();
  });

  testWidgets('routes to the teacher shell when the role is teacher', (
    tester,
  ) async {
    final storage = await createStorageService(
      values: <String, Object>{'show_onboarding': false},
    );
    final cubit = AppCubit(
      storageService: storage,
      authService: FakeAuthService(token: 'token', role: 'teacher'),
    );

    unawaited(cubit.checkInitialRoute());
    await tester.pump(const Duration(seconds: 2));

    expect(cubit.state, isA<AppNavigateToTeacher>());
    await cubit.close();
  });

  testWidgets('treats an unknown role as a parent session', (tester) async {
    final storage = await createStorageService(
      values: <String, Object>{'show_onboarding': false},
    );
    final cubit = AppCubit(
      storageService: storage,
      authService: FakeAuthService(token: 'token', role: 'unexpected_role'),
    );

    unawaited(cubit.checkInitialRoute());
    await tester.pump(const Duration(seconds: 2));

    expect(cubit.state, isA<AppNavigateToSelectChild>());
    await cubit.close();
  });

  testWidgets('routes straight home when a child is already stored', (
    tester,
  ) async {
    final storage = await createStorageService(
      values: <String, Object>{'show_onboarding': false},
    );
    final cubit = AppCubit(
      storageService: storage,
      authService: FakeAuthService(token: 'token', studentId: 's1'),
    );

    unawaited(cubit.checkInitialRoute());
    await tester.pump(const Duration(seconds: 2));

    expect(cubit.state, isA<AppNavigateToHome>());
    expect((cubit.state as AppNavigateToHome).childId, 's1');
    await cubit.close();
  });
}
