import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'session_hooks.dart';

/// Secure session storage (plan D2): the access token and the active student
/// id live here, never in `SharedPreferences`.
class AuthService {
  static const String _tokenKey = 'access_token';
  static const String _roleKey = 'role';
  static const String _studentIdKey = 'student_id';
  static const String _studentNameKey = 'student_name';

  final FlutterSecureStorage _storage;

  AuthService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static String normalizeRole(String? role) {
    final normalized = (role ?? '').trim().toLowerCase();
    if (normalized.isEmpty) return '';
    final compact = normalized.replaceAll('-', '_').replaceAll(' ', '_');
    if (compact == 'superadmin') return 'super_admin';
    return compact;
  }

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  /// The account role returned by `verify-otp` (`admin`, `super_admin`,
  /// `teacher`, or `parent`).
  Future<String?> readRole() async => normalizeRole(await _storage.read(key: _roleKey));

  Future<void> writeRole(String role) =>
      _storage.write(key: _roleKey, value: normalizeRole(role));

  Future<bool> isSuperAdmin() async => (await readRole()) == 'super_admin';

  /// Both admin roles can open the admin shell.
  Future<bool> isAdmin() async {
    final role = await readRole();
    return role == 'admin' || role == 'super_admin';
  }

  /// Teacher accounts open the teacher shell.
  Future<bool> isTeacher() async => (await readRole()) == 'teacher';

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

  /// Best-effort local session clear used by logout flows after a server call.
  Future<void> logoutLocally() async {
    await clearSession();
  }

  Future<void> clearStudentSelection() async {
    await _storage.delete(key: _studentIdKey);
    await _storage.delete(key: _studentNameKey);
  }

  /// Drops the whole session. Called by the `401` handler and on logout.
  ///
  /// [notify] is false only for the 401 path, where a remote FCM token clear
  /// would itself be unauthorized; the local token is cleared explicitly there.
  Future<void> clearSession({bool notify = true}) async {
    if (notify) {
      await SessionHooks.instance.notifyBeforeSessionCleared();
    }
    await _storage.deleteAll();
  }
}
