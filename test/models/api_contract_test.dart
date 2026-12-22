import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/models/announcement_model.dart';
import 'package:my_masjid/models/attendance_model.dart';
import 'package:my_masjid/models/auth_session.dart';
import 'package:my_masjid/models/recitation_model.dart';
import 'package:my_masjid/models/teacher_note.dart';
import 'package:my_masjid/models/user_summary.dart';

/// Golden payloads mirrored from the backend Swagger response DTOs.
///
/// These pin the canonical field names agreed between Flutter and NestJS so a
/// backend contract change cannot silently break the client.
void main() {
  group('canonical backend contract', () {
    test('POST /users/verify-otp -> {accessToken, role}', () {
      final session = AuthSession.fromJson(<String, dynamic>{
        'accessToken': 'jwt-token',
        'role': 'admin',
      });
      expect(session.token, 'jwt-token');
      expect(session.normalizedRole, 'admin');
      expect(session.isAdmin, isTrue);
    });

    test('GET /users/get_current_user -> {id,name,email,role,isActive}', () {
      final user = UserSummary.fromJson(<String, dynamic>{
        'id': 7,
        'name': 'أحمد',
        'email': 'admin@masjid.com',
        'role': 'parent',
        'isActive': true,
      });
      expect(user.id, '7');
      expect(user.email, 'admin@masjid.com');
      expect(user.role, 'parent');
      expect(user.isActive, isTrue);
    });

    test('announcements -> {id,title,content,date,audience,attachments}', () {
      final item = AnnouncementModel.fromJson(<String, dynamic>{
        'id': 3,
        'title': 'اجتماع',
        'content': 'اجتماع أولياء الأمور',
        'date': '2026-12-21T10:00:00.000Z',
        'audience': 'all',
        'attachments': <dynamic>[
          <String, dynamic>{
            'type': 'image',
            'filePath': 'https://example.com/cover.png',
            'fileName': 'cover.png',
          },
        ],
      });
      expect(item.title, 'اجتماع');
      expect(item.content, 'اجتماع أولياء الأمور');
      expect(item.category, 'all');
      expect(item.imageUrl, 'https://example.com/cover.png');
      expect(item.date, isNotEmpty);
    });

    test('parent notes -> {teacher,date,content,session}', () {
      final note = TeacherNote.fromJson(<String, dynamic>{
        'teacher': <String, dynamic>{'id': 4, 'name': 'المعلم'},
        'date': '2026-12-21T10:00:00.000Z',
        'content': 'حفظ جيد',
        'session': <String, dynamic>{'id': 9, 'date': '2026-12-21'},
      });
      expect(note.teacherId, '4');
      expect(note.teacherName, 'المعلم');
      expect(note.content, 'حفظ جيد');
      expect(note.date, isNotEmpty);
    });

    test('attendance records use status (not attendanceState)', () {
      final record = AttendanceRecord.fromJson(<String, dynamic>{
        'courseName': 'دورة قرآن',
        'courseSchedule': 'السبت',
        'sessionDate': '2026-12-21',
        'status': 'late',
      });
      expect(record.kind, AttendanceKind.late);
      expect(record.toJson()['status'], 'late');
    });

    test('recitation page counters and rows use canonical field names', () {
      final counters = RecitationSummary.fromJson(<String, dynamic>{
        'totalPages': 12,
        'totalSurahs': 3,
        'totalAyahs': 42,
        'recitations': <dynamic>[],
      });
      expect(counters.totalPages, 12);
      expect(counters.totalSurahs, 3);
      expect(counters.totalAyahs, 42);

      final row = RecitationRecord.fromJson(<String, dynamic>{
        'surahName': 'البقرة',
        'fromAyah': 1,
        'toAyah': 10,
        'ayahsCount': 10,
        'notes': 'ممتاز',
        'grade': 95,
        'sessionDate': '2026-12-21',
      });
      expect(row.fromAyah, 1);
      expect(row.toAyah, 10);
      expect(row.ayahsCount, 10);
      expect(row.notes, 'ممتاز');
      // Raw API grade 95 is normalized to the UI's 0–10 scale.
      expect(row.grade, 9.5);
    });
  });
}
