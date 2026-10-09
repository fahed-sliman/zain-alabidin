import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/utils/grade_label.dart';

void main() {
  group('normalizeGrade (D11)', () {
    test('null/zero maps to 0', () {
      expect(normalizeGrade(null), 0);
      expect(normalizeGrade(0), 0);
    });

    test('0-100 maps to 1-10', () {
      expect(normalizeGrade(100), 10);
      expect(normalizeGrade(90), 9);
      expect(normalizeGrade(85), 9);
      expect(normalizeGrade(5), 1);
      expect(normalizeGrade(1), 0);
    });

    test('result is clamped to 1..10', () {
      expect(normalizeGrade(500), 10);
    });
  });

  group('gradeLabel', () {
    test('renders x/10', () => expect(gradeLabel(9), '9/10'));
    test('empty when no grade', () => expect(gradeLabel(0), ''));
  });
}
