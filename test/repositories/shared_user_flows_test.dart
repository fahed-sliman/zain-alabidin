import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/network/api_client.dart';
import 'package:my_masjid/core/utils/user_json.dart';
import 'package:my_masjid/data/repositories/admin/admin_teachers_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_students_repository.dart';
import 'package:my_masjid/data/repositories/student_repository.dart';

import '../support/fakes.dart';

class PathApiClient extends ApiClient {
  PathApiClient(this.responseFor) : super(authService: FakeAuthService());

  final Map<String, dynamic> responseFor;
  final List<String> paths = <String>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    paths.add(path);
    return responseFor[path] ?? const <dynamic>[];
  }
}

void main() {
  test('parent profile reads account and children from separate endpoints', () async {
    final api = PathApiClient(<String, dynamic>{
      '/users/profile': <String, dynamic>{
        'name': 'ولي الأمر',
        'email': 'parent@example.com',
        'dateOfJoin': '2026-09-01',
      },
      '/users/students': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 's1',
          'firstName': 'أحمد',
          'lastName': 'السعيد',
          'isActive': true,
        },
      ],
    });

    final result = await ApiStudentRepository(api: api).fetchProfile();

    expect(api.paths, <String>['/users/profile', '/users/students']);
    expect(result.account.name, 'ولي الأمر');
    expect(result.students, hasLength(1));
    expect(result.students.single.id, 's1');
    expect(result.students.single.displayName, 'أحمد السعيد');
  });

  test('admin list adapters never derive an id from a name', () async {
    final api = PathApiClient(<String, dynamic>{
      '/users/admin/teachers': <Map<String, dynamic>>[
        <String, dynamic>{'name': 'الشيخ سعيد', 'isActive': true},
        <String, dynamic>{'name': 'الشيخ سعيد', 'isActive': false},
      ],
      '/users/admin/students': <Map<String, dynamic>>[
        <String, dynamic>{'name': 'أحمد السعيد', 'age': 12},
      ],
    });

    final teachers = await ApiAdminTeachersRepository(api: api).fetchTeachers();
    final students = await ApiAdminStudentsRepository(api: api).fetchStudents();

    expect(teachers.map((teacher) => teacher.id), <String>['', '']);
    expect(teachers.every((teacher) => !teacher.hasId), isTrue);
    expect(students.single.id, '');
    expect(students.single.hasId, isFalse);
    expect(students.single.level, '12 سنة');
  });

  test('shared parser keeps real ids even when names repeat', () {
    final users = parseUsers(<Map<String, dynamic>>[
      <String, dynamic>{'id': 't1', 'name': 'الشيخ سعيد'},
      <String, dynamic>{'id': 't2', 'name': 'الشيخ سعيد'},
    ]);

    expect(
      users.map((user) => user.id).toList(),
      <String?>['t1', 't2'],
    );
    expect(users.first.name, users.last.name);
  });

  test('shared parser accepts nested envelopes and tolerant key aliases', () {
    final user = UserSummary.fromJson(<String, dynamic>{
      'data': <String, dynamic>{
        'user_id': 'u1',
        'first_name': 'أحمد',
        'last_name': 'السعيد',
        'userRole': 'parent',
        'is_active': true,
        'created_at': '2026-09-01T10:00:00.000Z',
      },
    });

    expect(user.id, 'u1');
    expect(user.displayName, 'أحمد السعيد');
    expect(user.role, 'parent');
    expect(user.isActive, isTrue);
    expect(user.dateOfJoin, isNotEmpty);
  });
}
