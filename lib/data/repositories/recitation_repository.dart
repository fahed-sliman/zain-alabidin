import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../models/recitation_model.dart';

/// `GET /recitations/page?date=` (plan §2 · row 7).
///
/// `date` is the only server-side parameter (D14); the name filter is applied
/// client-side by [RecitationCubit].
abstract class RecitationRepository {
  Future<RecitationPageData> fetchPage({String? date});
}

class ApiRecitationRepository implements RecitationRepository {
  final ApiClient api;

  const ApiRecitationRepository({required this.api});

  @override
  Future<RecitationPageData> fetchPage({String? date}) async {
    final trimmed = date?.trim();
    final data = await api.get(
      AppEndpoints.recitations,
      queryParameters: trimmed == null || trimmed.isEmpty
          ? null
          : {'date': trimmed},
    );
    final json = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};

    return RecitationPageData.fromJson(json);
  }
}
