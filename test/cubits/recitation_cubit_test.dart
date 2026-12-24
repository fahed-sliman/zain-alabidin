import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/recitation/recitation_cubit.dart';
import 'package:my_masjid/cubits/recitation/recitation_state.dart';
import 'package:my_masjid/models/course_model.dart';
import 'package:my_masjid/models/recitation_model.dart';

import '../support/fakes.dart';

const courses = <CourseModel>[
  CourseModel(id: '7', name: 'دورة القرآن الكريم'),
  CourseModel(id: '9', name: 'دورة التجويد'),
];
const baqarah = RecitationRecord(
  surahName: 'البقرة',
  fromAyah: 1,
  toAyah: 5,
  ayahsCount: 5,
  grade: 0,
);
const yaasin = RecitationRecord(
  surahName: 'يس',
  fromAyah: 1,
  toAyah: 3,
  ayahsCount: 3,
  grade: 0,
);
const durablePage = RecitationPageData(records: [baqarah, yaasin]);

void main() {
  group('RecitationCubit.fetchRecitationData', () {
    test('loads courses once, then fetches the recitation page', () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final courseRepository = FakeCoursesRepository(courses: courses);
      final cubit = RecitationCubit(
        recitationRepository: repository,
        coursesRepository: courseRepository,
      );
      addTearDown(cubit.close);

      final statuses = <RecitationStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

      await cubit.fetchRecitationData();
      await cubit.fetchRecitationData();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(
        statuses,
        containsAllInOrder(<RecitationStatus>[
          RecitationStatus.loading,
          RecitationStatus.success,
        ]),
      );
      expect(cubit.state.courses, courses);
      expect(cubit.state.data.records.length, 2);
      expect(courseRepository.calls, 1);
      expect(repository.requestedDates, <String?>[null, null]);
      expect(repository.requestedCourseIds, <String?>[null, null]);
    });

    test('maps failures', () async {
      final repository = FakeRecitationRepository(error: appError('فشل'));
      final cubit = RecitationCubit(
        recitationRepository: repository,
        coursesRepository: FakeCoursesRepository(),
      );
      addTearDown(cubit.close);

      await cubit.fetchRecitationData();

      expect(cubit.state.status, RecitationStatus.failure);
      expect(cubit.state.failure?.message, 'فشل');
    });
  });

  group('RecitationCubit.filterByCourse', () {
    test('refetches with courseId and clears any active date filter', () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final cubit = RecitationCubit(
        recitationRepository: repository,
        coursesRepository: FakeCoursesRepository(courses: courses),
      );
      addTearDown(cubit.close);
      await cubit.fetchRecitationData();

      await cubit.filterByDate('2026-09-04');
      await cubit.filterByCourse('7');

      expect(cubit.state.selectedCourseId, '7');
      expect(cubit.state.selectedCourseName, 'دورة القرآن الكريم');
      expect(cubit.state.selectedDate, isNull);
      expect(repository.requestedDates.last, isNull);
      expect(repository.requestedCourseIds.last, '7');
    });

    test('passing null clears the course filter and refetches all records',
        () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final cubit = RecitationCubit(
        recitationRepository: repository,
        coursesRepository: FakeCoursesRepository(courses: courses),
      );
      addTearDown(cubit.close);
      await cubit.fetchRecitationData();

      await cubit.filterByCourse('7');
      await cubit.filterByCourse(null);

      expect(cubit.state.selectedCourseId, isNull);
      expect(cubit.state.records.length, 2);
      expect(repository.requestedCourseIds.last, isNull);
    });
  });

  group('RecitationCubit.filterByDate', () {
    test('refetches with the new date and clears any course filter', () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final cubit = RecitationCubit(
        recitationRepository: repository,
        coursesRepository: FakeCoursesRepository(courses: courses),
      );
      addTearDown(cubit.close);
      await cubit.fetchRecitationData();
      await cubit.filterByCourse('7');

      await cubit.filterByDate('2026-09-04');

      expect(cubit.state.selectedDate, '2026-09-04');
      expect(cubit.state.selectedCourseId, isNull);
      expect(repository.requestedDates.last, '2026-09-04');
      expect(repository.requestedCourseIds.last, isNull);
    });

    test('passing null clears the date and refetches', () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final cubit = RecitationCubit(
        recitationRepository: repository,
        coursesRepository: FakeCoursesRepository(),
      );
      addTearDown(cubit.close);
      await cubit.filterByDate('2026-09-04');

      await cubit.filterByDate(null);

      expect(cubit.state.selectedDate, isNull);
      expect(repository.requestedDates, <String?>['2026-09-04', null]);
    });
  });
}
