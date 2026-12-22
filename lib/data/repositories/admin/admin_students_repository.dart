import '../../../core/network/api_client.dart';
import '../../../models/admin/admin_student.dart';
import '../users_repository.dart';

abstract class AdminStudentsRepository {
  /// `GET /users/admin/students`, optionally filtered by course or circle.
  Future<List<AdminStudent>> fetchStudents({
    String? courseId,
    String? circleId,
  });
}

class ApiAdminStudentsRepository implements AdminStudentsRepository {
  ApiAdminStudentsRepository({
    required this.api,
    UsersRepository? users,
  }) : users = users ?? ApiUsersRepository(api: api);

  final ApiClient api;
  final UsersRepository users;

  @override
  Future<List<AdminStudent>> fetchStudents({
    String? courseId,
    String? circleId,
  }) async {
    final summaries = await users.fetchAdminStudents(
      courseId: courseId,
      circleId: circleId,
    );
    return summaries.map(AdminStudent.fromUser).toList(growable: false);
  }
}

/// Temporary implementation until the admin API is available.
class StubAdminStudentsRepository implements AdminStudentsRepository {
  const StubAdminStudentsRepository();

  @override
  Future<List<AdminStudent>> fetchStudents({
    String? courseId,
    String? circleId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    return const [
      AdminStudent(
        id: 's1',
        name: 'عبدالله محمد',
        level: 'الصف السادس',
        guardianName: 'محمد العبدالله',
        phone: '0501234567',
        coursesCount: 3,
        joinedAt: '2026-09-01',
      ),
      AdminStudent(
        id: 's2',
        name: 'عمر خالد',
        level: 'الصف الخامس',
        guardianName: 'خالد سعيد',
        phone: '0559876543',
        coursesCount: 2,
        joinedAt: '2026-09-03',
      ),
      AdminStudent(
        id: 's3',
        name: 'سلمان فهد',
        level: 'الصف الرابع',
        guardianName: 'فهد ناصر',
        phone: '0533334444',
        coursesCount: 1,
        joinedAt: '2026-09-05',
      ),
      AdminStudent(
        id: 's4',
        name: 'يوسف إبراهيم',
        level: 'الصف السادس',
        guardianName: 'إبراهيم علي',
        phone: '0561112222',
        coursesCount: 2,
        joinedAt: '2026-09-08',
        isActive: false,
      ),
      AdminStudent(
        id: 's5',
        name: 'معاذ سعد',
        level: 'الصف الثالث',
        guardianName: 'سعد عبدالرحمن',
        phone: '0597778888',
        coursesCount: 1,
        joinedAt: '2026-09-10',
      ),
    ];
  }
}
