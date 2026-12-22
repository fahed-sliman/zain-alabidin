import 'package:equatable/equatable.dart';

import '../core/utils/date_time_ext.dart';
import '../core/utils/json_reader.dart';

/// `attendanceState` values (assumption A4).
enum AttendanceKind { present, absent, late }

AttendanceKind attendanceKindFrom(String raw) {
  final normalized = raw.trim().toLowerCase();
  if (normalized.contains('absent') || normalized.contains('غياب')) {
    return AttendanceKind.absent;
  }
  if (normalized.contains('late') || normalized.contains('تأخر')) {
    return AttendanceKind.late;
  }
  return AttendanceKind.present;
}

class AttendanceSummary extends Equatable {
  final int attendanceDays;
  final int absenceDays;
  final int latenessDays;
  final double attendancePercentage;

  const AttendanceSummary({
    this.attendanceDays = 0,
    this.absenceDays = 0,
    this.latenessDays = 0,
    this.attendancePercentage = 0,
  });

  const AttendanceSummary.empty()
    : attendanceDays = 0,
      absenceDays = 0,
      latenessDays = 0,
      attendancePercentage = 0;

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      attendanceDays: jsonInt(json, ['attendanceDays', 'attendance_days']),
      absenceDays: jsonInt(json, ['absenceDays', 'absence_days']),
      latenessDays: jsonInt(json, ['latenessDays', 'lateness_days']),
      attendancePercentage: jsonDouble(json, [
        'attendancePercentage',
        'attendance_percentage',
      ]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'attendanceDays': attendanceDays,
      'absenceDays': absenceDays,
      'latenessDays': latenessDays,
      'attendancePercentage': attendancePercentage,
    };
  }

  @override
  List<Object?> get props => [
    attendanceDays,
    absenceDays,
    latenessDays,
    attendancePercentage,
  ];
}

/// `{courseName, courseSchedule, sessionDate, status}`.
///
/// The canonical backend field is `status`; `attendanceState`/`state` are
/// retained as tolerant aliases for older payloads.
class AttendanceRecord extends Equatable {
  final String courseName;
  final String courseSchedule;
  final String sessionDate;
  final AttendanceKind kind;

  const AttendanceRecord({
    required this.courseName,
    this.courseSchedule = '',
    this.sessionDate = '',
    this.kind = AttendanceKind.present,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      courseName: jsonString(json, ['courseName', 'course_name']),
      courseSchedule: jsonString(json, [
        'courseSchedule',
        'course_schedule',
        'schedule',
      ]),
      sessionDate: displayDate(
        jsonString(json, ['sessionDate', 'session_date', 'date']),
      ),
      kind: attendanceKindFrom(
        jsonString(json, [
          'status',
          'attendanceState',
          'attendance_state',
          'state',
        ]),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courseName': courseName,
      'courseSchedule': courseSchedule,
      'sessionDate': sessionDate,
      'status': kind.name,
    };
  }

  /// A late session still counts as attended.
  bool get isAttended =>
      kind == AttendanceKind.present || kind == AttendanceKind.late;

  String get date => sessionDate;

  @override
  List<Object?> get props => [courseName, courseSchedule, sessionDate, kind];
}

class AttendancePageData extends Equatable {
  final AttendanceSummary summary;
  final List<AttendanceRecord> records;

  const AttendancePageData({
    this.summary = const AttendanceSummary.empty(),
    this.records = const [],
  });

  const AttendancePageData.empty()
    : summary = const AttendanceSummary.empty(),
      records = const [];

  factory AttendancePageData.fromJson(Map<String, dynamic> json) {
    // Summary may arrive nested under `summary` or flattened at top level.
    final summaryJson = json.containsKey('summary')
        ? jsonObject(json, ['summary'])
        : json;

    return AttendancePageData(
      summary: AttendanceSummary.fromJson(summaryJson),
      records: jsonList(json, [
        'records',
        'attendances',
        'items',
      ]).map(AttendanceRecord.fromJson).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary.toJson(),
      'records': records.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [summary, records];
}
