import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'app/app_router.dart';
import 'app/injection.dart';
import 'app/my_app.dart';
import 'core/constants/app_strings.dart';
import 'core/services/auth_service.dart';
import 'core/services/push_notification_service.dart';
import 'core/services/connectivity_service.dart';
import 'core/services/crash_reporting_service.dart';
import 'core/services/session_hooks.dart';
import 'core/services/storage_service.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  }

  final storageService = await StorageService.init();
  await setupInjection(
    storageService: storageService,
    onUnauthorized: () async {
      // A 401 cannot call the API, so clear the device token locally only.
      await PushNotificationService.instance.clearToken(remote: false);
      await getIt<AuthService>().clearSession(notify: false);
      await storageService.clearSession();
      appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
        arguments: AppStrings.sessionExpired,
      );
    },
  );

  await getIt<ConnectivityService>().initialize();

  // Best-effort Android FCM setup. Safe no-op without google-services.json.
  SessionHooks.instance.beforeSessionCleared = () async {
    await PushNotificationService.instance.clearToken();
  };
  await PushNotificationService.instance.initialize();
  await CrashReportingService.initialize();

  runApp(MyApp(storageService: storageService));
}
