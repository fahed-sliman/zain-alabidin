import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/recitation_repository.dart';
import 'recitation_state.dart';

class RecitationCubit extends Cubit<RecitationState> {
  final RecitationRepository _recitationRepository;

  RecitationCubit({required RecitationRepository recitationRepository})
    : _recitationRepository = recitationRepository,
      super(const RecitationState());

  Future<void> fetchRecitationData() async {
    emit(state.copyWith(status: RecitationStatus.loading));

    try {
      final data = await _recitationRepository.fetchPage(
        date: state.selectedDate,
      );
      emit(state.copyWith(status: RecitationStatus.success, data: data));
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: RecitationStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: RecitationStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  /// Name filter only — no request, the list is filtered locally (D14).
  void filterByName(String? surahName) {
    emit(
      state.copyWith(selectedCourse: surahName, clearCourse: surahName == null),
    );
  }

  /// The only server-side filter: re-fetches `?date=`.
  Future<void> filterByDate(String? date) async {
    emit(state.copyWith(selectedDate: date, clearDate: date == null));
    await fetchRecitationData();
  }
}
