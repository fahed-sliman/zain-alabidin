import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/courses_repository.dart';
import 'courses_state.dart';

class CoursesCubit extends Cubit<CoursesState> {
  final CoursesRepository _coursesRepository;

  CoursesCubit({required CoursesRepository coursesRepository})
    : _coursesRepository = coursesRepository,
      super(const CoursesState());

  Future<void> fetchCourses() async {
    emit(state.copyWith(status: CoursesStatus.loading, clearFailure: true));

    try {
      final courses = await _coursesRepository.fetchCourses();
      emit(
        state.copyWith(
          status: CoursesStatus.success,
          allCourses: courses,
          clearFailure: true,
        ),
      );
    } on AppException catch (error) {
      emit(
        state.copyWith(status: CoursesStatus.failure, failure: error.failure),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CoursesStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  void changeTab(CourseTab tab) {
    emit(state.copyWith(selectedTab: tab));
  }
}
