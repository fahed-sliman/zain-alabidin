import '../../../core/network/api_client.dart';
import '../../../models/admin/admin_teacher.dart';
import '../users_repository.dart';

abstract class AdminTeachersRepository {
  Future<List<AdminTeacher>> fetchTeachers();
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
  Future<List<AdminTeacher>> fetchTeachers() async {
    final summaries = await users.fetchAdminTeachers();
    return summaries.map(AdminTeacher.fromUser).toList(growable: false);
  }
}

/// Temporary implementation until the admin API is available.
class StubAdminTeachersRepository implements AdminTeachersRepository {
  const StubAdminTeachersRepository();

  @override
  Future<List<AdminTeacher>> fetchTeachers() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    return const [
      AdminTeacher(
        id: 't1',
        name: 'أحمد سالم',
        email: 'ahmad.salem@masjid.com',
        phone: '0501112233',
        specialty: 'تحفيظ القرآن',
        coursesCount: 2,
      ),
      AdminTeacher(
        id: 't2',
        name: 'محمود العلي',
        email: 'mahmoud.ali@masjid.com',
        phone: '0554445566',
        specialty: 'التجويد',
        coursesCount: 1,
      ),
      AdminTeacher(
        id: 't3',
        name: 'سارة خالد',
        email: 'sara.khaled@masjid.com',
        phone: '0532223344',
        specialty: 'الرياضيات',
        coursesCount: 1,
      ),
      AdminTeacher(
        id: 't4',
        name: 'رنا يوسف',
        email: 'rana.yousef@masjid.com',
        phone: '0568889999',
        specialty: 'العلوم',
        coursesCount: 1,
        isActive: false,
      ),
    ];
  }
}
