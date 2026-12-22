import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/models/auth_session.dart';

void main() {
  group('AuthSession.fromJson', () {
    test('reads camelCase token and role', () {
      final session = AuthSession.fromJson(<String, dynamic>{
        'accessToken': 'token-1',
        'role': 'admin',
      });

      expect(session.token, 'token-1');
      expect(session.role, 'admin');
      expect(session.isAdmin, isTrue);
    });

    test('reads snake_case token and trims the role', () {
      final session = AuthSession.fromJson(<String, dynamic>{
        'access_token': 'token-2',
        'role': ' Admin ',
      });

      expect(session.token, 'token-2');
      expect(session.role, 'Admin');
      expect(session.isAdmin, isTrue);
    });

    test('missing role falls back to a parent session', () {
      final session = AuthSession.fromJson(<String, dynamic>{
        'accessToken': 'token-3',
      });

      expect(session.role, '');
      expect(session.isAdmin, isFalse);
    });

    test('unknown roles are not admin', () {
      final session = AuthSession.fromJson(<String, dynamic>{
        'token': 'token-4',
        'role': 'teacher',
      });

      expect(session.isAdmin, isFalse);
    });
  });

  test('admin is an admin but not a super admin', () {
    final session = AuthSession.fromJson(<String, dynamic>{
      'accessToken': 'token-1',
      'role': 'admin',
    });
    expect(session.isAdmin, isTrue);
    expect(session.isSuperAdmin, isFalse);
  });

  test('super_admin satisfies both admin and super-admin checks', () {
    final session = AuthSession.fromJson(<String, dynamic>{
      'token': 'token-2',
      'role': ' SUPER_ADMIN ',
    });
    expect(session.isAdmin, isTrue);
    expect(session.isSuperAdmin, isTrue);
  });

  test('role variants and teacher accounts are classified correctly', () {
    const superAdmin = AuthSession(token: 't', role: 'SUPER-ADMIN');
    expect(superAdmin.isSuperAdmin, isTrue);
    expect(superAdmin.isAdmin, isTrue);

    const teacher = AuthSession(token: 't', role: ' Teacher ');
    expect(teacher.isTeacher, isTrue);
    expect(teacher.isAdmin, isFalse);
    expect(teacher.isSuperAdmin, isFalse);
  });

  test('isAdmin is case-insensitive and rejects unknown roles', () {
    expect(const AuthSession(token: 't', role: 'ADMIN').isAdmin, isTrue);
    expect(const AuthSession(token: 't', role: 'Admin').isAdmin, isTrue);
    expect(
      const AuthSession(token: 't', role: 'administrator').isAdmin,
      isFalse,
    );
    expect(
      const AuthSession(token: 't', role: 'teacher').isSuperAdmin,
      isFalse,
    );
  });
}
