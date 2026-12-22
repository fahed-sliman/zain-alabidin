import 'package:equatable/equatable.dart';

class TeacherSession extends Equatable {
  final String id;
  final String halaqahId;
  final String date;
  final String startTime;
  final String endTime;
  final String notes;
  final bool hasRecitation;

  const TeacherSession({
    required this.id,
    required this.halaqahId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.notes = '',
    this.hasRecitation = true,
  });

  TeacherSession copyWith({
    String? id,
    String? halaqahId,
    String? date,
    String? startTime,
    String? endTime,
    String? notes,
    bool? hasRecitation,
  }) {
    return TeacherSession(
      id: id ?? this.id,
      halaqahId: halaqahId ?? this.halaqahId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      notes: notes ?? this.notes,
      hasRecitation: hasRecitation ?? this.hasRecitation,
    );
  }

  @override
  List<Object?> get props => [
    id,
    halaqahId,
    date,
    startTime,
    endTime,
    notes,
    hasRecitation,
  ];
}
