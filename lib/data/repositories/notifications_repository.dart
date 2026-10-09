import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/notification_model.dart';

/// `GET /users/student-notifications` (plan §2 · row 10).
abstract class NotificationsRepository {
  Future<List<NotificationModel>> fetchNotifications();
}

class ApiNotificationsRepository implements NotificationsRepository {
  final ApiClient api;

  const ApiNotificationsRepository({required this.api});

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    final data = await api.get(AppEndpoints.studentNotifications);

    return jsonObjectList(data).map(NotificationModel.fromJson).toList();
  }
}
