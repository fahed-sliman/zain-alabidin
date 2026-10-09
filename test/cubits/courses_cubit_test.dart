import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/courses/courses_cubit.dart';
import 'package:my_masjid/cubits/courses/courses_state.dart';
import 'package:my_masjid/models/course_model.dart';

import '../support/fakes.dart';

const quranCourse = CourseModel(id: 'q1', name: 'حفظ', type: 'quran');
const arabicQuranCourse = CourseModel(id: 'q2', name: 'تجويد', type: 'قرآن');
const scientificCourse = CourseModel(id: 's1', name: 'فيزياء', type: 'physics');
const untypedCourse = CourseModel(id: 'u1', name: 'عام');

void main() {
  group('CoursesCubit.fetchCourses', () {
    test('loading -> success and keeps all courses', () async {
      final repository = FakeCoursesRepository(
        courses: const [
          quranCourse,
          arabicQuranCourse,
          scientificCourse,
          untypedCourse,
        ],
      );
      final cubit = CoursesCubit(coursesRepository: repository);
      addTearDown(cubit.close);

      final statuses = <CoursesStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

      await cubit.fetchCourses();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(
        statuses,
        containsAllInOrder(<CoursesStatus>[
          CoursesStatus.loading,
          CoursesStatus.success,
        ]),
      );
      expect(cubit.state.status, CoursesStatus.success);
      expect(cubit.state.allCourses.length, 4);
      expect(repository.calls, 1);
    });

    test('maps failures', () async {
      final repository = FakeCoursesRepository(error: appError('فشل'));
      final cubit = CoursesCubit(coursesRepository: repository);
      addTearDown(cubit.close);

      await cubit.fetchCourses();

      expect(cubit.state.status, CoursesStatus.failure);
      expect(cubit.state.failure?.message, 'فشل');
    });
  });

  group('tab filtering by isQuranCourse', () {
    late CoursesCubit cubit;

    setUp(() async {
      cubit = CoursesCubit(
        coursesRepository: FakeCoursesRepository(
          courses: const [
            quranCourse,
            arabicQuranCourse,
            scientificCourse,
            untypedCourse,
          ],
        ),
      );
      await cubit.fetchCourses();
    });

    tearDown(() => cubit.close());

    test('quran tab shows latin and arabic quran courses', () {
      expect(cubit.state.selectedTab, CourseTab.quran);
      expect(cubit.state.filteredCourses.map((course) => course.id), <String>[
        'q1',
        'q2',
      ]);
    });

    test('scientific tab shows everything else', () {
      cubit.changeTab(CourseTab.scientific);

      expect(cubit.state.filteredCourses.map((course) => course.id), <String>[
        's1',
        'u1',
      ]);
    });
  });
}
