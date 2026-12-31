import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Best-effort Firebase Crashlytics wiring.
///
/// Disabled automatically when Firebase is not configured (e.g. no
/// google-services.json), so local/dev builds keep working unchanged.
class CrashReportingService {
  CrashReportingService._();

  static bool _initialized = false;

  static bool get isEnabled => _initialized;

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      // Keep debug runs out of Crashlytics; release builds collect crashes.
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        !kDebugMode,
      );
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        FirebaseCrashlytics.instance.recordFlutterFatalError(details);
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
      _initialized = true;
    } catch (e) {
      debugPrint('[Crashlytics] disabled: $e');
    }
  }
}
