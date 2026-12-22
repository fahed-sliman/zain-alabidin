import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/announcement_model.dart';

/// `GET /announcements` — the shared announcement feed.
abstract class AnnouncementsRepository {
  Future<List<AnnouncementModel>> fetchAnnouncements();
}

class ApiAnnouncementsRepository implements AnnouncementsRepository {
  final ApiClient api;

  const ApiAnnouncementsRepository({required this.api});

  @override
  Future<List<AnnouncementModel>> fetchAnnouncements() async {
    final data = await api.get(AppEndpoints.announcements);

    return jsonObjectList(data).map(AnnouncementModel.fromJson).toList();
  }
}
