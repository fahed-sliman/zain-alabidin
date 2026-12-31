import '../../../core/constants/app_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json_reader.dart';
import '../../../models/admin/admin_session.dart';
import '../../../models/admin/admin_session_attendance.dart';
import '../../../models/admin/admin_session_recitation.dart';
import '../../../models/admin/admin_student_note.dart';

abstract class AdminSessionsRepository {
  Future<List<AdminSession>> fetchSessions(String circleId);
  Future<List<AdminSessionAttendanceRecord>> fetchSessionAttendance(
    String sessionId,
  );
  Future<void> saveSessionAttendance(
    String sessionId,
    List<AdminSessionAttendanceRecord> records,
  );
  Future<List<AdminSessionRecitationRecord>> fetchSessionRecitation(
    String sessionId,
  );
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<AdminSessionRecitationRecord> records,
  });
  Future<List<AdminStudentNote>> fetchStudentNotes(
    String studentId,
    String sessionId,
  );
  Future<void> addStudentNote({
    required String studentId,
    required String sessionId,
    required String content,
  });
}

class ApiAdminSessionsRepository implements AdminSessionsRepository {
  final ApiClient _api;

  const ApiAdminSessionsRepository({required ApiClient api}) : _api = api;

  @override
  Future<List<AdminSession>> fetchSessions(String circleId) async {
    final data = await _api.get(AppEndpoints.adminHalaqatSessions(circleId));
    final list = jsonObjectList(data);
    return list.map(AdminSession.fromJson).toList();
  }

  @override
  Future<List<AdminSessionAttendanceRecord>> fetchSessionAttendance(
    String sessionId,
  ) async {
    final data = await _api.get(AppEndpoints.adminSessionAttendance(sessionId));
    final list = jsonObjectList(data);
    return list.map(AdminSessionAttendanceRecord.fromJson).toList();
  }

  @override
  Future<void> saveSessionAttendance(
    String sessionId,
    List<AdminSessionAttendanceRecord> records,
  ) async {
    await _api.patch(
      AppEndpoints.adminSessionAttendance(sessionId),
      data: {
        'students': records
            .where((r) => r.studentId.trim().isNotEmpty)
            .map((r) => {
                  'studentId': int.tryParse(r.studentId) ?? r.studentId,
                  'status': r.status.name,
                })
            .toList(),
      },
    );
  }

  @override
  Future<List<AdminSessionRecitationRecord>> fetchSessionRecitation(
    String sessionId,
  ) async {
    final data = await _api.get(AppEndpoints.adminSessionRecitation(sessionId));
    final list = jsonObjectList(data);
    return list.map(AdminSessionRecitationRecord.fromJson).toList();
  }

  @override
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<AdminSessionRecitationRecord> records,
  }) async {
    await _api.post(
      '/recitations/circle/$circleId/session/$sessionId/bulk',
      data: {
        'students': records
            .where((r) => r.studentId.trim().isNotEmpty)
            .map((r) => {
                  'studentId': int.tryParse(r.studentId) ?? r.studentId,
                  'grade': r.grade,
                  'notes': r.notes,
                  'from': r.fromAyah,
                  'to': r.toAyah,
                  'requiredSurahId': r.requiredSurahId,
                  'requiredFrom': r.homeworkFromAyah,
                  'requiredTo': r.homeworkToAyah,
                })
            .toList(),
      },
    );
  }

  @override
  Future<List<AdminStudentNote>> fetchStudentNotes(
    String studentId,
    String sessionId,
  ) async {
    final data = await _api.get(
      AppEndpoints.adminStudentNotes(studentId, sessionId),
    );
    final list = jsonObjectList(data);
    return list.map(AdminStudentNote.fromJson).toList();
  }

  @override
  Future<void> addStudentNote({
    required String studentId,
    required String sessionId,
    required String content,
  }) async {
    await _api.post(
      AppEndpoints.adminStudentNotes(studentId, sessionId),
      data: {'note': content},
    );
  }
}
