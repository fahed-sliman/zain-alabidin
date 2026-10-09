import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/course_model.dart';

/// `GET /courses/quran` + `GET /courses/scientific` (plan §2 · row 6).
abstract class CoursesRepository {
  Future<List<CourseModel>> fetchCourses();
}

class ApiCoursesRepository implements CoursesRepository {
  final ApiClient api;

  const ApiCoursesRepository({required this.api});

  @override
  Future<List<CourseModel>> fetchCourses() async {
    final responses = await Future.wait([
      api.get(AppEndpoints.quranCourses),
      api.get(AppEndpoints.scientificCourses),
    ]);

    return responses.expand(jsonObjectList).map(CourseModel.fromJson).toList();
  }
}
