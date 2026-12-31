import '../../../core/network/api_client.dart';
import '../../../models/admin/admin_supervisor.dart';
import '../users_repository.dart';

abstract class AdminSupervisorsRepository {
  Future<List<AdminSupervisor>> fetchSupervisors({
    int? page,
    int? limit,
    String? search,
  });
}

/// Reads `GET /users/super-admin/admins`.
class ApiAdminSupervisorsRepository implements AdminSupervisorsRepository {
  ApiAdminSupervisorsRepository({
    required this.api,
    UsersRepository? users,
  }) : users = users ?? ApiUsersRepository(api: api);

  final ApiClient api;
  final UsersRepository users;

  @override
  Future<List<AdminSupervisor>> fetchSupervisors({
    int? page,
    int? limit,
    String? search,
  }) async {
    final summaries = await users.fetchAdminSupervisors(
      page: page,
      limit: limit,
      search: search,
    );
    return summaries.map(AdminSupervisor.fromUser).toList(growable: false);
  }
}

