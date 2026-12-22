import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/user_json.dart';

/// One shared source for every user-like read used by parent and admin flows.
///
/// Feature repositories delegate here and convert [UserSummary] into their
/// thin, role-specific view models. This keeps endpoint paths and tolerant
/// name/id/image/date parsing in exactly one place.
abstract class UsersRepository {
  Future<UserSummary> fetchCurrentUser();
  Future<UserSummary> fetchAccountProfile();
  Future<List<UserSummary>> fetchParentChildren();
  Future<List<UserSummary>> fetchAdminStudents({
    String? courseId,
    String? circleId,
  });
  Future<UserSummary> fetchAdminStudent(String id);
  Future<List<UserSummary>> fetchAdminTeachers();
  Future<UserSummary> fetchAdminTeacher(String id);
  Future<List<UserSummary>> fetchAdminSupervisors();
}

class ApiUsersRepository implements UsersRepository {
  const ApiUsersRepository({required this.api});

  final ApiClient api;

  @override
  Future<UserSummary> fetchCurrentUser() async {
    return parseUser(await api.get(AppEndpoints.currentUser));
  }

  @override
  Future<UserSummary> fetchAccountProfile() async {
    final account = parseUser(await api.get(AppEndpoints.profile));
    if (account.displayName.isNotEmpty || account.email.isNotEmpty) {
      return account;
    }
    return fetchCurrentUser();
  }

  @override
  Future<List<UserSummary>> fetchParentChildren() async {
    return parseUsers(await api.get(AppEndpoints.students));
  }

  @override
  Future<List<UserSummary>> fetchAdminStudents({
    String? courseId,
    String? circleId,
  }) async {
    final query = <String, dynamic>{};
    if (courseId != null && courseId.isNotEmpty) query['courseId'] = courseId;
    if (circleId != null && circleId.isNotEmpty) query['circleId'] = circleId;

    return parseUsers(
      await api.get(
        AppEndpoints.adminStudents,
        queryParameters: query.isEmpty ? null : query,
      ),
    );
  }

  @override
  Future<UserSummary> fetchAdminStudent(String id) async {
    return parseUser(await api.get(AppEndpoints.adminStudent(id)));
  }

  @override
  Future<List<UserSummary>> fetchAdminTeachers() async {
    return parseUsers(await api.get(AppEndpoints.adminTeachers));
  }

  @override
  Future<UserSummary> fetchAdminTeacher(String id) async {
    return parseUser(await api.get(AppEndpoints.adminTeacher(id)));
  }

  @override
  Future<List<UserSummary>> fetchAdminSupervisors() async {
    return parseUsers(await api.get(AppEndpoints.adminSupervisors));
  }
}
