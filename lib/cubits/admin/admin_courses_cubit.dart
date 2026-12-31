import 'dart:async';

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
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  const AdminCoursesState({
    this.status = AdminCoursesStatus.initial,
    this.selectedTab = AdminCourseTab.quran,
    this.allCourses = const [],
    this.query = '',
    this.failure,
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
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
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return AdminCoursesState(
      status: status ?? this.status,
      selectedTab: selectedTab ?? this.selectedTab,
      allCourses: allCourses ?? this.allCourses,
      query: query ?? this.query,
      failure: clearFailure ? null : failure ?? this.failure,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    status,
    selectedTab,
    allCourses,
    query,
    failure,
    page,
    hasMore,
    isLoadingMore,
  ];
}

class AdminCoursesCubit extends Cubit<AdminCoursesState> {
  static const int pageSize = 50;

  final AdminCoursesRepository _repository;
  Timer? _searchDebounce;

  AdminCoursesCubit({required AdminCoursesRepository repository})
      : _repository = repository,
        super(const AdminCoursesState());

  Future<void> fetchCourses() async {
    emit(
      state.copyWith(
        status: AdminCoursesStatus.loading,
        clearFailure: true,
        isLoadingMore: false,
      ),
    );

    try {
      final courses = await _repository.fetchCourses(
        page: 1,
        limit: pageSize,
        search: state.query.trim().isEmpty ? null : state.query.trim(),
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminCoursesStatus.success,
          allCourses: courses,
          page: 1,
          hasMore: courses.length >= pageSize,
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

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != AdminCoursesStatus.success) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.page + 1;
      final courses = await _repository.fetchCourses(
        page: nextPage,
        limit: pageSize,
        search: state.query.trim().isEmpty ? null : state.query.trim(),
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          allCourses: [...state.allCourses, ...courses],
          page: nextPage,
          hasMore: courses.length >= pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  void changeTab(AdminCourseTab tab) => emit(state.copyWith(selectedTab: tab));

  void search(String query) {
    emit(state.copyWith(query: query));
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (isClosed) return;
      fetchCourses();
    });
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
