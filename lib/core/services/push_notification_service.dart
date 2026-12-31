import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../app/app_router.dart';
import '../../app/injection.dart';
import '../constants/app_endpoints.dart';
import '../constants/app_strings.dart';
import '../network/api_client.dart';
import 'auth_service.dart';

/// Handles Android FCM: permission, token upload/clear, foreground display, taps.
///
/// No iOS Firebase integration (by decision). All operations are best-effort and
/// no-op when Firebase isn't configured (e.g. missing google-services.json).
class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _enabled = false;
  String? _lastToken;
  StreamSubscription<String>? _tokenSub;
  static const String _channelId = 'masjid_announcements';
  static const String _channelName = 'إعلانات المسجد';

  bool get isEnabled => _enabled;

  Future<void> initialize() async {
    if (_initialized || kIsWeb || !Platform.isAndroid) return;
    _initialized = true;
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('[FCM] Firebase.initializeApp skipped: $e');
      return;
    }

    try {
      const androidInit = AndroidInitializationSettings(
        '@mipmap/launcher_icon',
      );
      const initSettings = InitializationSettings(android: androidInit);
      await _local.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (response) {
          _openNotificationsScreen(response.payload);
        },
      );
      const channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'إشعارات إعلانات وتحديثات المسجد',
        importance: Importance.high,
      );
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);

      FirebaseMessaging.onMessage.listen(_showForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        final type = (message.data['type'] ?? message.data['notificationType'] ?? '')
            .toString();
        _openNotificationsScreen(_payloadForType(type));
      });
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) {
        final type = (initial.data['type'] ?? initial.data['notificationType'] ?? '')
            .toString();
        final payload = _payloadForType(type);
        // Defer until navigator is ready.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _openNotificationsScreen(payload),
        );
      }

      _tokenSub = FirebaseMessaging.instance.onTokenRefresh.listen((t) {
        _lastToken = t;
        _uploadToken(t);
      });

      _enabled = true;
      debugPrint('[FCM] initialized');
    } catch (e) {
      debugPrint('[FCM] init failed: $e');
      _enabled = false;
    }
  }

  /// Call from a UI context after login/startup to request permission (Android 13+)
  /// with a rationale dialog, then upload token.
  Future<void> requestPermissionAndSyncToken(BuildContext context) async {
    if (!_enabled || kIsWeb || !Platform.isAndroid) return;
    try {
      final settings = await FirebaseMessaging.instance
          .getNotificationSettings();
      var status = settings.authorizationStatus;
      if (status == AuthorizationStatus.notDetermined) {
        if (!context.mounted) return;
        final agreed = await _showRationale(context);
        if (!agreed) return;
        final requested = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        status = requested.authorizationStatus;
      }
      if (status == AuthorizationStatus.authorized ||
          status == AuthorizationStatus.provisional) {
        await syncToken();
      }
    } catch (e) {
      debugPrint('[FCM] permission/sync failed: $e');
    }
  }

  /// Requests from the current route context (safe after a navigation event).
  void requestPermissionAfterNavigation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = appNavigatorKey.currentContext;
      if (context != null) {
        requestPermissionAndSyncToken(context);
      }
    });
  }

  Future<bool> _showRationale(BuildContext context) async {
    if (!context.mounted) return false;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.notificationPermissionTitle),
        content: const Text(AppStrings.notificationPermissionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.notificationPermissionLater),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.notificationPermissionAllow),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> syncToken() async {
    if (!_enabled) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return;
      _lastToken = token;
      await _uploadToken(token);
    } catch (e) {
      debugPrint('[FCM] getToken failed: $e');
    }
  }

  Future<void> _uploadToken(String token) async {
    try {
      if (!getIt.isRegistered<ApiClient>() ||
          !getIt.isRegistered<AuthService>()) {
        return;
      }
      final auth = getIt<AuthService>();
      if (!await auth.isAuthenticated()) return;
      final api = getIt<ApiClient>();
      await api.patch(AppEndpoints.fcmToken, data: {'token': token});
      debugPrint('[FCM] token uploaded');
    } catch (e) {
      debugPrint('[FCM] token upload failed: $e');
    }
  }

  /// Best-effort clear on logout. On 401 call [clearLocalOnly].
  Future<void> clearToken({bool remote = true}) async {
    try {
      final token =
          _lastToken ??
          (_enabled ? await FirebaseMessaging.instance.getToken() : null);
      if (remote &&
          token != null &&
          token.isNotEmpty &&
          getIt.isRegistered<ApiClient>()) {
        try {
          final auth = getIt<AuthService>();
          if (await auth.isAuthenticated()) {
            await getIt<ApiClient>().delete(AppEndpoints.fcmToken);
          }
        } catch (e) {
          debugPrint('[FCM] remote token clear failed: $e');
        }
      }
      if (_enabled) {
        await FirebaseMessaging.instance.deleteToken();
      }
    } catch (e) {
      debugPrint('[FCM] clearToken failed: $e');
    } finally {
      _lastToken = null;
    }
  }

  Future<void> clearLocalOnly() async {
    _lastToken = null;
    try {
      if (_enabled) await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
  }

  Future<void> _showForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    final title =
        notification?.title ??
        message.data['title']?.toString() ??
        AppStrings.notificationsTitle;
    final body = notification?.body ?? message.data['body']?.toString() ?? '';
    if (title.isEmpty && body.isEmpty) return;
    final type = (message.data['type'] ?? message.data['notificationType'] ?? '')
        .toString()
        .toLowerCase();
    final payload = _payloadForType(type);
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.high,
      priority: Priority.high,
    );
    await _local.show(
      message.hashCode,
      title,
      body,
      const NotificationDetails(android: androidDetails),
      payload: payload,
    );
  }

  String _payloadForType(String type) {
    final normalized = type.toLowerCase();
    if (normalized.contains('attend') ||
        normalized.contains('absence') ||
        normalized.contains('absent') ||
        normalized.contains('late') ||
        normalized.contains('present') ||
        normalized.contains('حضور') ||
        normalized.contains('غياب')) {
      return 'attendance';
    }
    if (normalized.contains('note') || normalized.contains('ملاحظة')) {
      return 'notes';
    }
    if (normalized.contains('recit') || normalized.contains('quran') || normalized.contains('تسميع')) {
      return 'recitation';
    }
    return 'notifications';
  }

  void _openNotificationsScreen([String? payload]) {
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    () async {
      try {
        final auth = getIt<AuthService>();
        if (await auth.isAdmin()) {
          nav.pushNamed(AppRoutes.adminNotifications);
          return;
        }
      } catch (_) {}
      switch (payload) {
        case 'attendance':
          nav.pushNamed(AppRoutes.attendance);
          return;
        case 'notes':
          nav.pushNamed(AppRoutes.notes);
          return;
        case 'recitation':
          nav.pushNamed(AppRoutes.mainWrapper);
          return;
        default:
          nav.pushNamed(AppRoutes.notifications);
      }
    }();
  }

  Future<void> dispose() async {
    await _tokenSub?.cancel();
  }
}
