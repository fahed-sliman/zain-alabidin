import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/notification_model.dart';

/// `GET /users/student-notifications` (plan §2 · row 10).
abstract class NotificationsRepository {
  Future<List<NotificationModel>> fetchNotifications({
    int? page,
    int? limit,
    String? search,
  });
  Future<int> fetchUnreadNotificationsCount();
  Future<void> markAllRead();
}

class ApiNotificationsRepository implements NotificationsRepository {
  final ApiClient api;

  const ApiNotificationsRepository({required this.api});

  @override
  Future<List<NotificationModel>> fetchNotifications({
    int? page,
    int? limit,
    String? search,
  }) async {
    final query = <String, dynamic>{};
    if (page != null) query['page'] = page;
    if (limit != null) query['limit'] = limit;
    if (search != null && search.trim().isNotEmpty) query['search'] = search.trim();
    final data = await api.get(
      AppEndpoints.studentNotifications,
      queryParameters: query.isEmpty ? null : query,
    );

    return jsonObjectList(data).map(NotificationModel.fromJson).toList();
  }

  @override
  Future<int> fetchUnreadNotificationsCount() async {
    final data = await api.get(AppEndpoints.unreadNotificationsCount);
    final json = data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
    return jsonInt(json, ['count', 'unreadCount', 'unread_count']);
  }

  @override
  Future<void> markAllRead() async {
    await api.patch(AppEndpoints.markAllNotificationsRead);
  }
}
