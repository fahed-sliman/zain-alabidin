import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:my_masjid/core/constants/app_colors.dart';
import 'package:my_masjid/views/shared/widgets/app_card.dart';
import 'package:my_masjid/views/shared/widgets/app_header_bar.dart';
import 'package:my_masjid/views/shared/widgets/background_scaffold.dart';
import 'package:my_masjid/views/surah_saved/surachSaved.dart';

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
import 'cubits/profile/profile_cubit.dart';
import 'cubits/recitation/recitation_cubit.dart';
import 'models/child_model.dart';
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
                '/home': (context) {
                  final argument =
                      ModalRoute.of(context)?.settings.arguments as ChildModel?;
                  final child = argument ?? _storedChild();
                  return MultiBlocProvider(
                    providers: [
                      BlocProvider(create: (_) => NavigationCubit()),
                      BlocProvider(
                        create: (_) {
                          final cubit = HomeCubit();
                          if (child != null) {
                            cubit.loadDashboardData(child);
                          }
                          return cubit;
                        },
                      ),
                      BlocProvider(create: (_) => RecitationCubit()),
                      BlocProvider(
                        create: (_) => AttendanceCubit()..fetchAttendance(),
                      ),
                      BlocProvider(
                        create: (_) =>
                            AnnouncementsCubit()..fetchAnnouncements(),
                      ),
                      BlocProvider(
                        create: (context) => ProfileCubit(
                          storageService: context.read<StorageService>(),
                        ),
                      ),
                    ],
                    child: const MainWrapperScreen(),
                  );
                },
                '/courses': (_) => BlocProvider(
                  create: (_) => CoursesCubit(),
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

  ChildModel? _storedChild() {
    final childId = storageService.selectedChildId;
    if (childId == null || childId.isEmpty) return null;
    return ChildModel.mockById(childId);
  }
}

