import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/admin/admin_courses_repository.dart';
import '../../models/admin/admin_course.dart';

enum AdminCoursesStatus { initial, loading, success, failure }

enum AdminCourseTab { quran, scientific }

class AdminCoursesState extends Equatable {
  final AdminCoursesStatus status;
  final AdminCourseTab selectedTab;
  final List<AdminCourse> allCourses;
  final String query;
  final Failure? failure;

  const AdminCoursesState({
    this.status = AdminCoursesStatus.initial,
    this.selectedTab = AdminCourseTab.quran,
    this.allCourses = const [],
    this.query = '',
    this.failure,
  });

  List<AdminCourse> get filteredCourses {
    final byType = selectedTab == AdminCourseTab.quran
        ? allCourses.where((course) => course.isQuranCourse)
        : allCourses.where((course) => !course.isQuranCourse);

    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return byType.toList();

    return byType
        .where(
          (course) =>
              course.name.toLowerCase().contains(normalized) ||
              course.teacherName.toLowerCase().contains(normalized),
        )
        .toList();
  }

  AdminCoursesState copyWith({
    AdminCoursesStatus? status,
    AdminCourseTab? selectedTab,
    List<AdminCourse>? allCourses,
    String? query,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return AdminCoursesState(
      status: status ?? this.status,
      selectedTab: selectedTab ?? this.selectedTab,
      allCourses: allCourses ?? this.allCourses,
      query: query ?? this.query,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    selectedTab,
    allCourses,
    query,
    failure,
  ];
}

class AdminCoursesCubit extends Cubit<AdminCoursesState> {
  final AdminCoursesRepository _repository;

  AdminCoursesCubit({required AdminCoursesRepository repository})
      : _repository = repository,
        super(const AdminCoursesState());

  Future<void> fetchCourses() async {
    emit(
      state.copyWith(
        status: AdminCoursesStatus.loading,
        clearFailure: true,
      ),
    );

    try {
      final courses = await _repository.fetchCourses();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminCoursesStatus.success,
          allCourses: courses,
          clearFailure: true,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminCoursesStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminCoursesStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  void changeTab(AdminCourseTab tab) => emit(state.copyWith(selectedTab: tab));

  void search(String query) => emit(state.copyWith(query: query));
}
