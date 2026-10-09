import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/services/auth_service.dart';
import '../core/services/storage_service.dart';
import '../cubits/announcements/announcements_cubit.dart';
import '../cubits/attendance/attendance_cubit.dart';
import '../cubits/courses/courses_cubit.dart';
import '../cubits/home/home_cubit.dart';
import '../cubits/navigation/navigation_cubit.dart';
import '../cubits/notifications/notifications_cubit.dart';
import '../cubits/profile/profile_cubit.dart';
import '../cubits/recitation/recitation_cubit.dart';
import '../data/repositories/announcements_repository.dart';
import '../data/repositories/attendance_repository.dart';
import '../data/repositories/courses_repository.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/notifications_repository.dart';
import '../data/repositories/recitation_repository.dart';
import '../data/repositories/student_repository.dart';
import '../views/courses/courses_screen.dart';
import '../views/login/login_screen.dart';
import '../views/main_wrapper/main_wrapper_screen.dart';
import '../views/onboarding/onboarding_screen.dart';
import '../views/otp/otp_verification_screen.dart';
import '../views/select_child/select_child_screen.dart';
import '../views/surah_saved/surah_list_screen.dart';
import 'injection.dart';

/// Route names — the single source of truth for `Navigator` calls.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String otpVerification = '/otp-verification';
  static const String selectChild = '/select_child';
  static const String home = '/home';
  static const String courses = '/courses';
  static const String surahList = '/surah-list';
}

/// Global navigator key so non-UI layers (e.g. the `401` handler) can navigate.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// The `MaterialApp.routes` table.
abstract final class AppRouter {
  static Map<String, WidgetBuilder> get routes => {
    AppRoutes.onboarding: (_) => const OnboardingScreen(),
    AppRoutes.login: (_) => const LoginScreen(),
    AppRoutes.otpVerification: (context) {
      final email = ModalRoute.of(context)?.settings.arguments as String? ?? '';
      return OtpVerificationScreen(email: email);
    },
    AppRoutes.selectChild: (_) => const SelectChildScreen(),
    AppRoutes.home: (_) => _home(),
    AppRoutes.courses: (_) => BlocProvider(
      create: (_) =>
          CoursesCubit(coursesRepository: getIt<CoursesRepository>()),
      child: const CoursesScreen(),
    ),
    AppRoutes.surahList: (_) => const SurahListScreen(),
  };

  static Widget _home() {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NavigationCubit()),
        BlocProvider(
          create: (_) =>
              HomeCubit(dashboardRepository: getIt<DashboardRepository>())
                ..loadDashboard(),
        ),
        BlocProvider(
          create: (_) => RecitationCubit(
            recitationRepository: getIt<RecitationRepository>(),
          ),
        ),
        BlocProvider(
          create: (_) => NotificationsCubit(
            notificationsRepository: getIt<NotificationsRepository>(),
          )..fetchNotifications(),
        ),
        BlocProvider(
          create: (_) => AttendanceCubit(
            attendanceRepository: getIt<AttendanceRepository>(),
            coursesRepository: getIt<CoursesRepository>(),
          )..initialize(),
        ),
        BlocProvider(
          create: (_) => AnnouncementsCubit(
            announcementsRepository: getIt<AnnouncementsRepository>(),
          )..fetchAnnouncements(),
        ),
        BlocProvider(
          create: (_) => ProfileCubit(
            studentRepository: getIt<StudentRepository>(),
            storageService: getIt<StorageService>(),
            authService: getIt<AuthService>(),
          ),
        ),
      ],
      child: const MainWrapperScreen(),
    );
  }
}
