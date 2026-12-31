import '../../../models/admin/admin_announcement.dart';
import '../announcements_repository.dart';

abstract class AdminAnnouncementsRepository {
  Future<List<AdminAnnouncement>> fetchAnnouncements({
    int? page,
    int? limit,
    String? search,
  });
}

/// Reads `GET /announcements` through the same repository and parser as the
/// parent feed, then maps to the admin view model.
class ApiAdminAnnouncementsRepository implements AdminAnnouncementsRepository {
  ApiAdminAnnouncementsRepository({
    required AnnouncementsRepository announcements,
  }) : _announcements = announcements;

  final AnnouncementsRepository _announcements;

  @override
  Future<List<AdminAnnouncement>> fetchAnnouncements({
    int? page,
    int? limit,
    String? search,
  }) async {
    final announcements = await _announcements.fetchAnnouncements(
      page: page,
      limit: limit,
      search: search,
    );
    return announcements.map(AdminAnnouncement.fromAnnouncement).toList();
  }
}
