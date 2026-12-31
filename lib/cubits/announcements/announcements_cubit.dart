import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/announcements_repository.dart';
import 'announcements_state.dart';

class AnnouncementsCubit extends Cubit<AnnouncementsState> {
  static const int pageSize = 50;

  final AnnouncementsRepository _announcementsRepository;

  AnnouncementsCubit({required AnnouncementsRepository announcementsRepository})
    : _announcementsRepository = announcementsRepository,
      super(const AnnouncementsState());

  Future<void> fetchAnnouncements() async {
    emit(
      state.copyWith(
        status: AnnouncementsStatus.loading,
        isLoadingMore: false,
      ),
    );

    try {
      final announcements = await _announcementsRepository.fetchAnnouncements(
        page: 1,
        limit: pageSize,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AnnouncementsStatus.success,
          announcements: announcements,
          page: 1,
          hasMore: announcements.length >= pageSize,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AnnouncementsStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AnnouncementsStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != AnnouncementsStatus.success) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.page + 1;
      final announcements = await _announcementsRepository.fetchAnnouncements(
        page: nextPage,
        limit: pageSize,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          announcements: [...state.announcements, ...announcements],
          page: nextPage,
          hasMore: announcements.length >= pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  void filterByCategory(String? category) {
    emit(state.copyWith(selectedCategory: category));
  }
}
