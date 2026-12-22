import '../../../core/constants/app_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json_reader.dart';
import '../../../models/admin/admin_halaqah.dart';
import '../../../models/admin/admin_student.dart';
import '../../../models/attendance_model.dart';
import '../../../models/notification_model.dart';
import '../../../models/recitation_model.dart';
import '../../../models/surah_progress.dart';
import '../users_repository.dart';

Map<String, dynamic> _unwrap(dynamic data) {
  if (data is Map) {
    final map = data.cast<String, dynamic>();
    final nested = jsonObject(map, ['data', 'result']);
    return nested.isEmpty ? map : <String, dynamic>{...nested, ...map};
  }
  return const <String, dynamic>{};
}

/// Read-only admin data that is shared by detail screens.
abstract class AdminReadRepository {
  Future<List<AdminHalaqah>> fetchHalaqat(String courseId);
  Future<AdminHalaqah> fetchHalaqahManagement(String id);
  Future<List<AdminStudent>> fetchHalaqatStudents(String halaqahId);
  Future<List<AttendanceRecord>> fetchStudentAttendance(String studentId);
  Future<AttendancePageData> fetchStudentAttendancePage(String studentId);
  Future<List<RecitationRecord>> fetchStudentRecitation(String studentId);
  Future<RecitationPageData> fetchStudentRecitationPage(String studentId);
  Future<List<SurahProgress>> fetchStudentSurahProgress(String studentId);
  Future<List<NotificationModel>> fetchNotifications();
}

/// Reads the admin endpoints through the shared [ApiClient].
class ApiAdminReadRepository implements AdminReadRepository {
  ApiAdminReadRepository({
    required this.api,
    UsersRepository? users,
  }) : users = users ?? ApiUsersRepository(api: api);

  final ApiClient api;
  final UsersRepository users;

  @override
  Future<List<AdminHalaqah>> fetchHalaqat(String courseId) async {
    final data = await api.get(AppEndpoints.adminCourseHalaqat(courseId));
    return jsonObjectList(data).map(AdminHalaqah.fromJson).toList();
  }

  @override
  Future<AdminHalaqah> fetchHalaqahManagement(String id) async {
    final data = await api.get(AppEndpoints.adminHalaqahManagement(id));
    if (data is Map) {
      final wrapped = jsonObject(data.cast<String, dynamic>(), [
        'data',
        'result',
        'circle',
        'halaqah',
      ]);
      if (wrapped.isNotEmpty) return AdminHalaqah.fromJson(wrapped);
      return AdminHalaqah.fromJson(data.cast<String, dynamic>());
    }
    final items = jsonObjectList(data);
    return AdminHalaqah.fromJson(items.isEmpty ? const {} : items.first);
  }

  @override
  Future<List<AdminStudent>> fetchHalaqatStudents(String halaqahId) async {
    final summaries = await users.fetchAdminStudents(circleId: halaqahId);
    return summaries.map(AdminStudent.fromUser).toList(growable: false);
  }

  @override
  Future<List<AttendanceRecord>> fetchStudentAttendance(
    String studentId,
  ) async {
    final page = await fetchStudentAttendancePage(studentId);
    return page.records;
  }

  @override
  Future<AttendancePageData> fetchStudentAttendancePage(
    String studentId,
  ) async {
    final data = await api.get(AppEndpoints.adminStudentAttendance(studentId));
    return AttendancePageData.fromJson(_unwrap(data));
  }

  @override
  Future<List<RecitationRecord>> fetchStudentRecitation(
    String studentId,
  ) async {
    final page = await fetchStudentRecitationPage(studentId);
    return page.records;
  }

  @override
  Future<RecitationPageData> fetchStudentRecitationPage(
    String studentId,
  ) async {
    final data = await api.get(AppEndpoints.adminStudentRecitation(studentId));
    return RecitationPageData.fromJson(_unwrap(data));
  }

  @override
  Future<List<SurahProgress>> fetchStudentSurahProgress(
    String studentId,
  ) async {
    final data = await api.get(
      AppEndpoints.adminStudentSurahProgress(studentId),
    );
    return jsonObjectList(data).map(SurahProgress.fromJson).toList();
  }

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    final data = await api.get(AppEndpoints.adminNotifications);
    return jsonObjectList(data).map(NotificationModel.fromJson).toList();
  }
}

/// Offline fallback for tests and previews.
class StubAdminReadRepository implements AdminReadRepository {
  const StubAdminReadRepository();

  @override
  Future<List<AdminHalaqah>> fetchHalaqat(String courseId) async => const [];

  @override
  Future<AdminHalaqah> fetchHalaqahManagement(String id) async =>
      AdminHalaqah(id: id, name: '');

  @override
  Future<List<AdminStudent>> fetchHalaqatStudents(String halaqahId) async =>
      const [];

  @override
  Future<List<AttendanceRecord>> fetchStudentAttendance(
    String studentId,
  ) async => const [];

  @override
  Future<AttendancePageData> fetchStudentAttendancePage(
    String studentId,
  ) async => const AttendancePageData.empty();

  @override
  Future<List<RecitationRecord>> fetchStudentRecitation(
    String studentId,
  ) async => const [];

  @override
  Future<RecitationPageData> fetchStudentRecitationPage(
    String studentId,
  ) async => const RecitationPageData.empty();

  @override
  Future<List<SurahProgress>> fetchStudentSurahProgress(
    String studentId,
  ) async => const [];

  @override
  Future<List<NotificationModel>> fetchNotifications() async => const [];
}
