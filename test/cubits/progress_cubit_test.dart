import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/progress/progress_cubit.dart';
import 'package:my_masjid/cubits/progress/progress_state.dart';
import 'package:my_masjid/models/surah_progress.dart';

import '../support/fakes.dart';

void main() {
  group('ProgressCubit.fetchSurahProgress', () {
    test('an empty payload stays empty (A7)', () async {
      final repository = FakeProgressRepository(surahs: const []);
      final cubit = ProgressCubit(progressRepository: repository);
      addTearDown(cubit.close);

      final statuses = <ProgressStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

      await cubit.fetchSurahProgress();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(
        statuses,
        containsAllInOrder(<ProgressStatus>[
          ProgressStatus.loading,
          ProgressStatus.success,
        ]),
      );
      expect(cubit.state.surahs, isEmpty);
    });

    test(
      'a non-empty payload is merged over the full 114 surah list',
      () async {
        final repository = FakeProgressRepository(
          surahs: const [
            SurahProgress(
              name: 'Al-Baqarah',
              totalAyahs: 286,
              recitedAyahsCount: 100,
            ),
          ],
        );
        final cubit = ProgressCubit(progressRepository: repository);
        addTearDown(cubit.close);

        await cubit.fetchSurahProgress();

        expect(cubit.state.surahs.length, 114);
        expect(cubit.state.surahs[1].arabicName, 'البقرة');
        expect(cubit.state.surahs[1].recitedAyahsCount, 100);
        expect(cubit.state.surahs.first.arabicName, 'الفاتحة');
        expect(cubit.state.surahs.first.recitedAyahsCount, 0);
      },
    );

    test('maps failures', () async {
      final repository = FakeProgressRepository(error: appError('فشل'));
      final cubit = ProgressCubit(progressRepository: repository);
      addTearDown(cubit.close);

      await cubit.fetchSurahProgress();

      expect(cubit.state.status, ProgressStatus.failure);
      expect(cubit.state.failure?.message, 'فشل');
    });
  });
}
