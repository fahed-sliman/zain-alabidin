import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../models/student_dashboard.dart';

/// `GET /users/student-dashboard` (plan §2 · row 5).
abstract class DashboardRepository {
  Future<StudentDashboard> getStudentDashboard();
}

class ApiDashboardRepository implements DashboardRepository {
  final ApiClient api;

  const ApiDashboardRepository({required this.api});

  @override
  Future<StudentDashboard> getStudentDashboard() async {
    final data = await api.get(AppEndpoints.studentDashboard);
    final json = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};

    return StudentDashboard.fromJson(json);
  }
}
