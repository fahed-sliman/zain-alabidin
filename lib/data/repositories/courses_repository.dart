import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/course_model.dart';

/// `GET /courses/student` (falls back to `/courses`) with frontend type filtering.
abstract class CoursesRepository {
  Future<List<CourseModel>> fetchCourses({
    int? page,
    int? limit,
    String? search,
  });
}

class ApiCoursesRepository implements CoursesRepository {
  final ApiClient api;

  const ApiCoursesRepository({required this.api});

  @override
  Future<List<CourseModel>> fetchCourses({
    int? page,
    int? limit,
    String? search,
  }) async {
    final query = <String, dynamic>{};
    if (page != null) query['page'] = page;
    if (limit != null) query['limit'] = limit;
    if (search != null && search.trim().isNotEmpty) query['search'] = search.trim();
    dynamic data;
    try {
      data = await api.get(
        AppEndpoints.studentCourses,
        queryParameters: query.isEmpty ? null : query,
      );
    } catch (_) {
      data = await api.get(
        AppEndpoints.courses,
        queryParameters: query.isEmpty ? null : query,
      );
    }

    return jsonObjectList(data).map(CourseModel.fromJson).toList();
  }
}
