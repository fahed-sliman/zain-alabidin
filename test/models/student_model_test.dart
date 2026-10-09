import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/core/constants/app_assets.dart';
import 'package:my_masjid/models/student_model.dart';

void main() {
  group('StudentModel.fromJson', () {
    test('parses camelCase fields with isActive defaulting to true', () {
      final model = StudentModel.fromJson(<String, dynamic>{
        'id': 's1',
        'firstName': 'أحمد',
        'lastName': 'علي',
      });

      expect(model.id, 's1');
      expect(model.firstName, 'أحمد');
      expect(model.lastName, 'علي');
      expect(model.isActive, isTrue);
    });

    test('parses snake_case fields and explicit flags', () {
      final model = StudentModel.fromJson(<String, dynamic>{
        'id': 's2',
        'first_name': 'سارة',
        'last_name': 'محمد',
        'is_active': false,
      });

      expect(model.firstName, 'سارة');
      expect(model.lastName, 'محمد');
      expect(model.isActive, isFalse);
    });

    test('tolerates a missing payload', () {
      final model = StudentModel.fromJson(const <String, dynamic>{});

      expect(model.id, '');
      expect(model.firstName, '');
      expect(model.lastName, '');
      expect(model.isActive, isTrue, reason: 'isActive falls back to true');
    });
  });

  group('derived getters', () {
    test('displayName joins both names', () {
      const model = StudentModel(id: '1', firstName: 'أحمد', lastName: 'علي');
      expect(model.displayName, 'أحمد علي');
    });

    test('displayName falls back to the first name', () {
      const model = StudentModel(id: '1', firstName: 'أحمد', lastName: '');
      expect(model.displayName, 'أحمد');
    });

    test('avatarPath is the bundled child avatar', () {
      const model = StudentModel(id: '1', firstName: 'x', lastName: '');
      expect(model.avatarPath, AppAssets.childAvatar);
    });
  });

  group('toJson', () {
    test('round-trips through fromJson', () {
      const model = StudentModel(
        id: 's9',
        firstName: 'مريم',
        lastName: 'حسن',
        isActive: false,
      );

      expect(StudentModel.fromJson(model.toJson()), model);
    });
  });
}
