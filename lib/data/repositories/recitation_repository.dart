import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../models/recitation_model.dart';

/// `GET /recitations/page?date=` or `?courseId=` (plan §2 · row 7).
///
/// The backend rejects `date` and `courseId` together, so callers must pass at
/// most one of them.
abstract class RecitationRepository {
  Future<RecitationPageData> fetchPage({String? date, String? courseId});
}

class ApiRecitationRepository implements RecitationRepository {
  final ApiClient api;

  const ApiRecitationRepository({required this.api});

  @override
  Future<RecitationPageData> fetchPage({String? date, String? courseId}) async {
    final trimmedDate = date?.trim();
    final trimmedCourseId = courseId?.trim();
    final query = <String, dynamic>{};
    if (trimmedDate != null && trimmedDate.isNotEmpty) {
      query['date'] = trimmedDate;
    }
    if (trimmedCourseId != null && trimmedCourseId.isNotEmpty) {
      query['courseId'] = trimmedCourseId;
    }
    final data = await api.get(
      AppEndpoints.recitations,
      queryParameters: query.isEmpty ? null : query,
    );
    final json = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};

    return RecitationPageData.fromJson(json);
  }
}
