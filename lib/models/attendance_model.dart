import 'package:equatable/equatable.dart';

enum AttendanceKind { present, absent, late }

class AttendanceSummary extends Equatable {
  final int attendanceRate;
  final int totalSessions;
  final int lateSessions;
  final int absentSessions;

  const AttendanceSummary({
    required this.attendanceRate,
    required this.totalSessions,
    required this.lateSessions,
    required this.absentSessions,
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      attendanceRate: json['attendance_rate'] as int? ?? 0,
      totalSessions: json['total_sessions'] as int? ?? 0,
      lateSessions: json['late_sessions'] as int? ?? 0,
      absentSessions: json['absent_sessions'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'attendance_rate': attendanceRate,
      'total_sessions': totalSessions,
      'late_sessions': lateSessions,
      'absent_sessions': absentSessions,
    };
  }

  @override
  List<Object?> get props => [
    attendanceRate,
    totalSessions,
    lateSessions,
    absentSessions,
  ];
}

class AttendanceRecord extends Equatable {
  final String id;
  final String sessionName;
  final String date;
  final AttendanceKind kind;
  final String description;

  const AttendanceRecord({
    required this.id,
    required this.sessionName,
    required this.date,
    required this.kind,
    this.description = '',
  });

  /// A late session was still attended, so the log shows it as present.
  bool get isAttended =>
      kind == AttendanceKind.present || kind == AttendanceKind.late;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as String? ?? '',
      sessionName: json['session_name'] as String? ?? '',
      date: json['date'] as String? ?? '',
      kind: AttendanceKind.values.firstWhere(
        (kind) => kind.name == json['kind'],
        orElse: () => AttendanceKind.present,
      ),
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_name': sessionName,
      'date': date,
      'kind': kind.name,
      'description': description,
    };
  }

  @override
  List<Object?> get props => [id, sessionName, date, kind, description];
}

class AttendancePageData extends Equatable {
  final AttendanceSummary summary;
  final List<AttendanceRecord> records;

  const AttendancePageData({
    required this.summary,
    required this.records,
  });

  factory AttendancePageData.fromJson(Map<String, dynamic> json) {
    return AttendancePageData(
      summary: AttendanceSummary.fromJson(
        json['summary'] as Map<String, dynamic>? ?? {},
      ),
      records: (json['records'] as List<dynamic>? ?? [])
          .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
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
