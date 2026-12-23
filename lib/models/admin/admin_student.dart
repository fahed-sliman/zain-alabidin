import 'package:equatable/equatable.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_time_ext.dart';
import '../../core/utils/json_reader.dart';
import '../user_summary.dart';

class AdminStudent extends Equatable {
  final String id;
  final String name;
  final String level;
  final String guardianName;
  final String phone;
  final String imageUrl;
  final int coursesCount;
  final bool isActive;
  final String joinedAt;
  final List<Map<String, dynamic>> circles;

  const AdminStudent({
    required this.id,
    required this.name,
    this.level = '',
    this.guardianName = '',
    this.phone = '',
    this.imageUrl = '',
    this.coursesCount = 0,
    this.isActive = true,
    this.joinedAt = '',
    this.circles = const <Map<String, dynamic>>[],
  });

  factory AdminStudent.fromJson(Map<String, dynamic> json) {
    final user = UserSummary.fromJson(json);
    return AdminStudent.fromUser(
      user,
      level: jsonString(json, ['level', 'grade', 'stage']),
      guardianName: jsonString(json, [
        'guardianName',
        'guardian_name',
        'parentName',
        'parent_name',
      ]),
      phone: jsonString(json, ['phone', 'guardianPhone', 'guardian_phone']),
      coursesCount: jsonInt(json, [
        'coursesCount',
        'courses_count',
        'enrolledCourses',
      ]),
      joinedAt: displayDate(
        jsonString(json, [
          'joinedAt',
          'joined_at',
          'enrolledAt',
          'enrolled_at',
          'createdAt',
          'created_at',
        ]),
      ),
    );
  }

  factory AdminStudent.fromUser(
    UserSummary user, {
    String level = '',
    String guardianName = '',
    String phone = '',
    String imageUrl = '',
    int coursesCount = 0,
    String joinedAt = '',
    String enrolledAt = '',
    String createdAt = '',
    List<Map<String, dynamic>>? circles,
  }) {
    final rawDate = [joinedAt, enrolledAt, createdAt, user.dateOfJoin]
        .firstWhere((value) => value.trim().isNotEmpty, orElse: () => '');
    return AdminStudent(
      id: user.id ?? '',
      name: user.displayName.isEmpty ? user.name : user.displayName,
      level: level.isEmpty && user.age != null ? '${user.age} سنة' : level,
      guardianName: guardianName.isEmpty ? user.parentName : guardianName,
      phone: phone,
      imageUrl: imageUrl.isNotEmpty ? imageUrl : (user.imagePath ?? ''),
      coursesCount: coursesCount,
      isActive: user.isActive,
      joinedAt: displayDate(rawDate),
      circles: circles ?? user.circles,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'guardianName': guardianName,
      'phone': phone,
      'imageUrl': imageUrl,
      'coursesCount': coursesCount,
      'isActive': isActive,
      'joinedAt': joinedAt,
      'circles': circles,
    };
  }

  String get status =>
      isActive ? AppStrings.statusActive : AppStrings.statusInactive;

  String get enrolledAt => joinedAt;

  String get createdAt => joinedAt;

  bool get hasId => id.trim().isNotEmpty;

  List<String> get quranCircleIds => _circleIdsWhere(
        (type) =>
            type.contains('قرآن') ||
            type.toLowerCase().contains('quran') ||
            type.toLowerCase().contains('qur.an'),
      );

  List<String> get scientificCircleIds => _circleIdsWhere(
        (type) =>
            type.contains('علم') || type.toLowerCase().contains('scientific'),
      );

  String get circleKey => [
        ...quranCircleIds.map((id) => 'q:$id'),
        ...scientificCircleIds.map((id) => 's:$id'),
      ].join('|');

  List<String> _circleIdsWhere(bool Function(String type) matches) {
    return circles
        .where((circle) {
          final type = jsonString(circle, ['type', 'courseType', 'course_type']);
          return type.isNotEmpty && matches(type);
        })
        .map((circle) => jsonString(circle, ['id', 'circleId', 'circle_id']))
        .where((value) => value.isNotEmpty)
        .toList();
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1);
    return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}';
  }

  @override
  List<Object?> get props => [
    id,
    name,
    level,
    guardianName,
    phone,
    imageUrl,
    coursesCount,
    isActive,
    joinedAt,
    circleKey,
  ];
}
