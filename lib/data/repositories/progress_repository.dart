import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/surah_progress.dart';

/// `GET /recitations/surahs/progress` (plan §2 · row 12).
abstract class ProgressRepository {
  Future<List<SurahProgress>> fetchSurahProgress();
}

class ApiProgressRepository implements ProgressRepository {
  final ApiClient api;

  const ApiProgressRepository({required this.api});

  @override
  Future<List<SurahProgress>> fetchSurahProgress() async {
    final data = await api.get(AppEndpoints.surahsProgress);

    return jsonObjectList(data).map(SurahProgress.fromJson).toList();
  }
}
