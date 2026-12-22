import 'package:equatable/equatable.dart';

import '../core/utils/json_reader.dart';

/// The session returned by `POST /users/verify-otp`.
///
/// The backend sends `accessToken` plus a `role` string. Missing or unknown
/// roles fall back to the parent experience.
class AuthSession extends Equatable {
  final String token;
  final String role;

  const AuthSession({required this.token, this.role = ''});

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final payload = jsonObject(json, ['data', 'result', 'user']);

    String read(List<String> keys) {
      final direct = jsonString(json, keys);
      return direct.isNotEmpty ? direct : jsonString(payload, keys);
    }

    return AuthSession(
      token: read(['accessToken', 'access_token', 'token', 'jwt']),
      role: read(['role', 'userRole', 'user_role']).trim(),
    );
  }

  /// Normalized role (`super-admin` and `super admin` become `super_admin`).
  String get normalizedRole =>
      role.trim().toLowerCase().replaceAll(RegExp(r'[-\s]+'), '_');

  bool get isAdmin => normalizedRole == 'admin' || isSuperAdmin;

  bool get isSuperAdmin => normalizedRole == 'super_admin';

  /// Teacher accounts are valid at login, but this build is the parent/admin
  /// app — there is no teacher app to navigate to yet.
  bool get isTeacher => normalizedRole == 'teacher';

  @override
  List<Object?> get props => [token, role];
}
