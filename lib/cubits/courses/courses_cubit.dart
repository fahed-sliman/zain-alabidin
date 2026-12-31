import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/courses_repository.dart';
import 'courses_state.dart';

class CoursesCubit extends Cubit<CoursesState> {
  static const int pageSize = 50;

  final CoursesRepository _coursesRepository;

  CoursesCubit({required CoursesRepository coursesRepository})
    : _coursesRepository = coursesRepository,
      super(const CoursesState());

  Future<void> fetchCourses() async {
    emit(
      state.copyWith(
        status: CoursesStatus.loading,
        clearFailure: true,
        isLoadingMore: false,
      ),
    );

    try {
      final courses = await _coursesRepository.fetchCourses(
        page: 1,
        limit: pageSize,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CoursesStatus.success,
          allCourses: courses,
          page: 1,
          hasMore: courses.length >= pageSize,
          clearFailure: true,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(status: CoursesStatus.failure, failure: error.failure),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CoursesStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != CoursesStatus.success) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.page + 1;
      final courses = await _coursesRepository.fetchCourses(
        page: nextPage,
        limit: pageSize,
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

  void changeTab(CourseTab tab) {
    emit(state.copyWith(selectedTab: tab));
  }
}
