import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/attendance/attendance_cubit.dart';
import 'package:my_masjid/cubits/attendance/attendance_state.dart';
import 'package:my_masjid/models/attendance_model.dart';
import 'package:my_masjid/models/course_model.dart';

import '../support/fakes.dart';

const present = AttendanceRecord(
  courseName: 'حفظ',
  kind: AttendanceKind.present,
);
const late = AttendanceRecord(courseName: 'تجويد', kind: AttendanceKind.late);
const absent = AttendanceRecord(
  courseName: 'فيزياء',
  kind: AttendanceKind.absent,
);
const page = AttendancePageData(records: [present, late, absent]);
const courseA = CourseModel(id: 'c1', name: 'حفظ');
const courseB = CourseModel(id: 'c2', name: 'تجويد');

void main() {
  group('AttendanceCubit.initialize', () {
    test('loads filter courses once and the attendance page', () async {
      final attendanceRepository = FakeAttendanceRepository(page: page);
      final coursesRepository = FakeCoursesRepository(
        courses: const [courseA, courseB],
      );
      final cubit = AttendanceCubit(
        attendanceRepository: attendanceRepository,
        coursesRepository: coursesRepository,
      );
      addTearDown(cubit.close);

      final statuses = <AttendanceStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(
        statuses,
        containsAllInOrder(<AttendanceStatus>[
          AttendanceStatus.loading,
          AttendanceStatus.success,
        ]),
      );
      expect(cubit.state.courses.length, 2);
      expect(coursesRepository.calls, 1);
      expect(attendanceRepository.requestedCourseIds, <String?>[null]);
    });

    test('reuses cached courses on subsequent loads', () async {
      final attendanceRepository = FakeAttendanceRepository(page: page);
      final coursesRepository = FakeCoursesRepository(courses: const [courseA]);
      final cubit = AttendanceCubit(
        attendanceRepository: attendanceRepository,
        coursesRepository: coursesRepository,
      );
      addTearDown(cubit.close);

      await cubit.initialize();
      await cubit.initialize();

      expect(coursesRepository.calls, 1);
      expect(attendanceRepository.calls, 2);
    });

    test('maps failures', () async {
      final cubit = AttendanceCubit(
        attendanceRepository: FakeAttendanceRepository(error: appError('فشل')),
        coursesRepository: FakeCoursesRepository(),
      );
      addTearDown(cubit.close);

      await cubit.initialize();

      expect(cubit.state.status, AttendanceStatus.failure);
      expect(cubit.state.failure?.message, 'فشل');
    });
  });

  group('filters', () {
    late AttendanceCubit cubit;
    late FakeAttendanceRepository attendanceRepository;

    setUp(() async {
      attendanceRepository = FakeAttendanceRepository(page: page);
      cubit = AttendanceCubit(
        attendanceRepository: attendanceRepository,
        coursesRepository: FakeCoursesRepository(
          courses: const [courseA, courseB],
        ),
      );
      await cubit.initialize();
    });

    tearDown(() => cubit.close());

    test('filterByCourse re-queries the server with the id (D8)', () async {
      await cubit.filterByCourse('c1');

      expect(cubit.state.selectedCourseId, 'c1');
      expect(cubit.state.selectedCourseName, 'حفظ');
      expect(attendanceRepository.requestedCourseIds.last, 'c1');
    });

    test('clearing the course sends no courseId', () async {
      await cubit.filterByCourse('c1');
      await cubit.filterByCourse(null);

      expect(cubit.state.selectedCourseId, isNull);
      expect(attendanceRepository.requestedCourseIds.last, isNull);
    });

    test('filterByKind narrows locally and can be cleared', () {
      cubit.filterByKind(AttendanceKind.absent);
      expect(cubit.state.filteredRecords.single.courseName, 'فيزياء');

      cubit.filterByKind(null);
      expect(cubit.state.filteredRecords.length, 3);
    });
  });
}
