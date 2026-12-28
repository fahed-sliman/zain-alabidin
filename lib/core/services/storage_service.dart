import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _showOnboardingKey = 'show_onboarding';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _selectedChildIdKey = 'selected_child_id';
  static const String _themeModeKey = 'theme_mode';
  static const String _cachedParentNameKey = 'cached_parent_name';
  static const String _cachedParentEmailKey = 'cached_parent_email';
  static const String _cachedStudentNameKey = 'cached_student_name';
  static const String _cachedTeacherNameKey = 'cached_teacher_name';
  static const String _cachedTeacherEmailKey = 'cached_teacher_email';
  static const String _cachedTeacherDateOfJoinKey = 'cached_teacher_date_of_join';
  static const String _cachedAdminNameKey = 'cached_admin_name';
  static const String _cachedAdminEmailKey = 'cached_admin_email';
  static const String _cachedAdminDateOfJoinKey = 'cached_admin_date_of_join';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // Onboarding
  bool get showOnboarding => _prefs.getBool(_showOnboardingKey) ?? true;

  Future<bool> setOnboardingSeen() async {
    return _prefs.setBool(_showOnboardingKey, false);
  }

  // Login
  bool get isLoggedIn => _prefs.getBool(_isLoggedInKey) ?? false;

  Future<bool> setLoggedIn(bool value) async {
    return _prefs.setBool(_isLoggedInKey, value);
  }

  // Selected Child
  String? get selectedChildId => _prefs.getString(_selectedChildIdKey);

  Future<bool> setSelectedChildId(String childId) async {
    return _prefs.setString(_selectedChildIdKey, childId);
  }

  // Theme Mode ('light', 'dark', 'system')
  String get themeMode => _prefs.getString(_themeModeKey) ?? 'light';

  Future<bool> setThemeMode(String mode) async {
    return _prefs.setString(_themeModeKey, mode);
  }

  String? get cachedParentName => _prefs.getString(_cachedParentNameKey);
  Future<bool> setCachedParentName(String name) async {
    return _prefs.setString(_cachedParentNameKey, name);
  }

  String? get cachedParentEmail => _prefs.getString(_cachedParentEmailKey);
  Future<bool> setCachedParentEmail(String email) async {
    return _prefs.setString(_cachedParentEmailKey, email);
  }

  String? get cachedStudentName => _prefs.getString(_cachedStudentNameKey);
  Future<bool> setCachedStudentName(String name) async {
    return _prefs.setString(_cachedStudentNameKey, name);
  }

  String? get cachedTeacherName => _prefs.getString(_cachedTeacherNameKey);
  Future<bool> setCachedTeacherName(String name) async {
    return _prefs.setString(_cachedTeacherNameKey, name);
  }

  String? get cachedTeacherEmail => _prefs.getString(_cachedTeacherEmailKey);
  Future<bool> setCachedTeacherEmail(String email) async {
    return _prefs.setString(_cachedTeacherEmailKey, email);
  }

  String? get cachedTeacherDateOfJoin => _prefs.getString(_cachedTeacherDateOfJoinKey);
  Future<bool> setCachedTeacherDateOfJoin(String value) async {
    return _prefs.setString(_cachedTeacherDateOfJoinKey, value);
  }

  String? get cachedAdminName => _prefs.getString(_cachedAdminNameKey);
  Future<bool> setCachedAdminName(String name) async {
    return _prefs.setString(_cachedAdminNameKey, name);
  }

  String? get cachedAdminEmail => _prefs.getString(_cachedAdminEmailKey);
  Future<bool> setCachedAdminEmail(String email) async {
    return _prefs.setString(_cachedAdminEmailKey, email);
  }

  String? get cachedAdminDateOfJoin => _prefs.getString(_cachedAdminDateOfJoinKey);
  Future<bool> setCachedAdminDateOfJoin(String value) async {
    return _prefs.setString(_cachedAdminDateOfJoinKey, value);
  }

  String? getString(String key) => _prefs.getString(key);

  Future<bool> setString(String key, String value) async {
    return _prefs.setString(key, value);
  }

  Future<void> removeByPrefix(String prefix) async {
    final keys = _prefs.getKeys().where((k) => k.startsWith(prefix)).toList();
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  // Clear session
  Future<bool> clearSession() async {
    await _prefs.remove(_isLoggedInKey);
    await _prefs.remove(_selectedChildIdKey);
    await _prefs.remove(_cachedParentNameKey);
    await _prefs.remove(_cachedParentEmailKey);
    await _prefs.remove(_cachedStudentNameKey);
    await _prefs.remove(_cachedTeacherNameKey);
    await _prefs.remove(_cachedTeacherEmailKey);
    await _prefs.remove(_cachedTeacherDateOfJoinKey);
    await _prefs.remove(_cachedAdminNameKey);
    await _prefs.remove(_cachedAdminEmailKey);
    await _prefs.remove(_cachedAdminDateOfJoinKey);
    await removeByPrefix('admin_cache_v1_');
    return true;
  }
}
