import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/utils/grade_label.dart';

void main() {
  group('normalizeGrade (D11)', () {
    test('null/zero maps to 0', () {
      expect(normalizeGrade(null), 0);
      expect(normalizeGrade(0), 0);
    });

    test('0-100 maps to 0-10', () {
      expect(normalizeGrade(100), 10);
      expect(normalizeGrade(90), 9);
      expect(normalizeGrade(85), 8.5);
      expect(normalizeGrade(5), 0.5);
      expect(normalizeGrade(1), 0.1);
    });

    test('result is clamped to 0..10', () {
      expect(normalizeGrade(500), 10);
      expect(normalizeGrade(-5), 0);
    });
  });

  group('gradeLabel', () {
    test('renders x/10', () {
      expect(gradeLabel(9), '9/10');
      expect(gradeLabel(8.5), '8.5/10');
    });

    test('renders zero explicitly', () {
      expect(gradeLabel(0), '0/10');
    });
  });

  group('apiGradeFromDisplay', () {
    test('multiplies the 0-10 grade by 10', () {
      expect(apiGradeFromDisplay(8.5), 85);
      expect(apiGradeFromDisplay(10), 100);
      expect(apiGradeFromDisplay(0), 0);
    });

    test('clamps out-of-range grades', () {
      expect(apiGradeFromDisplay(-1), 0);
      expect(apiGradeFromDisplay(11), 100);
    });
  });
}
