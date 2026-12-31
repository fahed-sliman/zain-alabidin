import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../core/utils/surah_names.dart';
import '../../data/repositories/progress_repository.dart';
import '../../models/surah_progress.dart';
import 'progress_state.dart';

class ProgressCubit extends Cubit<ProgressState> {
  final ProgressRepository _progressRepository;

  ProgressCubit({required ProgressRepository progressRepository})
    : _progressRepository = progressRepository,
      super(const ProgressState());

  Future<void> fetchSurahProgress() async {
    emit(state.copyWith(status: ProgressStatus.loading));

    try {
      final items = await _progressRepository.fetchSurahProgress();
      if (isClosed) return;

      // A7: an empty payload is an empty state; otherwise the returned items
      // are merged over the local 114-surah list (API wins).
      final merged = items.isEmpty ? const <SurahProgress>[] : _merge(items);

      emit(state.copyWith(status: ProgressStatus.success, surahs: merged));
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ProgressStatus.failure, failure: error.failure),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProgressStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  List<SurahProgress> _merge(List<SurahProgress> items) {
    final byArabic = <String, SurahProgress>{};
    for (final item in items) {
      byArabic[item.arabicName] = item;
    }

    return List.generate(SurahNames.arabic.length, (index) {
      final arabic = SurahNames.at(index);
      return byArabic[arabic] ?? SurahProgress(name: arabic);
    });
  }
}
