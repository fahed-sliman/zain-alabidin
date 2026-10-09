import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/course_model.dart';

enum CoursesStatus { initial, loading, success, failure }

enum CourseTab { quran, scientific }

class CoursesState extends Equatable {
  final CoursesStatus status;
  final CourseTab selectedTab;
  final List<CourseModel> allCourses;
  final Failure? failure;

  const CoursesState({
    this.status = CoursesStatus.initial,
    this.selectedTab = CourseTab.quran,
    this.allCourses = const [],
    this.failure,
  });

  List<CourseModel> get filteredCourses => selectedTab == CourseTab.quran
      ? allCourses.where((c) => c.isQuranCourse).toList()
      : allCourses.where((c) => !c.isQuranCourse).toList();

  CoursesState copyWith({
    CoursesStatus? status,
    CourseTab? selectedTab,
    List<CourseModel>? allCourses,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return CoursesState(
      status: status ?? this.status,
      selectedTab: selectedTab ?? this.selectedTab,
      allCourses: allCourses ?? this.allCourses,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, selectedTab, allCourses, failure];
}
