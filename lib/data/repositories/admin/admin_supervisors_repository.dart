import '../../../core/network/api_client.dart';
import '../../../models/admin/admin_supervisor.dart';
import '../users_repository.dart';

abstract class AdminSupervisorsRepository {
  Future<List<AdminSupervisor>> fetchSupervisors();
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
  Future<List<AdminSupervisor>> fetchSupervisors() async {
    final summaries = await users.fetchAdminSupervisors();
    return summaries.map(AdminSupervisor.fromUser).toList(growable: false);
  }
}

/// Temporary implementation until the admin API is available.
class StubAdminSupervisorsRepository implements AdminSupervisorsRepository {
  const StubAdminSupervisorsRepository();

  @override
  Future<List<AdminSupervisor>> fetchSupervisors() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    return const [
      AdminSupervisor(
        id: 'v1',
        name: 'عبدالعزيز الحربي',
        email: 'aziz@masjid.com',
        phone: '0509998877',
        role: 'مشرف عام',
      ),
      AdminSupervisor(
        id: 'v2',
        name: 'ماجد القحطاني',
        email: 'majed@masjid.com',
        phone: '0556667788',
        role: 'مشرف دورات القرآن',
      ),
      AdminSupervisor(
        id: 'v3',
        name: 'نورة الشمري',
        email: 'noura@masjid.com',
        phone: '0535556677',
        role: 'مشرفة الدورات العلمية',
      ),
      AdminSupervisor(
        id: 'v4',
        name: 'تركي الدوسري',
        email: 'turki@masjid.com',
        phone: '0564443322',
        role: 'مشرف الحضور',
        isActive: false,
      ),
    ];
  }
}
