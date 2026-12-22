import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/models/admin/admin_session.dart';
import 'package:my_masjid/models/admin/admin_session_attendance.dart';
import 'package:my_masjid/models/admin/admin_session_recitation.dart';
import 'package:my_masjid/models/admin/admin_student_note.dart';

void main() {
  group('Admin Session Models', () {
    test('AdminSession fromJson and toJson', () {
      final json = {
        'id': 'sess_1',
        'halaqah_id': 'h1',
        'date': '2026-09-15',
        'startTime': '8:00',
        'endTime': '10:00',
        'notes': 'ملاحظة',
        'hasRecitation': true,
      };

      final session = AdminSession.fromJson(json);
      expect(session.id, 'sess_1');
      expect(session.halaqahId, 'h1');
      expect(session.date, '15/09/2026');
      expect(session.startTime, '8:00');
      expect(session.endTime, '10:00');
      expect(session.notes, 'ملاحظة');
      expect(session.hasRecitation, isTrue);

      final map = session.toJson();
      expect(map['id'], 'sess_1');
      expect(map['hasRecitation'], isTrue);
    });

    test('AdminSessionAttendanceRecord fromJson and copyWith', () {
      final json = {
        'student_id': 'st_1',
        'student_name': 'أحمد السعيد',
        'is_present': true,
      };

      final record = AdminSessionAttendanceRecord.fromJson(json);
      expect(record.studentId, 'st_1');
      expect(record.studentName, 'أحمد السعيد');
      expect(record.isPresent, isTrue);

      final toggled = record.copyWith(isPresent: false);
      expect(toggled.isPresent, isFalse);
    });

    test('AdminSessionRecitationRecord fromJson and toJson', () {
      final json = {
        'student_id': 'st_1',
        'student_name': 'أحمد السعيد',
        'from_ayah': 1,
        'to_ayah': 20,
        'grade': 9,
        'max_grade': 10,
        'homework_from_ayah': 20,
        'homework_to_ayah': 20,
        'homework_surah': 'البقرة',
        'notes': 'ممتاز',
      };

      final record = AdminSessionRecitationRecord.fromJson(json);
      expect(record.studentId, 'st_1');
      expect(record.fromAyah, 1);
      expect(record.toAyah, 20);
      expect(record.grade, 9);
      expect(record.maxGrade, 10);
      expect(record.homeworkSurah, 'البقرة');
      expect(record.notes, 'ممتاز');

      final map = record.toJson();
      expect(map['grade'], 9);
      expect(map['homeworkSurah'], 'البقرة');
    });

    test('AdminSession.latest picks the newest by date, time then id', () {
      final latest = AdminSession.latest([
        const AdminSession(id: 'a', date: '2026-09-15', startTime: '10:00'),
        const AdminSession(id: 'b', date: '2026-09-23', startTime: '08:00'),
        const AdminSession(id: 'c', date: '2026-09-23', startTime: '09:00'),
      ]);

      expect(latest?.id, 'c');
      expect(AdminSession.latest(const []), isNull);
    });

    test('AdminStudentNote fromJson and toJson', () {
      final json = {
        'id': 'note_1',
        'teacher_name': 'أ. حسن الحموي',
        'date': '2026-09-17',
        'content': 'ملاحظة مهمة',
      };

      final note = AdminStudentNote.fromJson(json);
      expect(note.id, 'note_1');
      expect(note.teacherName, 'أ. حسن الحموي');
      expect(note.date, '17/09/2026');
      expect(note.content, 'ملاحظة مهمة');

      final map = note.toJson();
      expect(map['id'], 'note_1');
      expect(map['content'], 'ملاحظة مهمة');
    });

    test('AdminStudentNote resolves teacher or admin author names', () {
      final teacherNote = AdminStudentNote.fromJson({
        'id': 'n1',
        'teacher': {'name': 'أ. حسن'},
        'content': 'ملاحظة أستاذ',
      });
      final adminNote = AdminStudentNote.fromJson({
        'id': 'n2',
        'admin': {'name': 'أ. إداري'},
        'content': 'ملاحظة إداري',
      });

      expect(teacherNote.authorName, 'أ. حسن');
      expect(adminNote.authorName, 'أ. إداري');
      expect(adminNote.toJson()['authorName'], 'أ. إداري');
    });
  });
}
