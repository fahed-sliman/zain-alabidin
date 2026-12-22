import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/utils/user_json.dart';

void main() {
  test('UserSummary parses a full current-user payload', () {
    final user = UserSummary.fromJson(const <String, dynamic>{
      'id': 8,
      'name': 'Admin One',
      'email': 'admin@example.com',
      'role': 'super_admin',
      'isActive': true,
      'createdAt': '2026-01-02T03:04:05.000Z',
    });

    expect(user.id, '8');
    expect(user.hasId, isTrue);
    expect(user.displayName, 'Admin One');
    expect(user.email, 'admin@example.com');
    expect(user.role, 'super_admin');
    expect(user.isActive, isTrue);
    expect(user.dateOfJoin, isNotEmpty);
  });

  test('UserSummary keeps id null when the backend omits it', () {
    final user = UserSummary.fromJson(const <String, dynamic>{
      'name': 'Teacher One',
      'isActive': false,
    });

    expect(user.id, isNull);
    expect(user.hasId, isFalse);
    expect(user.displayName, 'Teacher One');
    expect(user.isActive, isFalse);
  });

  test('UserSummary prefers first/last names and merges nested user payloads', () {
    final user = UserSummary.fromJson(const <String, dynamic>{
      'id': 11,
      'firstName': 'Ahmed',
      'lastName': 'Saleh',
      'age': 9,
      'image': 'uploads/students/1.png',
      'user': <String, dynamic>{
        'id': 99,
        'email': 'teacher@example.com',
        'role': 'teacher',
      },
    });

    expect(user.id, '11');
    expect(user.displayName, 'Ahmed Saleh');
    expect(user.email, 'teacher@example.com');
    expect(user.role, 'teacher');
    expect(user.age, 9);
    expect(user.imagePath, 'uploads/students/1.png');
  });

  test('parseUsers accepts bare lists and data envelopes', () {
    final bare = parseUsers(const <dynamic>[
      <String, dynamic>{'id': 1, 'name': 'One'},
      <String, dynamic>{'name': 'Two'},
    ]);
    expect(bare.map((user) => user.displayName).toList(), ['One', 'Two']);
    expect(bare.last.hasId, isFalse);

    final wrapped = parseUsers(const <String, dynamic>{
      'data': <dynamic>[
        <String, dynamic>{'id': 3, 'name': 'Three'},
      ],
    });
    expect(wrapped.single.id, '3');
  });
}
