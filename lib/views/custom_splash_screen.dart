import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import '../app/app_router.dart';
import '../core/constants/app_assets.dart';
import '../core/constants/app_colors.dart';
import '../core/services/push_notification_service.dart';
import '../cubits/app/app_cubit.dart';
import '../cubits/app/app_state.dart';

class CustomSplashScreen extends StatefulWidget {
  const CustomSplashScreen({super.key});

  @override
  State<CustomSplashScreen> createState() => _CustomSplashScreenState();
}

class _CustomSplashScreenState extends State<CustomSplashScreen> {
  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      FlutterNativeSplash.remove();
    }
    context.read<AppCubit>().checkInitialRoute();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppCubit, AppState>(
      listener: (context, state) {
        if (state is AppNavigateToOnboarding) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
        } else if (state is AppNavigateToLogin) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
        } else if (state is AppNavigateToAdmin) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.admin).then((_) {
            PushNotificationService.instance.requestPermissionAfterNavigation();
          });
        } else if (state is AppNavigateToTeacher) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.teacher).then((_) {
            PushNotificationService.instance.requestPermissionAfterNavigation();
          });
        } else if (state is AppNavigateToSelectChild) {
          Navigator.of(context)
              .pushReplacementNamed(AppRoutes.selectChild)
              .then((_) {
            PushNotificationService.instance.requestPermissionAfterNavigation();
          });
        } else if (state is AppNavigateToHome) {
          if (state.childId.isEmpty) {
            Navigator.of(context)
                .pushReplacementNamed(AppRoutes.selectChild)
                .then((_) {
              PushNotificationService.instance
                  .requestPermissionAfterNavigation();
            });
          } else {
            Navigator.of(context).pushReplacementNamed(AppRoutes.home).then((_) {
              PushNotificationService.instance
                  .requestPermissionAfterNavigation();
            });
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SizedBox.expand(
          child: Image.asset(AppAssets.splash, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
