import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/teacher_note.dart';

enum NotesStatus { initial, loading, success, failure }

class NotesState extends Equatable {
  final NotesStatus status;
  final List<TeacherNote> notes;
  final Failure? failure;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  const NotesState({
    this.status = NotesStatus.initial,
    this.notes = const [],
    this.failure,
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  NotesState copyWith({
    NotesStatus? status,
    List<TeacherNote>? notes,
    Failure? failure,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return NotesState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      failure: failure,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    status,
    notes,
    failure,
    page,
    hasMore,
    isLoadingMore,
  ];
}
