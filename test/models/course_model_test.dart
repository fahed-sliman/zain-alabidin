import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/models/course_model.dart';

void main() {
  group('CourseModel.fromJson', () {
    test('parses the full course payload', () {
      final model = CourseModel.fromJson(<String, dynamic>{
        'id': 'c1',
        'name': 'حفظ الجزء عمّ',
        'description': 'وصف',
        'type': 'quran',
        'isActive': true,
        'scheduleType': 'السبت والثلاثاء',
        'isEnrolled': true,
        'createdAt': '2026-09-04',
        'updatedAt': '2026-09-05',
      });

      expect(model.id, 'c1');
      expect(model.name, 'حفظ الجزء عمّ');
      expect(model.type, 'quran');
      expect(model.scheduleType, 'السبت والثلاثاء');
      expect(model.isEnrolled, isTrue);
      expect(model.createdAt, '04/09/2026');
      expect(model.updatedAt, '05/09/2026');
    });

    test('accepts alternate keys and defaults isActive to true', () {
      final model = CourseModel.fromJson(<String, dynamic>{
        'title': 'علوم',
        'category': 'physics',
        'is_enrolled': true,
        'created_at': '2026-01-01',
      });

      expect(model.name, 'علوم');
      expect(model.type, 'physics');
      expect(model.isActive, isTrue, reason: 'isActive defaults to true');
      expect(model.isEnrolled, isTrue);
      expect(model.createdAt, '01/01/2026');
    });

    test('applies tolerant defaults', () {
      final model = CourseModel.fromJson(const <String, dynamic>{});

      expect(model.id, '');
      expect(model.name, '');
      expect(model.type, '');
      expect(model.description, '');
      expect(model.isEnrolled, isFalse);
      expect(model.isActive, isTrue, reason: 'isActive defaults to true');
    });
  });

  group('isQuranCourse', () {
    CourseModel courseWithType(String type) => CourseModel.fromJson(
      <String, dynamic>{'id': 'c', 'name': 'n', 'type': type},
    );

    test('matches latin and arabic quran markers', () {
      expect(courseWithType('quran').isQuranCourse, isTrue);
      expect(courseWithType('Quran').isQuranCourse, isTrue);
      expect(courseWithType('قرآن').isQuranCourse, isTrue);
      expect(courseWithType('قران').isQuranCourse, isTrue);
    });

    test('rejects scientific or missing types', () {
      expect(courseWithType('physics').isQuranCourse, isFalse);
      expect(courseWithType('').isQuranCourse, isFalse);
    });
  });

  group('derived getters', () {
    const model = CourseModel(
      id: 'c1',
      name: 'حفظ',
      type: 'quran',
      isActive: true,
      scheduleType: 'الأحد',
      isEnrolled: true,
    );

    test('exposes display aliases', () {
      expect(model.title, 'حفظ');
      expect(model.schedule, 'الأحد');
      expect(model.status, AppStrings.statusActive);
      expect(model.isRegistered, isTrue);
    });

    test('status reflects inactive courses', () {
      const inactive = CourseModel(id: 'c2', name: 'n', isActive: false);
      expect(inactive.status, AppStrings.statusInactive);
    });
  });

  group('toJson', () {
    test('round-trips through fromJson', () {
      const model = CourseModel(
        id: 'c7',
        name: 'تجويد',
        description: 'وصف',
        type: 'quran',
        isActive: true,
        scheduleType: 'الخميس',
        isEnrolled: false,
        createdAt: '04/09/2026',
        updatedAt: '05/09/2026',
      );

      expect(CourseModel.fromJson(model.toJson()), model);
    });
  });
}
