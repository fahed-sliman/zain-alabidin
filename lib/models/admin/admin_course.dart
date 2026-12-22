import 'package:equatable/equatable.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_time_ext.dart';
import '../../core/utils/json_reader.dart';

/// One admin-managed course row.
///
/// Quran and scientific courses share this shape; [isQuranCourse] decides which
/// inner tab renders it.
class AdminCourse extends Equatable {
  final String id;
  final String name;
  final String description;
  final String type;
  final String teacherName;
  final String schedule;
  final int studentsCount;
  final bool isActive;
  final String createdAt;

  const AdminCourse({
    required this.id,
    required this.name,
    this.description = '',
    this.type = '',
    this.teacherName = '',
    this.schedule = '',
    this.studentsCount = 0,
    this.isActive = true,
    this.createdAt = '',
  });

  factory AdminCourse.fromJson(Map<String, dynamic> json) {
    return AdminCourse(
      id: jsonString(json, ['id']),
      name: jsonString(json, ['name', 'title']),
      description: jsonString(json, ['description', 'about']),
      type: jsonString(json, ['type', 'category']),
      teacherName: jsonString(json, ['teacherName', 'teacher_name', 'teacher']),
      schedule: jsonString(json, ['schedule', 'scheduleType', 'schedule_type']),
      studentsCount: jsonInt(json, [
        'studentsCount',
        'students_count',
        'enrolledCount',
      ]),
      isActive: jsonBool(json, ['isActive', 'is_active'], fallback: true),
      createdAt: displayDate(jsonString(json, ['createdAt', 'created_at'])),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type,
      'teacherName': teacherName,
      'schedule': schedule,
      'studentsCount': studentsCount,
      'isActive': isActive,
      'createdAt': createdAt,
    };
  }

  bool get hasId => id.trim().isNotEmpty;

  String get status =>
      isActive ? AppStrings.statusActive : AppStrings.statusInactive;

  bool get isQuranCourse {
    final normalized = type.toLowerCase();
    return normalized.contains('quran') ||
        normalized.contains('قرآن') ||
        normalized.contains('قران');
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    type,
    teacherName,
    schedule,
    studentsCount,
    isActive,
    createdAt,
  ];
}
