/// Build-time configuration.
///
/// `BASE_URL` is injected when running/building:
/// ```bash
/// flutter run --dart-define=BASE_URL=https://my-masjid.example.com
/// ```
/// The backend currently has no global `/api` prefix, so pass the server origin
/// (or origin + reverse-proxy prefix) exactly as deployed.
class AppConfig {
  AppConfig._();

  /// Local dev fallback for Android emulator -> host machine.
  /// Real devices/staging/prod must pass `--dart-define=BASE_URL=...`.
  static const String _debugBaseUrl = 'https://zain-alabidin-app.onrender.com';

  static const String _envBaseUrl = String.fromEnvironment('BASE_URL');

  /// Resolved API base URL.
  ///
  /// - Debug/profile: falls back to a local dev URL when `BASE_URL` is missing.
  /// - Release: requires an explicit HTTPS `BASE_URL` (no LAN/cleartext fallback).
  static String get baseUrl {
    final configured = _envBaseUrl.trim();
    const isRelease = bool.fromEnvironment('dart.vm.product');
    if (isRelease) {
      if (configured.isEmpty) {
        throw StateError(
          'BASE_URL is required for release builds. '
          'Pass --dart-define=BASE_URL=https://your-api.example.com',
        );
      }
      if (!configured.toLowerCase().startsWith('https://')) {
        throw StateError(
          'Release builds require an HTTPS BASE_URL; got "$configured".',
        );
      }
      return configured;
    }
    return configured.isEmpty ? _debugBaseUrl : configured;
  }

  /// Human-readable base URL for logs/settings (never includes secrets).
  static String get baseUrlForDisplay {
    final configured = _envBaseUrl.trim();
    return configured.isEmpty ? '$_debugBaseUrl (debug fallback)' : configured;
  }

  /// Whether a configured/used base URL is HTTPS.
  static bool get usesHttps => baseUrl.toLowerCase().startsWith('https://');

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  /// Resolves backend-relative paths like `/uploads/...` and signed
  /// `/media/students/...` photo URLs against [baseUrl]. Absolute URLs, assets,
  /// and data/blob URIs are returned unchanged.
  static String resolveUrl(String? value) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) return '';
    final lower = raw.toLowerCase();
    if (lower.startsWith('http://') ||
        lower.startsWith('https://') ||
        lower.startsWith('data:') ||
        lower.startsWith('blob:') ||
        lower.startsWith('asset:') ||
        lower.startsWith('file:')) {
      return raw;
    }
    if (raw.startsWith('assets/')) return raw;
    final base = Uri.parse(baseUrl);
    if (raw.startsWith('/')) return base.resolve(raw).toString();
    return base.resolve('/$raw').toString();
  }
}
