import 'dart:convert';

import 'storage_service.dart';

class AdminCacheService {
  static const String _prefix = 'admin_cache_v1_';

  final StorageService _storage;

  const AdminCacheService(this._storage);

  Future<void> writeJson(String key, Object value) async {
    await _storage.setString('$_prefix$key', jsonEncode(value));
  }

  Future<List<Map<String, dynamic>>?> readMapList(String key) async {
    final raw = _storage.getString('$_prefix$key');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> readMap(String key) async {
    final raw = _storage.getString('$_prefix$key');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    await _storage.removeByPrefix(_prefix);
  }
}
