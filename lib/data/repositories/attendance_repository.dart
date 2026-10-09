import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../models/attendance_model.dart';

/// `GET /attendance?courseId=` (plan §2 · row 8).
///
/// `courseId` is omitted entirely when "الكل" is chosen (D8/A5).
abstract class AttendanceRepository {
  Future<AttendancePageData> fetchAttendance({String? courseId});
}

class ApiAttendanceRepository implements AttendanceRepository {
  final ApiClient api;

  const ApiAttendanceRepository({required this.api});

  @override
  Future<AttendancePageData> fetchAttendance({String? courseId}) async {
    final data = await api.get(
      AppEndpoints.attendance,
      queryParameters: courseId == null || courseId.isEmpty
          ? null
          : {'courseId': courseId},
    );
    final json = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};

    return AttendancePageData.fromJson(json);
  }
}
