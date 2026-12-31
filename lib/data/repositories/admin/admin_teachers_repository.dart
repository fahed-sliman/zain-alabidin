import '../../../core/network/api_client.dart';
import '../../../models/admin/admin_teacher.dart';
import '../users_repository.dart';

abstract class AdminTeachersRepository {
  Future<List<AdminTeacher>> fetchTeachers({
    int? page,
    int? limit,
    String? search,
  });
}

/// Reads `GET /users/admin/teachers`.
class ApiAdminTeachersRepository implements AdminTeachersRepository {
  ApiAdminTeachersRepository({
    required this.api,
    UsersRepository? users,
  }) : users = users ?? ApiUsersRepository(api: api);

  final ApiClient api;
  final UsersRepository users;

  @override
  Future<List<AdminTeacher>> fetchTeachers({
    int? page,
    int? limit,
    String? search,
  }) async {
    final summaries = await users.fetchAdminTeachers(
      page: page,
      limit: limit,
      search: search,
    );
    return summaries.map(AdminTeacher.fromUser).toList(growable: false);
  }
}

