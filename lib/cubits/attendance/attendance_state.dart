import 'package:equatable/equatable.dart';

import '../../models/attendance_model.dart';

enum AttendanceStatus { initial, loading, success, failure }

class AttendanceState extends Equatable {
  final AttendanceStatus status;
  final AttendancePageData? data;
  final String? selectedSession;
  final AttendanceKind? selectedKind;
  final String? errorMessage;

  const AttendanceState({
    this.status = AttendanceStatus.initial,
    this.data,
    this.selectedSession,
    this.selectedKind,
    this.errorMessage,
  });

  /// Distinct session names available in the loaded data, for the filter chips.
  List<String> get sessions {
    final all = data?.records ?? const <AttendanceRecord>[];
    final names = <String>[];
    for (final record in all) {
      if (!names.contains(record.sessionName)) {
        names.add(record.sessionName);
      }
    }
    return names;
  }

  List<AttendanceRecord> get filteredRecords {
    final all = data?.records ?? const <AttendanceRecord>[];
    return all
        .where(
          (record) =>
              (selectedSession == null || record.sessionName == selectedSession) &&
              (selectedKind == null || record.kind == selectedKind),
        )
        .toList();
  }

  AttendanceState copyWith({
    AttendanceStatus? status,
    AttendancePageData? data,
    String? errorMessage,
  }) {
    return AttendanceState(
      status: status ?? this.status,
      data: data ?? this.data,
      selectedSession: selectedSession,
      selectedKind: selectedKind,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    data,
    selectedSession,
    selectedKind,
    errorMessage,
  ];
}
