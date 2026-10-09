import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/parent_model.dart';
import '../../models/student_model.dart';

/// The parent's profile and the children attached to it
/// (plan §2 · rows 3–4).
abstract class StudentRepository {
  /// `GET /users/profile` → `{account, students}`.
  Future<({ParentModel account, List<StudentModel> students})> fetchProfile();

  /// `GET /users/students` → `[{id, firstName, lastName, isActive}]`.
  Future<List<StudentModel>> fetchStudents();
}

class ApiStudentRepository implements StudentRepository {
  final ApiClient api;

  const ApiStudentRepository({required this.api});

  @override
  Future<({ParentModel account, List<StudentModel> students})>
  fetchProfile() async {
    final data = await api.get(AppEndpoints.profile);
    final json = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};

    return (
      account: ParentModel.fromJson(json),
      students: jsonList(json, [
        'students',
      ]).map(StudentModel.fromJson).toList(),
    );
  }

  @override
  Future<List<StudentModel>> fetchStudents() async {
    final data = await api.get(AppEndpoints.students);
    if (data is! List) return const [];

    return data
        .whereType<Map>()
        .map((item) => StudentModel.fromJson(item.cast<String, dynamic>()))
        .toList();
  }
}
