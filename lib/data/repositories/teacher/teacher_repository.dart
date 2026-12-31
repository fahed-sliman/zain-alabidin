import '../../../models/announcement_model.dart';
import '../../../models/notification_model.dart';
import '../../../models/teacher/teacher_attendance_record.dart';
import '../../../models/teacher/teacher_halaqah.dart';
import '../../../models/teacher/teacher_profile.dart';
import '../../../models/teacher/teacher_recitation_record.dart';
import '../../../models/teacher/teacher_session.dart';
import '../../../models/teacher/teacher_student.dart';
import '../../../models/teacher/teacher_student_note.dart';

abstract class TeacherRepository {
  Future<TeacherProfile> fetchProfile();
  Future<List<TeacherHalaqah>> fetchHalaqat();
  Future<List<TeacherStudent>> fetchHalaqahStudents(String halaqahId);
  Future<List<TeacherSession>> fetchSessions(String halaqahId);
  Future<TeacherSession> createSession({
    required String halaqahId,
    required String startTime,
    required String endTime,
    required String notes,
    required bool hasRecitation,
  });
  Future<TeacherSession> updateSession(TeacherSession session);
  Future<void> deleteSession(String sessionId);
  Future<List<TeacherAttendanceRecord>> fetchSessionAttendance(
    String sessionId,
  );
  Future<void> saveSessionAttendance(
    String sessionId,
    List<TeacherAttendanceRecord> records,
  );
  Future<List<TeacherRecitationRecord>> fetchSessionRecitation({
    required String circleId,
    required String sessionId,
  });
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<TeacherRecitationRecord> records,
  });
  Future<void> deleteRecitation(String recitationId);
  Future<List<TeacherStudentNote>> fetchStudentNotes({
    required String studentId,
    required String sessionId,
  });
  Future<TeacherStudentNote> addStudentNote({
    required String studentId,
    required String sessionId,
    required String content,
  });
  Future<List<AnnouncementModel>> fetchAnnouncements();
  Future<List<NotificationModel>> fetchNotifications();
}
