import 'package:equatable/equatable.dart';

enum TeacherHalaqahType { quran, scientific }

class TeacherHalaqah extends Equatable {
  final String id;
  final String name;
  final String description;
  final int studentsCount;
  final int sessionsCount;
  final String schedule;
  final bool isActive;
  final TeacherHalaqahType type;

  const TeacherHalaqah({
    required this.id,
    required this.name,
    required this.description,
    required this.studentsCount,
    this.sessionsCount = 7,
    required this.schedule,
    required this.isActive,
    required this.type,
  });

  bool get isQuran => type == TeacherHalaqahType.quran;

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    studentsCount,
    sessionsCount,
    schedule,
    isActive,
    type,
  ];
}
