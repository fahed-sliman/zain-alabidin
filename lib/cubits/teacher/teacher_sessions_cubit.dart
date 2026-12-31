import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/errors/failure.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/teacher/teacher_session.dart';

enum TeacherSessionsStatus { initial, loading, loaded, failure }

class TeacherSessionsState extends Equatable {
  final TeacherSessionsStatus status;
  final List<TeacherSession> sessions;
  final String? errorMessage;

  const TeacherSessionsState({
    this.status = TeacherSessionsStatus.initial,
    this.sessions = const [],
    this.errorMessage,
  });

  TeacherSessionsState copyWith({
    TeacherSessionsStatus? status,
    List<TeacherSession>? sessions,
    String? errorMessage,
  }) {
    return TeacherSessionsState(
      status: status ?? this.status,
      sessions: sessions ?? this.sessions,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, sessions, errorMessage];
}

class TeacherSessionsCubit extends Cubit<TeacherSessionsState> {
  final TeacherRepository _repository;
  final String halaqahId;

  TeacherSessionsCubit({
    required TeacherRepository repository,
    required this.halaqahId,
  }) : _repository = repository,
       super(const TeacherSessionsState());

  Future<void> load() async {
    emit(state.copyWith(status: TeacherSessionsStatus.loading));
    try {
      final sessions = await _repository.fetchSessions(halaqahId);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeacherSessionsStatus.loaded,
          sessions: sessions,
        ),
      );
    } on AppException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeacherSessionsStatus.failure,
          errorMessage: e.failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeacherSessionsStatus.failure,
          errorMessage: const Failure(AppStrings.errorOccurred).message,
        ),
      );
    }
  }

  Future<void> createSession({
    required String startTime,
    required String endTime,
    required String notes,
    required bool hasRecitation,
  }) async {
    await _repository.createSession(
      halaqahId: halaqahId,
      startTime: startTime,
      endTime: endTime,
      notes: notes,
      hasRecitation: hasRecitation,
    );
    await load();
  }

  Future<void> updateSession(TeacherSession session) async {
    await _repository.updateSession(session);
    await load();
  }

  /// Deletes a session and refreshes the list. Returns a user-facing error
  /// message on failure, or null when the delete succeeded.
  Future<String?> deleteSession(String sessionId) async {
    try {
      await _repository.deleteSession(sessionId);
      if (isClosed) return null;
      await load();
      if (isClosed) return null;
      return null;
    } on AppException catch (error) {
      return error.failure.message;
    } catch (_) {
      return AppStrings.errorOccurred;
    }
  }
}
