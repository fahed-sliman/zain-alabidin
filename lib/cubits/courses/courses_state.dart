import 'package:equatable/equatable.dart';
import '../../models/course_details_model.dart';

enum CoursesStatus { initial, loading, success, failure }
enum CourseTab { quran, scientific }

class CoursesState extends Equatable {
  final CoursesStatus status;
  final CourseTab selectedTab;
  final List<CourseDetailsModel> allCourses;

  const CoursesState({
    this.status = CoursesStatus.initial,
    this.selectedTab = CourseTab.quran,
    this.allCourses = const [],
  });

  List<CourseDetailsModel> get filteredCourses {
    final targetCategory = selectedTab == CourseTab.quran ? 'quran' : 'scientific';
    return allCourses.where((c) => c.category == targetCategory).toList();
  }

  CoursesState copyWith({
    CoursesStatus? status,
    CourseTab? selectedTab,
    List<CourseDetailsModel>? allCourses,
  }) {
    return CoursesState(
      status: status ?? this.status,
      selectedTab: selectedTab ?? this.selectedTab,
      allCourses: allCourses ?? this.allCourses,
    );
  }

  @override
  List<Object?> get props => [status, selectedTab, allCourses];
}