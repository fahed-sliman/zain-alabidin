import '../../core/constants/app_endpoints.dart';
import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../core/network/api_client.dart';
import '../../core/services/auth_service.dart';

/// Auth endpoints (plan §2 · rows 1–2). Stateless — no headers required.
abstract class AuthRepository {
  /// `POST /users/login` — returns a `{message}` confirmation.
  Future<void> requestOtp({required String email});

  /// `POST /users/verify-otp` — returns `{accessToken}`.
  Future<String> verifyOtp({required String email, required String otp});

  /// Ends the session locally. There is no server-side logout endpoint.
  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  final ApiClient api;
  final AuthService authService;

  const ApiAuthRepository({required this.api, required this.authService});

  @override
  Future<void> requestOtp({required String email}) async {
    await api.post(AppEndpoints.login, data: {'email': email});
  }

  @override
  Future<String> verifyOtp({required String email, required String otp}) async {
    final data = await api.post(
      AppEndpoints.verifyOtp,
      data: {'email': email, 'otp': otp},
    );

    final token = data is Map<String, dynamic> ? data['accessToken'] : null;
    if (token is! String || token.isEmpty) {
      throw const AppException(Failure(AppStrings.errorNoAccessToken));
    }

    return token;
  }

  @override
  Future<void> logout() => authService.clearSession();
}
