import 'package:equatable/equatable.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/date_time_ext.dart';
import '../core/utils/json_reader.dart';

/// One row from `GET /courses/quran` or `GET /courses/scientific`.
///
/// The dashboard, courses screen and attendance filter all share this single
/// shape (plan §3), so the tab split is derived from [type].
class CourseModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String type;
  final bool isActive;
  final String scheduleType;
  final bool isEnrolled;
  final String createdAt;
  final String updatedAt;

  const CourseModel({
    required this.id,
    required this.name,
    this.description = '',
    this.type = '',
    this.isActive = false,
    this.scheduleType = '',
    this.isEnrolled = false,
    this.createdAt = '',
    this.updatedAt = '',
  });

  const CourseModel.empty()
    : id = '',
      name = '',
      description = '',
      type = '',
      isActive = false,
      scheduleType = '',
      isEnrolled = false,
      createdAt = '',
      updatedAt = '';

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: jsonString(json, ['id']),
      name: jsonString(json, ['name', 'title']),
      description: jsonString(json, ['description', 'about']),
      type: jsonString(json, ['type', 'category']),
      isActive: jsonBool(json, ['isActive', 'is_active'], fallback: true),
      scheduleType: jsonString(json, [
        'scheduleType',
        'schedule_type',
        'schedule',
      ]),
      isEnrolled: jsonBool(json, ['isEnrolled', 'is_enrolled', 'isRegistered']),
      createdAt: displayDate(jsonString(json, ['createdAt', 'created_at'])),
      updatedAt: displayDate(jsonString(json, ['updatedAt', 'updated_at'])),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type,
      'isActive': isActive,
      'scheduleType': scheduleType,
      'isEnrolled': isEnrolled,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  String get title => name;

  String get schedule => scheduleType;

  String get status =>
      isActive ? AppStrings.statusActive : AppStrings.statusInactive;

  bool get isRegistered => isEnrolled;

  /// Quran courses live on the `دورات القرآن` tab.
  bool get isQuranCourse {
    if (type.isEmpty) return false;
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
    isActive,
    scheduleType,
    isEnrolled,
    createdAt,
    updatedAt,
  ];
}
