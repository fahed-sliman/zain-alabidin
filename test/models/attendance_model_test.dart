import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/models/attendance_model.dart';

void main() {
  group('attendanceKindFrom', () {
    test('maps latin and arabic status markers (A4)', () {
      expect(attendanceKindFrom('absent'), AttendanceKind.absent);
      expect(attendanceKindFrom('ABSENT'), AttendanceKind.absent);
      expect(attendanceKindFrom('غياب'), AttendanceKind.absent);
      expect(attendanceKindFrom('late'), AttendanceKind.late);
      expect(attendanceKindFrom('تأخر'), AttendanceKind.late);
      expect(attendanceKindFrom('present'), AttendanceKind.present);
    });

    test('defaults to present for unknown/empty values', () {
      expect(attendanceKindFrom(''), AttendanceKind.present);
      expect(attendanceKindFrom('حاضر'), AttendanceKind.present);
      expect(attendanceKindFrom('whatever'), AttendanceKind.present);
    });
  });

  group('AttendanceSummary.fromJson', () {
    test('parses camelCase and snake_case keys', () {
      final summary = AttendanceSummary.fromJson(<String, dynamic>{
        'attendance_days': 12,
        'absenceDays': 3,
        'lateness_days': 1,
        'attendancePercentage': 80.5,
      });

      expect(summary.attendanceDays, 12);
      expect(summary.absenceDays, 3);
      expect(summary.latenessDays, 1);
      expect(summary.attendancePercentage, 80.5);
    });

    test('defaults to zero', () {
      expect(
        AttendanceSummary.fromJson(const <String, dynamic>{}),
        const AttendanceSummary.empty(),
      );
    });
  });

  group('AttendanceRecord', () {
    test('parses a record and derives isAttended', () {
      final present = AttendanceRecord.fromJson(<String, dynamic>{
        'courseName': 'حفظ',
        'courseSchedule': 'السبت',
        'sessionDate': '2026-09-04',
        'attendanceState': 'present',
      });

      expect(present.courseName, 'حفظ');
      expect(present.courseSchedule, 'السبت');
      expect(present.sessionDate, '04/09/2026');
      expect(present.date, '04/09/2026');
      expect(present.kind, AttendanceKind.present);
      expect(present.isAttended, isTrue);

      final late = AttendanceRecord.fromJson(<String, dynamic>{
        'course_name': 'n',
        'attendance_state': 'late',
      });
      expect(late.kind, AttendanceKind.late);
      expect(late.isAttended, isTrue);

      final absent = AttendanceRecord.fromJson(<String, dynamic>{
        'courseName': 'n',
        'state': 'غياب',
      });
      expect(absent.kind, AttendanceKind.absent);
      expect(absent.isAttended, isFalse);
    });
  });

  group('AttendancePageData.fromJson', () {
    test('parses a nested summary envelope', () {
      final page = AttendancePageData.fromJson(<String, dynamic>{
        'summary': <String, dynamic>{'attendanceDays': 5, 'absenceDays': 1},
        'records': <dynamic>[
          <String, dynamic>{'courseName': 'حفظ', 'attendanceState': 'present'},
        ],
      });

      expect(page.summary.attendanceDays, 5);
      expect(page.records.single.courseName, 'حفظ');
    });

    test('parses a flattened top-level summary', () {
      final page = AttendancePageData.fromJson(<String, dynamic>{
        'attendanceDays': 9,
        'absenceDays': 2,
        'attendances': <dynamic>[
          <String, dynamic>{'courseName': 'ت'},
        ],
      });

      expect(page.summary.attendanceDays, 9);
      expect(page.summary.absenceDays, 2);
      expect(page.records.single.courseName, 'ت');
    });

    test('accepts the items alias and defaults to empty', () {
      final page = AttendancePageData.fromJson(<String, dynamic>{
        'items': <dynamic>[
          <String, dynamic>{'courseName': 'ع'},
        ],
      });
      expect(page.records.single.courseName, 'ع');

      expect(
        AttendancePageData.fromJson(const <String, dynamic>{}),
        const AttendancePageData.empty(),
      );
    });
  });
}
