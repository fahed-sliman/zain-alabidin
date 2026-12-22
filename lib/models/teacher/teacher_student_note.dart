import 'package:equatable/equatable.dart';

class TeacherStudentNote extends Equatable {
  final String id;
  final String teacherName;
  final String date;
  final String content;

  const TeacherStudentNote({
    required this.id,
    required this.teacherName,
    required this.date,
    required this.content,
  });

  @override
  List<Object?> get props => [id, teacherName, date, content];
}
