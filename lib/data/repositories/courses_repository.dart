import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/course_model.dart';

/// `GET /courses/student` (falls back to `/courses`) with frontend type filtering.
abstract class CoursesRepository {
  Future<List<CourseModel>> fetchCourses();
}

class ApiCoursesRepository implements CoursesRepository {
  final ApiClient api;

  const ApiCoursesRepository({required this.api});

  @override
  Future<List<CourseModel>> fetchCourses() async {
    dynamic data;
    try {
      data = await api.get(AppEndpoints.studentCourses);
    } catch (_) {
      data = await api.get(AppEndpoints.courses);
    }

    return jsonObjectList(data).map(CourseModel.fromJson).toList();
  }
}
