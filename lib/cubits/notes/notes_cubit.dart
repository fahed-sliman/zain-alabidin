import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/notes_repository.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  static const int pageSize = 50;

  final NotesRepository _notesRepository;

  NotesCubit({required NotesRepository notesRepository})
    : _notesRepository = notesRepository,
      super(const NotesState());

  Future<void> fetchNotes() async {
    emit(
      state.copyWith(
        status: NotesStatus.loading,
        isLoadingMore: false,
      ),
    );

    try {
      final notes = await _notesRepository.fetchNotes(
        page: 1,
        limit: pageSize,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotesStatus.success,
          notes: notes,
          page: 1,
          hasMore: notes.length >= pageSize,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: NotesStatus.failure, failure: error.failure));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotesStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != NotesStatus.success) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.page + 1;
      final notes = await _notesRepository.fetchNotes(
        page: nextPage,
        limit: pageSize,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          notes: [...state.notes, ...notes],
          page: nextPage,
          hasMore: notes.length >= pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isLoadingMore: false));
    }
  }
}
