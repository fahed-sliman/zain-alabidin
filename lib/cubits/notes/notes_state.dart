import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/teacher_note.dart';

enum NotesStatus { initial, loading, success, failure }

class NotesState extends Equatable {
  final NotesStatus status;
  final List<TeacherNote> notes;
  final Failure? failure;

  const NotesState({
    this.status = NotesStatus.initial,
    this.notes = const [],
    this.failure,
  });

  NotesState copyWith({
    NotesStatus? status,
    List<TeacherNote>? notes,
    Failure? failure,
  }) {
    return NotesState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, notes, failure];
}
