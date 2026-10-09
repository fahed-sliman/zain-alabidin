import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'app/app_router.dart';
import 'app/injection.dart';
import 'app/my_app.dart';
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
      appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    },
  );

  runApp(MyApp(storageService: storageService));
}
