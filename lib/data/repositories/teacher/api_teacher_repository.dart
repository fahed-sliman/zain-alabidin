import '../../../core/constants/app_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/date_time_ext.dart';
import '../../../core/utils/json_reader.dart';
import '../../../models/announcement_model.dart';
import '../../../models/notification_model.dart';
import '../../../models/teacher/teacher_attendance_record.dart';
import '../../../models/teacher/teacher_halaqah.dart';
import '../../../models/teacher/teacher_profile.dart';
import '../../../models/teacher/teacher_recitation_record.dart';
import '../../../models/teacher/teacher_session.dart';
import '../../../models/teacher/teacher_student.dart';
import '../../../models/teacher/teacher_student_note.dart';
import 'teacher_repository.dart';

class ApiTeacherRepository implements TeacherRepository {
  final ApiClient api;

  const ApiTeacherRepository({required this.api});

  @override
  Future<TeacherProfile> fetchProfile() async {
    final data = await api.get(AppEndpoints.profile);
    final json = _asMap(data);
    return TeacherProfile(
      id: jsonString(json, ['id']),
      name: jsonString(json, ['name', 'fullName', 'full_name']),
      email: jsonString(json, ['email']),
      dateOfJoin: displayDate(
        jsonString(json, ['dateOfJoin', 'date_of_join', 'createdAt']),
      ),
    );
  }

  @override
  Future<List<TeacherHalaqah>> fetchHalaqat() async {
    final data = await api.get(AppEndpoints.teacherCircles);
    return _asList(data).map((e) {
      final json = _asMap(e);
      final course = _asMap(json['course']);
      final type = jsonString(json, ['type', 'courseType', 'course_type']).trim().isNotEmpty
          ? jsonString(json, ['type', 'courseType', 'course_type']).trim()
          : jsonString(course, ['type', 'courseType', 'course_type']).trim();
      final isQuran = type.contains('قرآن') || type.toLowerCase().contains('quran');
      final name = jsonString(json, ['name', 'circleName']);
      final courseDescription = jsonString(course, ['description', 'courseDescription', 'course_description']);
      return TeacherHalaqah(
        id: jsonString(json, ['id', 'circleId']),
        name: name,
        description: jsonString(json, ['courseDescription', 'course_description', 'description']).isNotEmpty
            ? jsonString(json, ['courseDescription', 'course_description', 'description'])
            : (courseDescription.isNotEmpty ? courseDescription : jsonString(course, ['name'], fallback: name)),
        studentsCount: jsonInt(json, ['studentCount', 'studentsCount']),
        sessionsCount: jsonInt(json, ['sessionsCount', 'sessionCount']),
        schedule: jsonString(json, ['scheduleTime', 'schedule_time', 'schedule']).isNotEmpty
            ? jsonString(json, ['scheduleTime', 'schedule_time', 'schedule'])
            : jsonString(course, ['scheduleType', 'schedule_type', 'schedule']),
        isActive: jsonBool(json, ['isActive'], fallback: jsonBool(course, ['isActive'], fallback: true)),
        type: isQuran ? TeacherHalaqahType.quran : TeacherHalaqahType.scientific,
      );
    }).toList();
  }

  @override
  Future<List<TeacherStudent>> fetchHalaqahStudents(String halaqahId) async {
    final data = await api.get(AppEndpoints.adminHalaqahManagement(halaqahId));
    final json = _asMap(data);
    final students = _asList(json['students']);
    return students.map((e) {
      final m = _asMap(e);
      return TeacherStudent(
        id: jsonString(m, ['id', 'studentId']),
        name: jsonString(m, ['name', 'fullName', 'studentName']),
        imageUrl: _readImage(m),
      );
    }).toList();
  }

  @override
  Future<List<TeacherSession>> fetchSessions(String halaqahId) async {
    final data = await api.get(AppEndpoints.adminHalaqatSessions(halaqahId));
    return _asList(data).map((e) {
      final json = _asMap(e);
      final circle = _asMap(json['circle']);
      return TeacherSession(
        id: jsonString(json, ['id', 'sessionId']),
        halaqahId: jsonString(json, ['circleId', 'halaqahId'], fallback: jsonString(circle, ['id'], fallback: halaqahId)),
        date: displayDate(jsonString(json, ['sessionDate', 'date'])),
        startTime: jsonString(json, ['startTime']),
        endTime: jsonString(json, ['endTime']),
        notes: jsonString(json, ['notes']),
        hasRecitation: jsonBool(json, ['hasRecitation'], fallback: true),
      );
    }).toList();
  }

