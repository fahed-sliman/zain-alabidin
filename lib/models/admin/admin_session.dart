import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import '../../core/utils/date_time_ext.dart';
import '../../core/utils/json_reader.dart';

/// A single session within a halaqah (Quran or scientific).
class AdminSession extends Equatable {
  final String id;
  final String halaqahId;
  final String date;
  final String startTime;
  final String endTime;
  final String notes;

  /// Quran halaqat have recitation; scientific ones don't.
  final bool hasRecitation;

  const AdminSession({
    required this.id,
    this.halaqahId = '',
    required this.date,
    this.startTime = '',
    this.endTime = '',
    this.notes = '',
    this.hasRecitation = true,
  });

  factory AdminSession.fromJson(Map<String, dynamic> json) {
    return AdminSession(
      id: jsonString(json, ['id']),
      halaqahId: jsonString(json, [
        'halaqahId',
        'halaqah_id',
        'circleId',
        'circle_id',
      ]),
      date: displayDate(
        jsonString(json, ['date', 'sessionDate', 'session_date']),
      ),
      startTime: jsonString(json, ['startTime', 'start_time']),
      endTime: jsonString(json, ['endTime', 'end_time']),
      notes: jsonString(json, ['notes', 'description']),
      hasRecitation: jsonBool(json, [
        'hasRecitation',
        'has_recitation',
      ], fallback: true),
    );
  }

  bool get hasId => id.trim().isNotEmpty;

  /// The most recent session by date, then start time, then id.
  ///
  /// Used to resolve a session id internally when the notes screen is opened
  /// from a circle context without a visible session selector.
  static AdminSession? latest(Iterable<AdminSession> sessions) {
    AdminSession? newest;
    for (final session in sessions) {
      if (newest == null || _comesAfter(session, newest)) {
        newest = session;
      }
    }
    return newest;
  }

  static bool _comesAfter(AdminSession candidate, AdminSession current) {
    final candidateDate = _parseDate(candidate.date);
    final currentDate = _parseDate(current.date);
    if (candidateDate != null && currentDate != null) {
      final difference = candidateDate.compareTo(currentDate);
      if (difference != 0) return difference > 0;
    } else if (candidateDate != null) {
      return true;
    } else if (currentDate != null) {
      return false;
    }

    final timeComparison = candidate.startTime.compareTo(current.startTime);
    if (timeComparison != 0) return timeComparison > 0;
    return candidate.id.compareTo(current.id) > 0;
  }

  static DateTime? _parseDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    return DateTime.tryParse(value) ?? DateFormat('d/M/yyyy').tryParse(value);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'halaqahId': halaqahId,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'notes': notes,
      'hasRecitation': hasRecitation,
    };
  }

  @override
  List<Object?> get props => [
    id,
    halaqahId,
    date,
    startTime,
    endTime,
    notes,
    hasRecitation,
  ];
}
