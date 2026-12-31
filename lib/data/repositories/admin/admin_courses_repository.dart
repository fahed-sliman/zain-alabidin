import '../../../core/constants/app_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json_reader.dart';
import '../../../models/admin/admin_course.dart';

abstract class AdminCoursesRepository {
  Future<List<AdminCourse>> fetchCourses({
    int? page,
    int? limit,
    String? search,
  });
}

/// Reads admin courses from a single endpoint; frontend filters by type.
class ApiAdminCoursesRepository implements AdminCoursesRepository {
  final ApiClient api;

  const ApiAdminCoursesRepository({required this.api});

  @override
  Future<List<AdminCourse>> fetchCourses({
    int? page,
    int? limit,
    String? search,
  }) async {
    final query = <String, dynamic>{};
    if (page != null) query['page'] = page;
    if (limit != null) query['limit'] = limit;
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    final data = await api.get(
      AppEndpoints.adminCourses,
      queryParameters: query.isEmpty ? null : query,
    );
    return jsonObjectList(data).map(AdminCourse.fromJson).toList();
  }
}
