import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/app/app_router.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/cubits/app/app_cubit.dart';
import 'package:my_masjid/cubits/app/app_state.dart';
import 'package:my_masjid/models/student_model.dart';
import 'package:my_masjid/views/custom_splash_screen.dart';
import 'package:my_masjid/views/login/login_screen.dart';
import 'package:my_masjid/views/onboarding/onboarding_screen.dart';
import 'package:my_masjid/views/otp/otp_verification_screen.dart';
import 'package:my_masjid/views/select_child/select_child_screen.dart';

import '../support/fakes.dart';

const childA = StudentModel(id: 's1', firstName: 'أحمد', lastName: 'محمد');
const childB = StudentModel(id: 's2', firstName: 'سارة', lastName: 'محمد');

void main() {
  tearDown(() => getIt.reset());

  group('CustomSplashScreen', () {
    testWidgets('shows the splash art, then routes to login', (tester) async {
      final services = await TestServices(
        prefs: <String, Object>{'show_onboarding': false},
      ).register();
      final cubit = AppCubit(
        storageService: services.storage,
        authService: services.authService,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        appWithProviders(
          routes: stubRoutes(),
          home: BlocProvider<AppCubit>.value(
            value: cubit,
            child: const CustomSplashScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsWidgets);

      await tester.pump(const Duration(seconds: 2));
      await pumpFrames(tester);

      expect(cubit.state, isA<AppNavigateToLogin>());
      expect(find.text(AppRoutes.login), findsOneWidget);
    });
  });

  group('OnboardingScreen', () {
    testWidgets('renders the first page', (tester) async {
      await usePhoneSurface(tester);
      final services = await TestServices().register();

      await tester.pumpWidget(
        appWithProviders(
          home: const OnboardingScreen(),
          storage: services.storage,
          routes: stubRoutes(),
        ),
      );
      await tester.pump();

      expect(find.text('متابعة الحفظ والتسميع'), findsOneWidget);
      expect(find.text(AppStrings.skip), findsOneWidget);
    });

    testWidgets('skipping marks onboarding seen and goes to login', (
      tester,
    ) async {
      await usePhoneSurface(tester);
      final services = await TestServices().register();

      await tester.pumpWidget(
        appWithProviders(
          home: const OnboardingScreen(),
          storage: services.storage,
          routes: stubRoutes(),
        ),
      );
      await tester.pump();

      expect(services.storage.showOnboarding, isTrue);

      await tester.tap(find.text(AppStrings.skip));
      await pumpFrames(tester);

      expect(services.storage.showOnboarding, isFalse);
      expect(find.text(AppRoutes.login), findsOneWidget);
    });
  });

  group('LoginScreen', () {
    testWidgets('sends the OTP and routes to verification on success', (
      tester,
    ) async {
      final services = await TestServices().register();

      await tester.pumpWidget(
        appWithProviders(home: const LoginScreen(), routes: stubRoutes()),
      );
      await tester.pump();

      expect(find.text(AppStrings.salam), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'parent@example.com');
      await tester.tap(find.text(AppStrings.sendOtp));
      await pumpFrames(tester);

      expect(services.authRepository.requestOtpCalls, 1);
      expect(find.text(AppRoutes.otpVerification), findsOneWidget);
      expect(find.text('الدخول كمسؤول (تجريبي)'), findsNothing);
    });

    testWidgets('shows the session-expired message passed by the 401 handler', (
      tester,
    ) async {
      await usePhoneSurface(tester);
      await TestServices().register();

      await tester.pumpWidget(
        appWithProviders(
          home: const LoginScreen(
            sessionExpiredMessage: AppStrings.sessionExpired,
          ),
          routes: stubRoutes(),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(AppStrings.sessionExpired), findsOneWidget);
    });

    testWidgets('shows a snackbar when the request fails', (tester) async {
      await TestServices(
        authRepository: FakeAuthRepository(
          requestOtpError: appError('تعذّر الإرسال'),
        ),
      ).register();

      await tester.pumpWidget(
        appWithProviders(home: const LoginScreen(), routes: stubRoutes()),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextFormField), 'parent@example.com');
      await tester.tap(find.text(AppStrings.sendOtp));
      await tester.pump();
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text('تعذّر الإرسال'),
        ),
        findsOneWidget,
      );
    });
  });

  group('OtpVerificationScreen', () {
    testWidgets('verifying the code routes to select-child', (tester) async {
      final services = await TestServices().register();

      await tester.pumpWidget(
        appWithProviders(
          home: const OtpVerificationScreen(email: 'parent@example.com'),
          storage: services.storage,
          routes: stubRoutes(),
        ),
      );
      await tester.pump();

      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(6));
      for (var i = 0; i < 6; i++) {
        await tester.enterText(fields.at(i), '1');
      }
      await tester.pump();

      await tester.tap(find.text(AppStrings.verifyButton));
      await pumpFrames(tester);

      expect(services.authRepository.verifyOtpCalls, 1);
      expect(find.text(AppRoutes.selectChild), findsOneWidget);
    });

    testWidgets('hides the timer once it reaches zero', (tester) async {
      await usePhoneSurface(tester);
      final services = await TestServices().register();

      await tester.pumpWidget(
        appWithProviders(
          home: const OtpVerificationScreen(
            email: 'parent@example.com',
            resendAfterSeconds: 1,
          ),
          storage: services.storage,
          routes: stubRoutes(),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();

      expect(find.text('00:00'), findsNothing);
      expect(find.text(AppStrings.resendCode), findsOneWidget);
    });

    testWidgets('routes to admin when verify-otp omits an admin role', (
      tester,
    ) async {
      final services = await TestServices(
        authRepository: FakeAuthRepository(token: 'admin-token'),
      ).register();

      await tester.pumpWidget(
        appWithProviders(
          home: const OtpVerificationScreen(
            email: 'fahed@example.com',
            role: 'admin',
          ),
          storage: services.storage,
          routes: stubRoutes(),
        ),
      );
      await tester.pump();

      final fields = find.byType(TextFormField);
      for (var i = 0; i < 6; i++) {
        await tester.enterText(fields.at(i), '1');
      }
      await tester.tap(find.text(AppStrings.verifyButton));
      await pumpFrames(tester);

      expect(services.authService.role, 'admin');
      expect(find.text(AppRoutes.admin), findsOneWidget);
    });

    testWidgets('teacher login cannot enter the parent shell', (tester) async {
      final services = await TestServices(
        authRepository: FakeAuthRepository(token: 'teacher-token'),
      ).register();

      await tester.pumpWidget(
        appWithProviders(
          home: const OtpVerificationScreen(
            email: 'teacher@example.com',
            role: 'teacher',
          ),
          storage: services.storage,
          routes: stubRoutes(),
        ),
      );
      await tester.pump();

      final fields = find.byType(TextFormField);
      for (var i = 0; i < 6; i++) {
        await tester.enterText(fields.at(i), '1');
      }
      await tester.tap(find.text(AppStrings.verifyButton));
      await pumpFrames(tester);

      expect(find.text(AppRoutes.teacher), findsOneWidget);
      expect(find.text(AppRoutes.selectChild), findsNothing);
      expect(find.text(AppRoutes.admin), findsNothing);
    });
  });

  group('SelectChildScreen', () {
    testWidgets('lists the children and selects one', (tester) async {
      final services = await TestServices(
        studentRepository: FakeStudentRepository(
          students: const [childA, childB],
        ),
      ).register();

      await tester.pumpWidget(
        appWithProviders(
          home: const SelectChildScreen(),
          storage: services.storage,
          routes: stubRoutes(),
        ),
      );
      await pumpFrames(tester);

      expect(find.text(AppStrings.selectChildTitle), findsOneWidget);
      expect(find.text('أحمد محمد'), findsOneWidget);
      expect(find.text('سارة محمد'), findsOneWidget);

      await tester.tap(find.text('سارة محمد'));
      await pumpFrames(tester);

      expect(services.storage.selectedChildId, 's2');
      expect(services.authService.studentId, 's2');
      expect(find.text(AppRoutes.home), findsOneWidget);
    });
  });
}
