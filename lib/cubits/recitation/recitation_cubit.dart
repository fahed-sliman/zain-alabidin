import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/courses_repository.dart';
import '../../data/repositories/recitation_repository.dart';
import 'recitation_state.dart';

class RecitationCubit extends Cubit<RecitationState> {
  final RecitationRepository _recitationRepository;
  final CoursesRepository _coursesRepository;

  RecitationCubit({
    required RecitationRepository recitationRepository,
    required CoursesRepository coursesRepository,
  }) : _recitationRepository = recitationRepository,
       _coursesRepository = coursesRepository,
       super(const RecitationState());

  Future<void> fetchRecitationData() async {
    emit(state.copyWith(status: RecitationStatus.loading));

    try {
      var courses = state.courses;
      if (courses.isEmpty) {
        courses = await _coursesRepository.fetchCourses();
        if (isClosed) return;
      }
      final data = await _recitationRepository.fetchPage(
        date: state.selectedDate,
        courseId: state.selectedCourseId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RecitationStatus.success,
          courses: courses,
          data: data,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RecitationStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RecitationStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  /// Server-side course filter. Clears the date because the backend rejects
  /// `date` and `courseId` together.
  Future<void> filterByCourse(String? courseId) async {
    emit(
      state.copyWith(
        selectedDate: null,
        clearDate: true,
        selectedCourseId: courseId,
        clearCourse: courseId == null,
      ),
    );
    await fetchRecitationData();
  }

  /// Server-side date filter. Clears the course selection (mutually exclusive).
  Future<void> filterByDate(String? date) async {
    emit(
      state.copyWith(
        selectedCourseId: null,
        clearCourse: true,
        selectedDate: date,
        clearDate: date == null,
      ),
    );
    await fetchRecitationData();
  }
}
