import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/models/parent_model.dart';

void main() {
  group('ParentModel.fromJson', () {
    test('unwraps the account envelope', () {
      final model = ParentModel.fromJson(<String, dynamic>{
        'students': <dynamic>[],
        'account': <String, dynamic>{
          'name': 'خالد العلي',
          'email': 'khaled@example.com',
          'createdAt': '2026-09-04',
        },
      });

      expect(model.name, 'خالد العلي');
      expect(model.email, 'khaled@example.com');
      expect(model.dateOfJoin, '04/09/2026');
    });

    test('accepts a bare account object with alternate keys', () {
      final model = ParentModel.fromJson(<String, dynamic>{
        'full_name': 'فاطمة أحمد',
        'email': 'fatima@example.com',
        'date_of_join': '2026-08-31T21:00:00.000Z',
      });

      expect(model.name, 'فاطمة أحمد');
      expect(model.email, 'fatima@example.com');
      expect(
        model.dateOfJoin,
        matches(RegExp(r'^\d{1,2}/\d{1,2}/\d{4}$')),
        reason: 'ISO datetimes render as d/M/yyyy (A6)',
      );
    });

    test('falls back to empty values on a missing payload', () {
      expect(
        ParentModel.fromJson(const <String, dynamic>{}),
        const ParentModel.empty(),
      );
    });
  });

  group('toJson', () {
    test('round-trips through fromJson', () {
      const model = ParentModel(
        name: 'وليد',
        email: 'w@example.com',
        dateOfJoin: '04/09/2026',
      );

      expect(ParentModel.fromJson(model.toJson()), model);
    });
  });
}
