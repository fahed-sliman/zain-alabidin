import 'package:equatable/equatable.dart';

import '../../core/utils/json_reader.dart';

/// Represents a study circle (Halaqah) inside a course.
class AdminHalaqah extends Equatable {
  final String id;
  final String name;
  final String courseId;
  final String courseName;
  final String teacherName;
  final int studentsCount;
  final String schedule;
  final bool isActive;

  const AdminHalaqah({
    required this.id,
    required this.name,
    this.courseId = '',
    this.courseName = '',
    this.teacherName = '',
    this.studentsCount = 0,
    this.schedule = '',
    this.isActive = true,
  });

  factory AdminHalaqah.fromJson(Map<String, dynamic> json) {
    return AdminHalaqah(
      id: jsonString(json, ['id', 'circleId', 'circle_id']),
      name: jsonString(json, ['name', 'title', 'circleName', 'circle_name']),
      courseId: jsonString(json, ['courseId', 'course_id']),
      courseName: jsonString(json, ['courseName', 'course_name']),
      teacherName: jsonString(json, ['teacherName', 'teacher_name', 'teacher']),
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'courseId': courseId,
      'courseName': courseName,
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
    teacherName,
    studentsCount,
    schedule,
    isActive,
  ];
}
