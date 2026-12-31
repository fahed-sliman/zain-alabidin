import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/notifications_repository.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  static const int pageSize = 50;

  final NotificationsRepository _notificationsRepository;

  NotificationsCubit({required NotificationsRepository notificationsRepository})
    : _notificationsRepository = notificationsRepository,
      super(const NotificationsState());

  Future<void> fetchNotifications() async {
    emit(
      state.copyWith(
        status: NotificationsStatus.loading,
        isLoadingMore: false,
      ),
    );

    try {
      final notifications = await _notificationsRepository.fetchNotifications(
        page: 1,
        limit: pageSize,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.success,
          notifications: notifications,
          page: 1,
          hasMore: notifications.length >= pageSize,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != NotificationsStatus.success) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.page + 1;
      final notifications =
          await _notificationsRepository.fetchNotifications(
        page: nextPage,
        limit: pageSize,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          notifications: [...state.notifications, ...notifications],
          page: nextPage,
          hasMore: notifications.length >= pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  /// Clears unread badges immediately in memory, then persists server-side.
  Future<void> markAllRead() async {
    final cleared = state.notifications
        .map(
          (n) => n.isRead
              ? n
              : n.copyWith(isRead: true),
        )
        .toList();
    if (cleared.isNotEmpty) {
      emit(state.copyWith(notifications: cleared));
    }
    try {
      await _notificationsRepository.markAllRead();
      if (isClosed) return;
    } catch (_) {
      // Best-effort: local state is already cleared so UX stays responsive.
    }
  }
}
