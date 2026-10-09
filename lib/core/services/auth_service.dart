import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure session storage (plan D2): the access token and the active student
/// id live here, never in `SharedPreferences`.
class AuthService {
  static const String _tokenKey = 'access_token';
  static const String _studentIdKey = 'student_id';
  static const String _studentNameKey = 'student_name';

  final FlutterSecureStorage _storage;

  AuthService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  /// The student whose data every student-scoped endpoint returns (D5).
  Future<String?> readStudentId() => _storage.read(key: _studentIdKey);

  Future<void> writeStudentId(String id) =>
      _storage.write(key: _studentIdKey, value: id);

  Future<String?> readStudentName() => _storage.read(key: _studentNameKey);

  Future<void> writeStudentName(String name) =>
      _storage.write(key: _studentNameKey, value: name);

  /// True when a token is stored — used by the splash route (A2: no refresh,
  /// so the token is only cleared on `401` or explicit logout).
  Future<bool> isAuthenticated() async =>
      ((await readToken()) ?? '').isNotEmpty;

  /// Drops the whole session. Called by the `401` handler and on logout.
  Future<void> clearSession() => _storage.deleteAll();
}
