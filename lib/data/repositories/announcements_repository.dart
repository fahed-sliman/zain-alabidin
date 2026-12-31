import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/announcement_model.dart';

/// `GET /announcements` — the shared announcement feed.
abstract class AnnouncementsRepository {
  Future<List<AnnouncementModel>> fetchAnnouncements({
    int? page,
    int? limit,
    String? search,
  });
}

class ApiAnnouncementsRepository implements AnnouncementsRepository {
  final ApiClient api;

  const ApiAnnouncementsRepository({required this.api});

  @override
  Future<List<AnnouncementModel>> fetchAnnouncements({
    int? page,
    int? limit,
    String? search,
  }) async {
    final query = <String, dynamic>{};
    if (page != null) query['page'] = page;
    if (limit != null) query['limit'] = limit;
    if (search != null && search.trim().isNotEmpty) query['search'] = search.trim();
    final data = await api.get(
      AppEndpoints.announcements,
      queryParameters: query.isEmpty ? null : query,
    );

    return jsonObjectList(data).map(AnnouncementModel.fromJson).toList();
  }
}
