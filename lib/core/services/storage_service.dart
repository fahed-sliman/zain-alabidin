import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _showOnboardingKey = 'show_onboarding';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _selectedChildIdKey = 'selected_child_id';
  static const String _themeModeKey = 'theme_mode';
  static const String _parentNameKey = 'parent_name';
  static const String _parentEmailKey = 'parent_email';
  static const String _registrationDateKey = 'registration_date';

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

  // Parent Account
  String get parentName => _prefs.getString(_parentNameKey) ?? '';

  Future<bool> setParentName(String value) async {
    return _prefs.setString(_parentNameKey, value);
  }

  String get parentEmail => _prefs.getString(_parentEmailKey) ?? '';

  Future<bool> setParentEmail(String value) async {
    return _prefs.setString(_parentEmailKey, value);
  }

  String get registrationDate => _prefs.getString(_registrationDateKey) ?? '';

  Future<bool> setRegistrationDate(String value) async {
    return _prefs.setString(_registrationDateKey, value);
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

  // Clear session
  Future<bool> clearSession() async {
    await _prefs.remove(_isLoggedInKey);
    await _prefs.remove(_selectedChildIdKey);
    await _prefs.remove(_parentNameKey);
    await _prefs.remove(_parentEmailKey);
    await _prefs.remove(_registrationDateKey);
    return true;
  }
}
