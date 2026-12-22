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
                  'status': r.isPresent ? 'present' : 'absent',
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

class StubAdminSessionsRepository implements AdminSessionsRepository {
  const StubAdminSessionsRepository();

  @override
  Future<List<AdminSession>> fetchSessions(String circleId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      AdminSession(
        id: 'sess_1',
        halaqahId: 'h1',
        date: '2026-09-15',
        startTime: '8:00',
        endTime: '10:00',
        notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
        hasRecitation: true,
      ),
      AdminSession(
        id: 'sess_2',
        halaqahId: 'h1',
        date: '2026-09-23',
        startTime: '8:00',
        endTime: '10:00',
        notes: '',
        hasRecitation: true,
      ),
    ];
  }

  @override
  Future<void> saveSessionAttendance(
    String sessionId,
    List<AdminSessionAttendanceRecord> records,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<List<AdminSessionAttendanceRecord>> fetchSessionAttendance(
    String sessionId,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      AdminSessionAttendanceRecord(
        studentId: 'st_1',
        studentName: 'أحمد السعيد',
        isPresent: true,
      ),
      AdminSessionAttendanceRecord(
        studentId: 'st_2',
        studentName: 'عبد الرحمن السيد',
        isPresent: false,
      ),
      AdminSessionAttendanceRecord(
        studentId: 'st_3',
        studentName: 'كريم الحمصي',
        isPresent: false,
      ),
      AdminSessionAttendanceRecord(
        studentId: 'st_4',
        studentName: 'محمود العلي',
        isPresent: true,
      ),
    ];
  }

  @override
  Future<List<AdminSessionRecitationRecord>> fetchSessionRecitation(
    String sessionId,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      AdminSessionRecitationRecord(
        studentId: 'st_1',
        studentName: 'أحمد السعيد',
        fromAyah: 1,
        toAyah: 20,
        grade: 9,
        maxGrade: 10,
        homeworkFromAyah: 20,
        homeworkToAyah: 20,
        homeworkSurah: 'البقرة',
        notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
      ),
      AdminSessionRecitationRecord(
        studentId: 'st_2',
        studentName: 'عبد الرحمن السيد',
        fromAyah: 21,
        toAyah: 40,
        grade: 10,
        maxGrade: 10,
        homeworkFromAyah: 41,
        homeworkToAyah: 50,
        homeworkSurah: 'البقرة',
        notes: 'تلاوة ممتازة ومتقنة',
      ),
    ];
  }

  @override
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<AdminSessionRecitationRecord> records,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<List<AdminStudentNote>> fetchStudentNotes(
    String studentId,
    String sessionId,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const [
      AdminStudentNote(
        id: 'note_1',
        teacherName: 'أ. حسن الحموي',
        date: '2026-09-17',
        content: 'شغب مستمر في حلقة القرآن',
      ),
      AdminStudentNote(
        id: 'note_2',
        teacherName: 'أ. محمود الحلبي',
        date: '2026-09-17',
        content: 'تم ترشيح الطالب عبد أحمد السعيد لسبر الأوقاف',
      ),
    ];
  }

  @override
  Future<void> addStudentNote({
    required String studentId,
    required String sessionId,
    required String content,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
}
