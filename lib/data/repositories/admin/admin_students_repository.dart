import '../../../core/network/api_client.dart';
import '../../../models/admin/admin_student.dart';
import '../users_repository.dart';

abstract class AdminStudentsRepository {
  /// `GET /users/admin/students`, optionally filtered by course or circle.
  Future<List<AdminStudent>> fetchStudents({
    String? courseId,
    String? circleId,
    int? page,
    int? limit,
    String? search,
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
    int? page,
    int? limit,
    String? search,
  }) async {
    final summaries = await users.fetchAdminStudents(
      courseId: courseId,
      circleId: circleId,
      page: page,
      limit: limit,
      search: search,
    );
    return summaries.map(AdminStudent.fromUser).toList(growable: false);
  }
}

