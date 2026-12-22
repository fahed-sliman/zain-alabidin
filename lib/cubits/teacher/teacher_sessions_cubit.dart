import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeacherSessionsStatus.failure,
          errorMessage: e.toString(),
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

  Future<void> deleteSession(String sessionId) async {
    await _repository.deleteSession(sessionId);
    await load();
  }
}
