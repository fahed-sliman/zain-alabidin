import '../../core/constants/app_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/json_reader.dart';
import '../../models/teacher_note.dart';

/// `GET /parent-notes/student` (plan §2 · row 11).
abstract class NotesRepository {
  Future<List<TeacherNote>> fetchNotes();
}

class ApiNotesRepository implements NotesRepository {
  final ApiClient api;

  const ApiNotesRepository({required this.api});

  @override
  Future<List<TeacherNote>> fetchNotes() async {
    final data = await api.get(AppEndpoints.parentNotes);

    return jsonObjectList(data).map(TeacherNote.fromJson).toList();
  }
}
