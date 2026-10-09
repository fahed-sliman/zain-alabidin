import 'package:dio/dio.dart';

import '../errors/dio_error_mapper.dart';
import '../errors/failure.dart';
import '../services/auth_service.dart';

/// Attaches the auth headers and reacts to expired sessions.
///
/// * `Authorization: Bearer <token>` when a token exists.
/// * `x-student-id` when a student is selected (plan D5).
/// * `401` → clear the session and hand control back to the app via
///   [onUnauthorized], which routes to `/login` (assumption A2 — there is no
///   refresh token).
class AuthInterceptor extends Interceptor {
  final AuthService authService;
  final Future<void> Function(Failure failure)? onUnauthorized;

  AuthInterceptor({required this.authService, this.onUnauthorized});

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
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Fire and forget: the UI must not block on session teardown.
      authService.clearSession();
      onUnauthorized?.call(dioErrorToFailure(err));
    }
    handler.next(err);
  }
}
