import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants/app_strings.dart';
import '../core/services/auth_service.dart';
import '../core/services/storage_service.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_bloc/theme_bloc.dart';
import '../core/theme/theme_bloc/theme_state.dart';
import '../cubits/app/app_cubit.dart';
import '../data/repositories/users_repository.dart';
import '../views/custom_splash_screen.dart';
import 'app_router.dart';
import 'injection.dart';

/// The composition root widget: theme, RTL direction and the route table.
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
          BlocProvider<AppCubit>(
            create: (_) => AppCubit(
              storageService: storageService,
              authService: getIt<AuthService>(),
              users: getIt<UsersRepository>(),
            ),
          ),
        ],
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: AppStrings.appName,
              navigatorKey: appNavigatorKey,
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
              routes: AppRouter.routes,
            );
          },
        ),
      ),
    );
  }
}
