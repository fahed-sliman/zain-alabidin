import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/notes/notes_cubit.dart';
import 'package:my_masjid/cubits/notes/notes_state.dart';
import 'package:my_masjid/models/teacher_note.dart';

import '../support/fakes.dart';

void main() {
  group('NotesCubit.fetchNotes', () {
    test('loading -> success with the fetched notes', () async {
      final repository = FakeNotesRepository(
        notes: const [
          TeacherNote(teacherName: 'خالد', content: 'متميز'),
          TeacherNote(teacherName: 'هدى', content: 'راجع'),
        ],
      );
      final cubit = NotesCubit(notesRepository: repository);
      addTearDown(cubit.close);

      final statuses = <NotesStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

      await cubit.fetchNotes();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(
        statuses,
        containsAllInOrder(<NotesStatus>[
          NotesStatus.loading,
          NotesStatus.success,
        ]),
      );
      expect(cubit.state.notes.length, 2);
      expect(cubit.state.notes.first.teacherName, 'خالد');
    });

    test('maps failures', () async {
      final repository = FakeNotesRepository(error: appError('فشل'));
      final cubit = NotesCubit(notesRepository: repository);
      addTearDown(cubit.close);

      await cubit.fetchNotes();

      expect(cubit.state.status, NotesStatus.failure);
      expect(cubit.state.failure?.message, 'فشل');
    });
  });
}
