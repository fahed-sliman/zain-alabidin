import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/config/app_config.dart';

void main() {
  group('AppConfig.resolveUrl', () {
    test('resolves signed student photo URLs against the API base', () {
      final resolved = AppConfig.resolveUrl(
        '/media/students/5/photo?exp=1700003600&v=abc123&sig=signature',
      );
      expect(resolved, startsWith(AppConfig.baseUrl));
      expect(
        resolved,
        '${AppConfig.baseUrl}/media/students/5/photo'
        '?exp=1700003600&v=abc123&sig=signature',
      );
      expect(resolved, isNot(contains('/uploads/')));
    });

    test('leaves absolute URLs and bundled assets unchanged', () {
      expect(
        AppConfig.resolveUrl('https://res.cloudinary.com/demo/a.jpg'),
        'https://res.cloudinary.com/demo/a.jpg',
      );
      expect(
        AppConfig.resolveUrl('assets/images/mosque.png'),
        'assets/images/mosque.png',
      );
    });
  });
}
