import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/notifications/notifications_cubit.dart';
import 'package:my_masjid/cubits/notifications/notifications_state.dart';
import 'package:my_masjid/models/notification_model.dart';

import '../support/fakes.dart';

const unreadOne = NotificationModel(id: 'n1', title: 'أ', isRead: false);
const unreadTwo = NotificationModel(id: 'n2', title: 'ب', isRead: false);
const readOne = NotificationModel(id: 'n3', title: 'ج', isRead: true);

void main() {
  group('NotificationsCubit.fetchNotifications', () {
    test('loading -> success and exposes the unread count (D12)', () async {
      final repository = FakeNotificationsRepository(
        notifications: const [unreadOne, unreadTwo, readOne],
      );
      final cubit = NotificationsCubit(notificationsRepository: repository);
      addTearDown(cubit.close);

      final statuses = <NotificationsStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

      await cubit.fetchNotifications();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(
        statuses,
        containsAllInOrder(<NotificationsStatus>[
          NotificationsStatus.loading,
          NotificationsStatus.success,
        ]),
      );
      expect(cubit.state.notifications.length, 3);
      expect(cubit.state.unreadCount, 2);
    });

    test('unread count is zero by default', () {
      final cubit = NotificationsCubit(
        notificationsRepository: FakeNotificationsRepository(),
      );
      addTearDown(cubit.close);

      expect(cubit.state.unreadCount, 0);
    });

    test('maps failures and keeps the unread count at zero', () async {
      final repository = FakeNotificationsRepository(error: appError('فشل'));
      final cubit = NotificationsCubit(notificationsRepository: repository);
      addTearDown(cubit.close);

      await cubit.fetchNotifications();

      expect(cubit.state.status, NotificationsStatus.failure);
      expect(cubit.state.failure?.message, 'فشل');
      expect(cubit.state.unreadCount, 0);
    });
  });
}