  @override
  Future<TeacherSession> createSession({
    required String halaqahId,
    required String startTime,
    required String endTime,
    required String notes,
    required bool hasRecitation,
  }) async {
    await api.post(
      AppEndpoints.adminHalaqatSessions(halaqahId),
      data: {
        'startTime': startTime,
        'endTime': endTime,
        if (notes.trim().isNotEmpty) 'notes': notes,
      },
    );
    return TeacherSession(
      id: '',
      halaqahId: halaqahId,
      date: DateTime.now().toIso8601String().split('T').first,
      startTime: startTime,
      endTime: endTime,
      notes: notes,
      hasRecitation: hasRecitation,
    );
  }

  @override
  Future<TeacherSession> updateSession(TeacherSession session) async {
    await api.patch(AppEndpoints.session(session.id), data: {
      'startTime': session.startTime,
      'endTime': session.endTime,
      'notes': session.notes,
    });
    return session;
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    await api.delete(AppEndpoints.session(sessionId));
  }

  @override
  Future<List<TeacherAttendanceRecord>> fetchSessionAttendance(String sessionId) async {
    final data = await api.get(AppEndpoints.adminSessionAttendance(sessionId));
    return _asList(data).map((e) {
      final json = _asMap(e);
      final first = jsonString(json, ['firstName', 'first_name']);
      final last = jsonString(json, ['lastName', 'last_name']);
      final name = '$first $last'.trim();
      final status = jsonString(json, ['status']).toLowerCase();
      return TeacherAttendanceRecord(
        studentId: jsonString(json, ['studentId', 'id']),
        studentName: name.isEmpty ? jsonString(json, ['name', 'studentName']) : name,
        imageUrl: _readImage(json),
        isPresent: status == 'present' || status == 'late',
      );
    }).toList();
  }

  @override
  Future<void> saveSessionAttendance(String sessionId, List<TeacherAttendanceRecord> records) async {
    await api.patch(AppEndpoints.adminSessionAttendance(sessionId), data: {
      'students': records
          .where((r) => r.studentId.trim().isNotEmpty)
          .map((r) => {
                'studentId': int.tryParse(r.studentId) ?? r.studentId,
                'status': r.isPresent ? 'present' : 'absent',
              })
          .toList(),
    });
  }

  @override
  Future<List<TeacherRecitationRecord>> fetchSessionRecitation(String sessionId) async {
    // The admin-scoped endpoint /recitations/session/{id}/admin returns 403 for teachers.
    // Use the teacher-accessible list and filter by session id.
    final data = await api.get(AppEndpoints.teacherRecitations);
    final sessionIdStr = sessionId.toString();
    return _asList(data).where((e) {
      final json = _asMap(e);
      final session = _asMap(json['session']);
      final sid = jsonString(json, ['sessionId', 'session_id'], fallback: jsonString(session, ['id']));
      return sid == sessionIdStr;
    }).map((e) {
      final json = _asMap(e);
      final student = _asMap(json['student']);
      final requiredSurah = _asMap(json['requiredSurah']);
      final first = jsonString(student, ['firstName', 'first_name']);
      final last = jsonString(student, ['lastName', 'last_name']);
      final name = '$first $last'.trim();
      final gradeRaw = json['grade'];
      final grade = gradeRaw is num ? gradeRaw.toInt() : int.tryParse(gradeRaw?.toString() ?? '') ?? 0;
      final from = jsonInt(json, ['from', 'fromAyah'], fallback: 0);
      final to = jsonInt(json, ['to', 'toAyah'], fallback: 0);
      final ayahInfo = _ayahRangeFromItems(json['ayahs'], fallbackFrom: from, fallbackTo: to);
      final requiredSurahId = jsonInt(json, ['requiredSurahId', 'required_surah_id'],
          fallback: jsonInt(requiredSurah, ['id', 'number'], fallback: 1));
      final requiredSurahName = jsonString(requiredSurah, ['name'],
          fallback: jsonString(json, ['requiredSurahName', 'required_surah_name', 'homeworkSurah']));
      return TeacherRecitationRecord(
        studentId: jsonString(student, ['id'], fallback: jsonString(json, ['studentId', 'id'])),
        studentName: name.isEmpty ? jsonString(json, ['name', 'studentName']) : name,
        imageUrl: _readImage(student).isNotEmpty ? _readImage(student) : _readImage(json),
        surahId: ayahInfo.surahId > 0 ? ayahInfo.surahId : requiredSurahId,
        fromAyah: ayahInfo.from > 0 ? ayahInfo.from : (from > 0 ? from : 1),
        toAyah: ayahInfo.to > 0 ? ayahInfo.to : (to > 0 ? to : 1),
        grade: grade.clamp(0, 100),
        maxGrade: 100,
        requiredSurahId: requiredSurahId > 0 ? requiredSurahId : 1,
        homeworkFromAyah: jsonInt(json, ['requiredFrom', 'required_from', 'homeworkFromAyah'], fallback: 1),
        homeworkToAyah: jsonInt(json, ['requiredTo', 'required_to', 'homeworkToAyah'], fallback: 1),
        homeworkSurah: requiredSurahName.isNotEmpty ? requiredSurahName : 'الفاتحة',
        notes: jsonString(json, ['notes']),
      );
    }).toList();
  }

