import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/notifications_repository.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository _notificationsRepository;

  NotificationsCubit({required NotificationsRepository notificationsRepository})
    : _notificationsRepository = notificationsRepository,
      super(const NotificationsState());

  Future<void> fetchNotifications() async {
    emit(state.copyWith(status: NotificationsStatus.loading));

    try {
      final notifications = await _notificationsRepository.fetchNotifications();
      emit(
        state.copyWith(
          status: NotificationsStatus.success,
          notifications: notifications,
        ),
      );
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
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
    } catch (_) {
      // Best-effort: local state is already cleared so UX stays responsive.
    }
  }
}
