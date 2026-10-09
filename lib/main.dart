import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:my_masjid/views/surah_saved/surah_list_screen.dart';

import 'app/injection.dart';
import 'core/services/auth_service.dart';
import 'data/repositories/announcements_repository.dart';
import 'data/repositories/attendance_repository.dart';
import 'data/repositories/courses_repository.dart';
import 'data/repositories/dashboard_repository.dart';
import 'data/repositories/notifications_repository.dart';
import 'data/repositories/recitation_repository.dart';
import 'data/repositories/student_repository.dart';

import 'core/constants/app_strings.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_bloc/theme_bloc.dart';
import 'core/theme/theme_bloc/theme_state.dart';
import 'cubits/app/app_cubit.dart';
import 'cubits/attendance/attendance_cubit.dart';
import 'cubits/announcements/announcements_cubit.dart';
import 'cubits/courses/courses_cubit.dart';
import 'cubits/home/home_cubit.dart';
import 'cubits/navigation/navigation_cubit.dart';
import 'cubits/notifications/notifications_cubit.dart';
import 'cubits/profile/profile_cubit.dart';
import 'cubits/recitation/recitation_cubit.dart';
import 'views/courses/courses_screen.dart';
import 'views/custom_splash_screen.dart';
import 'views/login/login_screen.dart';
import 'views/main_wrapper/main_wrapper_screen.dart';
import 'views/onboarding/onboarding_screen.dart';
import 'views/otp/otp_verification_screen.dart';
import 'views/select_child/select_child_screen.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  }

  final storageService = await StorageService.init();
  await setupInjection(storageService: storageService);

  runApp(MyApp(storageService: storageService));
}

class MyApp extends StatelessWidget {
  final StorageService storageService;

  const MyApp({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<StorageService>.value(
      value: storageService,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(
            create: (_) => ThemeBloc(storageService: storageService),
          ),
          BlocProvider<AppCubit>(create: (_) => AppCubit(storageService)),
        ],
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: AppStrings.appName,
              themeMode: themeState.themeMode,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              builder: (context, child) {
                return Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                );
              },
              home: const CustomSplashScreen(),
              routes: {
                '/onboarding': (_) => const OnboardingScreen(),
                '/login': (_) => const LoginScreen(),
                '/otp-verification': (context) {
                  final email =
                      ModalRoute.of(context)?.settings.arguments as String? ??
                      '';
                  return OtpVerificationScreen(email: email);
                },
                '/select_child': (_) => const SelectChildScreen(),
                '/home': (_) {
                  return MultiBlocProvider(
                    providers: [
                      BlocProvider(create: (_) => NavigationCubit()),
                      BlocProvider(
                        create: (_) => HomeCubit(
                          dashboardRepository: getIt<DashboardRepository>(),
                        )..loadDashboard(),
                      ),
                      BlocProvider(
                        create: (_) => RecitationCubit(
                          recitationRepository: getIt<RecitationRepository>(),
                        ),
                      ),
                      BlocProvider(
                        create: (_) => NotificationsCubit(
                          notificationsRepository:
                              getIt<NotificationsRepository>(),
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
                          announcementsRepository:
                              getIt<AnnouncementsRepository>(),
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
                },
                '/courses': (_) => BlocProvider(
                  create: (_) => CoursesCubit(
                    coursesRepository: getIt<CoursesRepository>(),
                  ),
                  child: const CoursesScreen(),
                ),
                '/surah-list': (_) => SurahListScreen(),
              },
            );
          },
        ),
      ),
    );
  }
}
