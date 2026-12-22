import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/recitation/recitation_cubit.dart';
import 'package:my_masjid/cubits/recitation/recitation_state.dart';
import 'package:my_masjid/models/recitation_model.dart';

import '../support/fakes.dart';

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
    test('loading -> success and forwards the selected date', () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final cubit = RecitationCubit(recitationRepository: repository);
      addTearDown(cubit.close);

      final statuses = <RecitationStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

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
      expect(cubit.state.data.records.length, 2);
      expect(repository.requestedDates, <String?>[null]);
    });

    test('maps failures', () async {
      final repository = FakeRecitationRepository(error: appError('فشل'));
      final cubit = RecitationCubit(recitationRepository: repository);
      addTearDown(cubit.close);

      await cubit.fetchRecitationData();

      expect(cubit.state.status, RecitationStatus.failure);
      expect(cubit.state.failure?.message, 'فشل');
    });
  });

  group('RecitationCubit.filterByName', () {
    test('filters locally without refetching (D14)', () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final cubit = RecitationCubit(recitationRepository: repository);
      addTearDown(cubit.close);
      await cubit.fetchRecitationData();
      final callsAfterFetch = repository.calls;

      cubit.filterByName('يس');

      expect(cubit.state.selectedCourse, 'يس');
      expect(cubit.state.records.single.surahName, 'يس');
      expect(repository.calls, callsAfterFetch);
    });

    test('passing null clears the filter and restores all records', () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final cubit = RecitationCubit(recitationRepository: repository);
      addTearDown(cubit.close);
      await cubit.fetchRecitationData();

      cubit.filterByName('يس');
      cubit.filterByName(null);

      expect(cubit.state.selectedCourse, isNull);
      expect(cubit.state.records.length, 2);
    });
  });

  group('RecitationCubit.filterByDate', () {
    test('refetches with the new date and stores it', () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final cubit = RecitationCubit(recitationRepository: repository);
      addTearDown(cubit.close);
      await cubit.fetchRecitationData();

      await cubit.filterByDate('2026-09-04');

      expect(cubit.state.selectedDate, '2026-09-04');
      expect(repository.requestedDates, <String?>[null, '2026-09-04']);
    });

    test('passing null clears the date and refetches', () async {
      final repository = FakeRecitationRepository(page: durablePage);
      final cubit = RecitationCubit(recitationRepository: repository);
      addTearDown(cubit.close);
      await cubit.filterByDate('2026-09-04');

      await cubit.filterByDate(null);

      expect(cubit.state.selectedDate, isNull);
      expect(repository.requestedDates, <String?>['2026-09-04', null]);
    });
  });
}
