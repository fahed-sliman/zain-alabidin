import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/teacher_note.dart';

/// `GET /parent-notes/student` (plan §2 · row 11).
abstract class NotesRepository {
  Future<List<TeacherNote>> fetchNotes({
    int? page,
    int? limit,
    String? search,
  });
}

class ApiNotesRepository implements NotesRepository {
  final ApiClient api;

  const ApiNotesRepository({required this.api});

  @override
  Future<List<TeacherNote>> fetchNotes({
    int? page,
    int? limit,
    String? search,
  }) async {
    final query = <String, dynamic>{};
    if (page != null) query['page'] = page;
    if (limit != null) query['limit'] = limit;
    if (search != null && search.trim().isNotEmpty) query['search'] = search.trim();
    final data = await api.get(
      AppEndpoints.parentNotes,
      queryParameters: query.isEmpty ? null : query,
    );

    return jsonObjectList(data).map(TeacherNote.fromJson).toList();
  }
}
