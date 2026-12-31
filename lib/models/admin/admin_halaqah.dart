import 'package:equatable/equatable.dart';

import '../../core/utils/json_reader.dart';

/// Represents a study circle (Halaqah) inside a course.
class AdminHalaqah extends Equatable {
  final String id;
  final String name;
  final String courseId;
  final String courseName;
  final String teacherId;
  final String teacherName;
  final int studentsCount;
  final String schedule;
  final bool isActive;

  const AdminHalaqah({
    required this.id,
    required this.name,
    this.courseId = '',
    this.courseName = '',
    this.teacherId = '',
    this.teacherName = '',
    this.studentsCount = 0,
    this.schedule = '',
    this.isActive = true,
  });

  factory AdminHalaqah.fromJson(Map<String, dynamic> json) {
    final teacher = jsonObject(json, ['teacher']);
    return AdminHalaqah(
      id: jsonString(json, ['id', 'circleId', 'circle_id']),
      name: jsonString(json, ['name', 'title', 'circleName', 'circle_name']),
      courseId: jsonString(json, ['courseId', 'course_id']),
      courseName: jsonString(json, ['courseName', 'course_name']),
      teacherId: jsonString(
        json,
        ['teacherId', 'teacher_id'],
        fallback: jsonString(teacher, ['id', 'teacherId', 'teacher_id']),
      ),
      teacherName: jsonString(
        json,
        ['teacherName', 'teacher_name'],
        fallback: teacher.isNotEmpty
            ? jsonString(teacher, ['name', 'fullName', 'full_name'])
            : jsonString(json, ['teacher']),
      ),
      studentsCount: jsonInt(json, [
        'studentsCount',
        'students_count',
        'studentCount',
        'student_count',
      ]),
      schedule: jsonString(json, ['schedule']),
      isActive: jsonBool(json, ['isActive', 'is_active'], fallback: true),
    );
  }

  bool get hasId => id.trim().isNotEmpty;

  bool get hasTeacherId => teacherId.trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'courseId': courseId,
      'courseName': courseName,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'studentsCount': studentsCount,
      'schedule': schedule,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    courseId,
    courseName,
    teacherId,
    teacherName,
    studentsCount,
    schedule,
    isActive,
  ];
}
