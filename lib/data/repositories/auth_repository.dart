import '../../core/constants/app_endpoints.dart';
import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../core/network/api_client.dart';
import '../../core/services/auth_service.dart';
import '../../core/utils/json_reader.dart';
import '../../models/auth_session.dart';

/// The payload returned by `POST /users/login`.
///
/// The backend responds with the OTP cooldown. `role` is a tolerant legacy
/// fallback only: canonical `verify-otp` returns the role and startup re-reads
/// `/users/get_current_user`.
class OtpRequestResult {
  const OtpRequestResult({this.resendAfterSeconds, this.role = ''});

  final int? resendAfterSeconds;
  final String role;
}

abstract class AuthRepository {
  Future<OtpRequestResult> requestOtp({required String email});

  Future<AuthSession> verifyOtp({required String email, required String otp});

  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  final ApiClient api;
  final AuthService authService;

  const ApiAuthRepository({required this.api, required this.authService});

  @override
  Future<OtpRequestResult> requestOtp({required String email}) async {
    final data = await api.post(AppEndpoints.login, data: {'email': email});
    final json = _asMap(data);
    return OtpRequestResult(
      resendAfterSeconds: _readResendSeconds(json),
      role: jsonString(json, ['role', 'userRole', 'user_role']).trim(),
    );
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const <String, dynamic>{};
  }

  int? _readResendSeconds(Map<String, dynamic> json) {
    for (final key in const [
      'resendTime',
      'resend_time',
      'resendAfterSeconds',
      'resend_after_seconds',
      'retryAfter',
      'retry_after',
      'expiresIn',
      'expires_in',
      'cooldown',
      'cooldownSeconds',
      'cooldown_seconds',
    ]) {
      final value = json[key];
      if (value is num && value > 0) return value.ceil();
      if (value is String) {
        final parsed = int.tryParse(value.trim());
        if (parsed != null && parsed > 0) return parsed;
      }
    }
    return null;
  }

  @override
  Future<AuthSession> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final data = await api.post(
      AppEndpoints.verifyOtp,
      data: {'email': email, 'otp': otp},
    );

    final json = _asMap(data);
    final payload = jsonObject(json, ['data', 'result']);
    final session = AuthSession.fromJson(
      payload.isEmpty ? json : {...json, ...payload},
    );
    if (session.token.isEmpty) {
      throw const AppException(Failure(AppStrings.errorNoAccessToken));
    }

    return session;
  }

  @override
  Future<void> logout() async {
    // Best-effort server-side logout (clears FCM token). Never block local logout.
    try {
      final token = await authService.readToken();
      if (token != null && token.trim().isNotEmpty) {
        await api.post(AppEndpoints.logout);
      }
    } catch (_) {
      // Ignore network/server errors; local session is always cleared.
    } finally {
      await authService.clearSession();
    }
  }
}
