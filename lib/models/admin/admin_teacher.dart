import 'package:equatable/equatable.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/json_reader.dart';
import '../user_summary.dart';

class AdminTeacher extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String specialty;
  final int coursesCount;
  final bool isActive;
  final List<Map<String, dynamic>> circles;

  const AdminTeacher({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.specialty = '',
    this.coursesCount = 0,
    this.isActive = true,
    this.circles = const <Map<String, dynamic>>[],
  });

  factory AdminTeacher.fromJson(Map<String, dynamic> json) {
    return AdminTeacher.fromUser(
      UserSummary.fromJson(json),
      phone: jsonString(json, ['phone']),
      specialty: jsonString(json, ['specialty', 'subject', 'specialization']),
      coursesCount: jsonInt(json, ['coursesCount', 'courses_count']),
    );
  }

  factory AdminTeacher.fromUser(
    UserSummary user, {
    String phone = '',
    String specialty = '',
    int coursesCount = 0,
    List<Map<String, dynamic>>? circles,
  }) {
    return AdminTeacher(
      id: user.id ?? '',
      name: user.displayName.isEmpty ? user.name : user.displayName,
      email: user.email,
      phone: phone.isEmpty ? user.phone : phone,
      specialty: specialty,
      coursesCount: coursesCount,
      isActive: user.isActive,
      circles: circles ?? user.circles,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'specialty': specialty,
      'coursesCount': coursesCount,
      'isActive': isActive,
      'circles': circles,
    };
  }

  String get status =>
      isActive ? AppStrings.statusActive : AppStrings.statusInactive;

  bool get hasId => id.trim().isNotEmpty;

  List<String> get circleIds => circles
      .map((circle) => jsonString(circle, ['id', 'circleId', 'circle_id']))
      .where((value) => value.isNotEmpty)
      .toList();

  String get circleKey => circleIds.join('|');

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    specialty,
    coursesCount,
    isActive,
    circleKey,
  ];
}
