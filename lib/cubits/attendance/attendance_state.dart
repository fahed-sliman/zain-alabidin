import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/attendance_model.dart';
import '../../models/course_model.dart';

enum AttendanceStatus { initial, loading, success, failure }

class AttendanceState extends Equatable {
  final AttendanceStatus status;
  final AttendancePageData data;

  /// Course options for the filter chip (D8) — loaded from the courses
  /// endpoints, not from the attendance payload.
  final List<CourseModel> courses;
  final String? selectedCourseId;
  final AttendanceKind? selectedKind;
  final Failure? failure;

  const AttendanceState({
    this.status = AttendanceStatus.initial,
    this.data = const AttendancePageData.empty(),
    this.courses = const [],
    this.selectedCourseId,
    this.selectedKind,
    this.failure,
  });

  /// Status is the only client-side filter; course re-queries the server.
  List<AttendanceRecord> get filteredRecords {
    if (selectedKind == null) return data.records;
    return data.records.where((record) => record.kind == selectedKind).toList();
  }

  List<CourseModel> get availableCourses {
    final enrolled = courses.where((course) => course.isEnrolled).toList();
    return enrolled.isNotEmpty ? enrolled : const <CourseModel>[];
  }

  List<AttendanceKind> get availableKinds {
    final kinds = <AttendanceKind>{};
    for (final r in data.records) {
      kinds.add(r.kind);
    }
    const order = [AttendanceKind.present, AttendanceKind.absent, AttendanceKind.late];
    return [for (final k in order) if (kinds.contains(k)) k];
  }

  String? get selectedCourseName {
    if (selectedCourseId == null) return null;
    for (final course in courses) {
      if (course.id == selectedCourseId) return course.name;
    }
    return null;
  }

  AttendanceState copyWith({
    AttendanceStatus? status,
    AttendancePageData? data,
    List<CourseModel>? courses,
    String? selectedCourseId,
    AttendanceKind? selectedKind,
    Failure? failure,
    bool clearCourse = false,
    bool clearKind = false,
  }) {
    return AttendanceState(
      status: status ?? this.status,
      data: data ?? this.data,
      courses: courses ?? this.courses,
      selectedCourseId: clearCourse
          ? null
          : selectedCourseId ?? this.selectedCourseId,
      selectedKind: clearKind ? null : selectedKind ?? this.selectedKind,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    data,
    courses,
    selectedCourseId,
    selectedKind,
    failure,
  ];
}
