import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/course_model.dart';
import '../../models/recitation_model.dart';

enum RecitationStatus { initial, loading, success, failure }

class RecitationState extends Equatable {
  final RecitationStatus status;
  final RecitationPageData data;

  /// Course options for the filter chip, loaded from the courses endpoint.
  final List<CourseModel> courses;
  final String? selectedCourseId;
  final String? selectedDate;
  final Failure? failure;

  const RecitationState({
    this.status = RecitationStatus.initial,
    this.data = const RecitationPageData.empty(),
    this.courses = const [],
    this.selectedCourseId,
    this.selectedDate,
    this.failure,
  });

  List<RecitationRecord> get records => data.records;

  List<String> get surahNames => data.surahNames;

  String? get selectedCourseName {
    if (selectedCourseId == null) return null;
    for (final course in courses) {
      if (course.id == selectedCourseId) return course.name;
    }
    return null;
  }

  RecitationState copyWith({
    RecitationStatus? status,
    RecitationPageData? data,
    List<CourseModel>? courses,
    String? selectedCourseId,
    String? selectedDate,
    Failure? failure,
    bool clearCourse = false,
    bool clearDate = false,
  }) {
    return RecitationState(
      status: status ?? this.status,
      data: data ?? this.data,
      courses: courses ?? this.courses,
      selectedCourseId: clearCourse
          ? null
          : selectedCourseId ?? this.selectedCourseId,
      selectedDate: clearDate ? null : selectedDate ?? this.selectedDate,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    data,
    courses,
    selectedCourseId,
    selectedDate,
    failure,
  ];
}
