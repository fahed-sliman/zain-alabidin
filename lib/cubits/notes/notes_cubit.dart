import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/notes_repository.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  final NotesRepository _notesRepository;

  NotesCubit({required NotesRepository notesRepository})
    : _notesRepository = notesRepository,
      super(const NotesState());

  Future<void> fetchNotes() async {
    emit(state.copyWith(status: NotesStatus.loading));

    try {
      final notes = await _notesRepository.fetchNotes();
      emit(state.copyWith(status: NotesStatus.success, notes: notes));
    } on AppException catch (error) {
      emit(state.copyWith(status: NotesStatus.failure, failure: error.failure));
    } catch (_) {
      emit(
        state.copyWith(
          status: NotesStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }
}
