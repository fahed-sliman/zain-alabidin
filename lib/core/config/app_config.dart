/// Build-time configuration.
///
/// `BASE_URL` is injected when running/building:
/// ```bash
/// flutter run --dart-define=BASE_URL=https://my-masjid.example.com/api
/// ```
/// Without the flag the debug fallback below is used so the app still boots.
class AppConfig {
  AppConfig._();

  /// Debug fallback — deliberately a non-routable host so a plain `flutter run`
  /// never hits a real backend by accident. Override with `--dart-define`.
  static const String _debugBaseUrl = 'https://api.my-masjid.local/api';

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: _debugBaseUrl,
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}
