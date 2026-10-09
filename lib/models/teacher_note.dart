import 'package:equatable/equatable.dart';

import '../core/utils/date_time_ext.dart';
import '../core/utils/json_reader.dart';

/// `GET /parent-notes/student` → `{teacher:{id,name}, date, content}`.
class TeacherNote extends Equatable {
  final String teacherId;
  final String teacherName;
  final String date;
  final String content;

  const TeacherNote({
    this.teacherId = '',
    this.teacherName = '',
    this.date = '',
    this.content = '',
  });

  factory TeacherNote.fromJson(Map<String, dynamic> json) {
    final teacher = jsonObject(json, ['teacher', 'author']);

    return TeacherNote(
      teacherId: jsonString(teacher, ['id', 'teacherId', 'teacher_id']),
      teacherName: jsonString(teacher, [
        'name',
        'fullName',
        'full_name',
        'teacherName',
        'teacher_name',
      ]),
      date: displayDate(
        jsonString(json, ['date', 'createdAt', 'created_at', 'sessionDate']),
      ),
      content: jsonString(json, ['content', 'body', 'note', 'text']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teacher': {'id': teacherId, 'name': teacherName},
      'date': date,
      'content': content,
    };
  }

  @override
  List<Object?> get props => [teacherId, teacherName, date, content];
}
