import 'package:equatable/equatable.dart';

import '../../core/utils/date_time_ext.dart';
import '../../core/utils/json_reader.dart';

class AdminStudentNote extends Equatable {
  final String id;
  final String teacherName;
  final String date;
  final String content;

  const AdminStudentNote({
    required this.id,
    required this.teacherName,
    required this.date,
    required this.content,
  });

  String get authorName => teacherName;

  factory AdminStudentNote.fromJson(Map<String, dynamic> json) {
    final nestedAuthor = [
      jsonObject(json, ['teacher']),
      jsonObject(json, ['admin']),
      jsonObject(json, ['user']),
      jsonObject(json, ['createdBy', 'created_by']),
    ];
    final author = [
      ...nestedAuthor.map(
        (map) => jsonString(map, ['name', 'fullName', 'full_name', 'userName']),
      ),
      jsonString(json, [
        'teacherName',
        'teacher_name',
        'adminName',
        'admin_name',
        'authorName',
        'author_name',
        'createdByName',
        'created_by_name',
        'author',
        'createdBy',
        'created_by',
        'userName',
        'user_name',
      ]),
    ].firstWhere((value) => value.trim().isNotEmpty, orElse: () => '');

    return AdminStudentNote(
      id: jsonString(json, ['id']),
      teacherName: author,
      date: displayDate(jsonString(json, ['date', 'createdAt', 'created_at'])),
      content: jsonString(json, ['content', 'note', 'text']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teacherName': teacherName,
      'authorName': authorName,
      'date': date,
      'content': content,
    };
  }

  @override
  List<Object?> get props => [id, teacherName, date, content];
}
