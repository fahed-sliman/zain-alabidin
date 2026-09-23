import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:my_masjid/views/courses/courses_screen.dart';

import 'core/theme/app_theme.dart';
import 'cubits/courses/courses_cubit.dart';
import 'cubits/home/home_cubit.dart';
import 'views/custom_splash_screen.dart';
import 'views/home/home_screen.dart';
import 'views/login/login_screen.dart';
import 'views/onboarding/onboarding_screen.dart';
import 'views/otp/otp_verification_screen.dart';
import 'views/select_child/select_child_screen.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  }

  bool isAndroid12OrHigher = false;

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    isAndroid12OrHigher = androidInfo.version.sdkInt >= 31;
  }

  runApp(MyApp(isAndroid12OrHigher: isAndroid12OrHigher));
}

class MyApp extends StatelessWidget {
  final bool isAndroid12OrHigher;
  const MyApp({super.key, required this.isAndroid12OrHigher});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App',
      themeMode: ThemeMode.light,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },

      home: isAndroid12OrHigher
          ? const CustomSplashScreen()
          : const OnboardingScreen(),

      routes: {
        '/onboarding': (_) => const OnboardingScreen(),
        '/login': (_) => const LoginScreen(),
        '/otp-verification': (context) {
          final email = ModalRoute.of(context)?.settings.arguments as String? ?? '';
          return OtpVerificationScreen(email: email);
        },
        '/select_child': (_) => const SelectChildScreen(),
        '/home': (_) => BlocProvider(
          create: (_) => HomeCubit(),
          child: const HomeScreen(),
        ),
        '/courses': (_) => BlocProvider(
          create: (_) => CoursesCubit(),
          child: const CoursesScreen(),
        )
      },
    );
  }
}