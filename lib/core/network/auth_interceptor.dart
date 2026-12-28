import 'package:dio/dio.dart';

import '../errors/dio_error_mapper.dart';
import '../errors/failure.dart';
import '../services/auth_service.dart';

/// Attaches the auth headers and reacts to expired sessions.
///
/// * `Authorization: Bearer <token>` when a token exists.
/// * `x-student-id` when a student is selected (plan D5).
/// * `401` → hand control back to the app via [onUnauthorized], which clears
///   both stores and routes to `/login` (assumption A2 — there is no refresh
///   token).
class AuthInterceptor extends Interceptor {
  final AuthService authService;
  final Future<void> Function(Failure failure)? onUnauthorized;

  AuthInterceptor({required this.authService, this.onUnauthorized});

  static const Set<String> _publicAuthPaths = <String>{
    '/users/login',
    '/users/verify-otp',
  };

  bool _isPublicAuthRequest(RequestOptions options) {
    final path = options.path;
    return options.extra['skipAuthUnauthorized'] == true ||
        _publicAuthPaths.any(path.endsWith);
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await authService.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    final studentId = await authService.readStudentId();
    if (studentId != null && studentId.isNotEmpty) {
      options.headers['x-student-id'] = studentId;
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      if (_isPublicAuthRequest(err.requestOptions)) {
        handler.next(err);
        return;
      }
      final callback = onUnauthorized;
      final hasToken = (await authService.readToken())?.trim().isNotEmpty ?? false;
      if (callback != null && hasToken) {
        // Fire and forget: the UI must not block on session teardown. The app
        // callback clears both stores and navigates once for concurrent 401s.
        callback(dioErrorToFailure(err));
      } else if (!hasToken) {
        // No active session: treat as a normal auth failure for the caller.
      } else {
        // A 401 cannot upload a token clear request; skip hooks and let the
        // caller decide how to clear device tokens (see main.dart).
        authService.clearSession(notify: false);
      }
    }
    handler.next(err);
  }
}
