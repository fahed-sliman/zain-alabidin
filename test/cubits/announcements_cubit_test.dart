import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/announcements/announcements_cubit.dart';
import 'package:my_masjid/cubits/announcements/announcements_state.dart';
import 'package:my_masjid/models/announcement_model.dart';

import '../support/fakes.dart';

const general = AnnouncementModel(
  id: 'a1',
  title: 'عام',
  content: 'محتوى عام',
  category: 'عام',
  isPinned: true,
);
const exams = AnnouncementModel(
  id: 'a2',
  title: 'اختبار',
  content: 'محتوى',
  category: 'اختبارات',
);
const secondExam = AnnouncementModel(
  id: 'a3',
  title: 'اختبار ثانٍ',
  content: 'محتوى',
  category: 'اختبارات',
);
const noCategory = AnnouncementModel(
  id: 'a4',
  title: 'بدون تصنيف',
  content: 'محتوى',
);

void main() {
  group('AnnouncementsCubit.fetchAnnouncements', () {
    test('loading -> success with the fetched list', () async {
      final repository = FakeAnnouncementsRepository(
        announcements: const [general, exams, secondExam, noCategory],
      );
      final cubit = AnnouncementsCubit(announcementsRepository: repository);
      addTearDown(cubit.close);

      final statuses = <AnnouncementsStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

      await cubit.fetchAnnouncements();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(
        statuses,
        containsAllInOrder(<AnnouncementsStatus>[
          AnnouncementsStatus.loading,
          AnnouncementsStatus.success,
        ]),
      );
      expect(cubit.state.announcements.length, 4);
      expect(repository.calls, 1);
    });

    test('maps failures', () async {
      final repository = FakeAnnouncementsRepository(error: appError('فشل'));
      final cubit = AnnouncementsCubit(announcementsRepository: repository);
      addTearDown(cubit.close);

      await cubit.fetchAnnouncements();

      expect(cubit.state.status, AnnouncementsStatus.failure);
      expect(cubit.state.failure?.message, 'فشل');
    });
  });

  group('AnnouncementsState derived lists', () {
    late AnnouncementsCubit cubit;

    setUp(() async {
      cubit = AnnouncementsCubit(
        announcementsRepository: FakeAnnouncementsRepository(
          announcements: const [general, exams, secondExam, noCategory],
        ),
      );
      await cubit.fetchAnnouncements();
    });

    tearDown(() => cubit.close());

    test('splits pinned from the rest', () {
      expect(cubit.state.pinnedAnnouncements.map((a) => a.id), <String>['a1']);
      expect(cubit.state.restAnnouncements.map((a) => a.id), <String>[
        'a2',
        'a3',
        'a4',
      ]);
    });

    test('collects distinct non-empty categories in order', () {
      expect(cubit.state.categories, <String>['عام', 'اختبارات']);
    });

    test('filterByCategory narrows the list and ignores unknown values', () {
      cubit.filterByCategory('اختبارات');
      expect(cubit.state.filteredAnnouncements.map((a) => a.id), <String>[
        'a2',
        'a3',
      ]);

      cubit.filterByCategory('غير موجود');
      expect(cubit.state.filteredAnnouncements, isEmpty);
    });

    test('no category means everything is shown', () {
      expect(cubit.state.filteredAnnouncements.length, 4);
    });
  });
}
