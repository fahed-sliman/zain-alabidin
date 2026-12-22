import '../../core/network/api_client.dart';
import '../../models/parent_model.dart';
import '../../models/student_model.dart';
import '../../models/user_summary.dart';
import 'users_repository.dart';

/// The parent's profile and the children attached to it.
abstract class StudentRepository {
  /// Account from `GET /users/profile`; children from `GET /users/students`.
  Future<({ParentModel account, List<StudentModel> students})> fetchProfile();

  /// `GET /users/students` → children with their backend ids.
  Future<List<StudentModel>> fetchStudents();
}

class ApiStudentRepository implements StudentRepository {
  ApiStudentRepository({
    required this.api,
    UsersRepository? users,
  }) : users = users ?? ApiUsersRepository(api: api);

  final ApiClient api;
  final UsersRepository users;

  @override
  Future<({ParentModel account, List<StudentModel> students})>
  fetchProfile() async {
    final account = await users.fetchAccountProfile();
    final children = await users.fetchParentChildren();
    return (
      account: ParentModel.fromUser(account),
      students: children.map(StudentModel.fromUser).toList(growable: false),
    );
  }

  @override
  Future<List<StudentModel>> fetchStudents() async {
    final children = await users.fetchParentChildren();
    return children.map(StudentModel.fromUser).toList(growable: false);
  }
}

/// Convenience for tests and callers that already hold summaries.
extension StudentSummaries on Iterable<UserSummary> {
  List<StudentModel> toStudentModels() =>
      map(StudentModel.fromUser).toList(growable: false);
}