  @override
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<TeacherRecitationRecord> records,
  }) async {
    await api.post(
      AppEndpoints.recitationBulk(circleId, sessionId),
      data: {
        'students': records
            .where((r) => r.studentId.trim().isNotEmpty)
            .map((r) => {
                  'studentId': int.tryParse(r.studentId) ?? r.studentId,
                  'grade': r.grade,
                  'notes': r.notes,
                  'from': r.fromAyah,
                  'to': r.toAyah,
                  'surahId': r.surahId,
                  'requiredSurahId': r.requiredSurahId > 0 ? r.requiredSurahId : r.surahId,
                  'requiredFrom': r.homeworkFromAyah,
                  'requiredTo': r.homeworkToAyah,
                })
            .toList(),
      },
    );
  }

  @override
  Future<List<TeacherStudentNote>> fetchStudentNotes({
    required String studentId,
    required String sessionId,
  }) async {
    final data = await api.get(AppEndpoints.adminStudentNotes(studentId, sessionId));
    return _asList(data).map((e) {
      final json = _asMap(e);
      final teacher = _asMap(json['teacher']);
      return TeacherStudentNote(
        id: jsonString(json, ['id']),
        teacherName: jsonString(teacher, ['name']).isNotEmpty
            ? jsonString(teacher, ['name'])
            : jsonString(json, ['teacherName', 'teacher_name']),
        date: displayDate(jsonString(json, ['createdAt', 'date'])),
        content: jsonString(json, ['note', 'content']),
      );
    }).toList();
  }

  @override
  Future<TeacherStudentNote> addStudentNote({
    required String studentId,
    required String sessionId,
    required String content,
  }) async {
    final data = await api.post(AppEndpoints.adminStudentNotes(studentId, sessionId), data: {
      'note': content,
    });
    final json = _asMap(data);
    final teacher = _asMap(json['teacher']);
    final teacherName = jsonString(teacher, ['name'], fallback: jsonString(json, ['teacherName']));
    return TeacherStudentNote(
      id: jsonString(json, ['id'], fallback: DateTime.now().millisecondsSinceEpoch.toString()),
      teacherName: teacherName,
      date: displayDate(
        jsonString(json, ['createdAt', 'date'], fallback: DateTime.now().toIso8601String()),
      ),
      content: jsonString(json, ['note', 'content'], fallback: content),
    );
  }

  @override
  Future<List<AnnouncementModel>> fetchAnnouncements() async {
    final data = await api.get(AppEndpoints.announcements);
    return _asList(data).whereType<Map>().map((e) => AnnouncementModel.fromJson(e.cast<String, dynamic>())).toList();
  }

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    final data = await api.get(AppEndpoints.teacherAndAdminNotifications);
    return _asList(data).whereType<Map>().map((e) => NotificationModel.fromJson(e.cast<String, dynamic>())).toList();
  }

  _AyahRange _ayahRangeFromItems(dynamic items, {required int fallbackFrom, required int fallbackTo}) {
    int from = fallbackFrom;
    int to = fallbackTo;
    int surahId = 0;
    for (final item in _asList(items)) {
      final m = _asMap(item);
      final ayah = _asMap(m['ayah']);
      final n = jsonInt(ayah, ['ayahNumber', 'ayah_number']);
      final sid = jsonInt(ayah, ['surahId', 'surah_id']);
      if (sid > 0 && surahId == 0) surahId = sid;
      if (n > 0) {
        from = from <= 0 ? n : (n < from ? n : from);
        to = to <= 0 ? n : (n > to ? n : to);
      }
    }
    return _AyahRange(from: from, to: to, surahId: surahId);
  }

  String _readImage(Map<String, dynamic> json) {
    final direct = jsonString(json, ['image', 'imageUrl', 'image_url', 'avatar', 'avatarUrl', 'photo', 'photoUrl', 'profileImage']);
    if (direct.isNotEmpty) return direct;
    final nested = _asMap(json['student']);
    return jsonString(nested, ['image', 'imageUrl', 'image_url', 'avatar', 'avatarUrl', 'photo', 'photoUrl', 'profileImage']);
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return data.cast<String, dynamic>();
    return <String, dynamic>{};
  }

  List<dynamic> _asList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      final m = data.cast<String, dynamic>();
      for (final key in const ['data', 'items', 'results', 'sessions', 'circles', 'students', 'records']) {
        final v = m[key];
        if (v is List) return v;
      }
    }
    return const [];
  }
}

class _AyahRange {
  final int from;
  final int to;
  final int surahId;
  const _AyahRange({required this.from, required this.to, required this.surahId});
}
