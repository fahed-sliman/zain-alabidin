import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/announcements_repository.dart';
import 'announcements_state.dart';

class AnnouncementsCubit extends Cubit<AnnouncementsState> {
  final AnnouncementsRepository _announcementsRepository;

  AnnouncementsCubit({required AnnouncementsRepository announcementsRepository})
    : _announcementsRepository = announcementsRepository,
      super(const AnnouncementsState());

  Future<void> fetchAnnouncements() async {
    emit(state.copyWith(status: AnnouncementsStatus.loading));

    try {
      final announcements = await _announcementsRepository.fetchAnnouncements();
      emit(
        state.copyWith(
          status: AnnouncementsStatus.success,
          announcements: announcements,
        ),
      );
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: AnnouncementsStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AnnouncementsStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  void filterByCategory(String? category) {
    emit(state.copyWith(selectedCategory: category));
  }
}
