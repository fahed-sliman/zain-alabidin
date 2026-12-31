import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/attendance_repository.dart';
import '../../data/repositories/courses_repository.dart';
import '../../models/attendance_model.dart';
import 'attendance_state.dart';

class AttendanceCubit extends Cubit<AttendanceState> {
  final AttendanceRepository _attendanceRepository;
  final CoursesRepository _coursesRepository;

  AttendanceCubit({
    required AttendanceRepository attendanceRepository,
    required CoursesRepository coursesRepository,
  }) : _attendanceRepository = attendanceRepository,
       _coursesRepository = coursesRepository,
       super(const AttendanceState());

  /// Loads the course filter options once, then the attendance page.
  Future<void> initialize() async {
    emit(state.copyWith(status: AttendanceStatus.loading));

    try {
      var courses = state.courses;
      if (courses.isEmpty) {
        courses = await _coursesRepository.fetchCourses();
        if (isClosed) return;
      }
      final data = await _attendanceRepository.fetchAttendance(
        courseId: state.selectedCourseId,
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          status: AttendanceStatus.success,
          courses: courses,
          data: data,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AttendanceStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AttendanceStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  Future<void> fetchAttendance() => initialize();

  /// `null` = "الكل" → `courseId` is omitted from the request (D8/A5).
  Future<void> filterByCourse(String? courseId) async {
    emit(
      state.copyWith(selectedCourseId: courseId, clearCourse: courseId == null),
    );
    await initialize();
  }

  /// Client-side status filter.
  void filterByKind(AttendanceKind? kind) {
    emit(state.copyWith(selectedKind: kind, clearKind: kind == null));
  }
}
