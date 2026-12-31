import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/notification_model.dart';

enum NotificationsStatus { initial, loading, success, failure }

class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final List<NotificationModel> notifications;
  final Failure? failure;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.notifications = const [],
    this.failure,
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  /// Local unread count — the header badge reads this (D12).
  int get unreadCount =>
      notifications.where((notification) => !notification.isRead).length;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationModel>? notifications,
    Failure? failure,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      failure: failure,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    status,
    notifications,
    failure,
    page,
    hasMore,
    isLoadingMore,
  ];
}
