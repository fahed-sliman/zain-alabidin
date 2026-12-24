import 'package:equatable/equatable.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/date_time_ext.dart';
import '../core/utils/json_reader.dart';

/// One tolerant representation for every user-like backend payload.
///
/// `id` is deliberately nullable: several list endpoints historically omitted
/// it. Never derive it from a name — callers gate id-based actions with
/// [hasId] instead.
class UserSummary extends Equatable {
  final String? id;
  final String name;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String parentName;
  final String role;
  final bool isActive;
  final String dateOfJoin;
  final int? age;
  final String? imagePath;
  final List<Map<String, dynamic>> circles;
  final List<Map<String, dynamic>> availableCircles;

  const UserSummary({
    this.id,
    this.name = '',
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.phone = '',
    this.parentName = '',
    this.role = '',
    this.isActive = true,
    this.dateOfJoin = '',
    this.age,
    this.imagePath,
    this.circles = const <Map<String, dynamic>>[],
    this.availableCircles = const <Map<String, dynamic>>[],
  });

  const UserSummary.empty()
      : id = null,
        name = '',
        firstName = '',
        lastName = '',
        email = '',
        phone = '',
        parentName = '',
        role = '',
        isActive = true,
        dateOfJoin = '',
        age = null,
        imagePath = null,
        circles = const <Map<String, dynamic>>[],
        availableCircles = const <Map<String, dynamic>>[];

  bool get hasId => id != null && id!.trim().isNotEmpty;

  /// Prefer explicit first/last names, then a stored display name, then split
  /// a combined `name` value so every screen renders one consistent label.
  String get displayName {
    final joined = '$firstName $lastName'.trim();
    if (joined.isNotEmpty) return joined;
    return name.trim();
  }

  String get status =>
      isActive ? AppStrings.statusActive : AppStrings.statusInactive;

  factory UserSummary.fromJson(Map<String, dynamic> json) {
    final nested = jsonObject(json, [
      'data',
      'result',
      'user',
      'account',
      'student',
      'teacher',
    ]);
    final source = nested.isEmpty ? json : <String, dynamic>{...nested, ...json};

    final rawName = jsonString(source, ['name', 'fullName', 'full_name']);
    var firstName = jsonString(source, ['firstName', 'first_name']);
    var lastName = jsonString(source, ['lastName', 'last_name']);
    if (firstName.isEmpty && rawName.isNotEmpty) {
      final parts = rawName.trim().split(RegExp(r'\s+'));
      firstName = parts.first;
      if (parts.length > 1) lastName = parts.skip(1).join(' ');
    }

    final rawId = jsonString(source, [
      'id',
      'userId',
      'user_id',
      'studentId',
      'student_id',
      'teacherId',
      'teacher_id',
      'adminId',
      'admin_id',
    ]);

    final rawAge = jsonString(source, ['age', 'studentAge', 'student_age']);
    final rawImage = jsonString(source, [
      'image',
      'imageUrl',
      'image_url',
      'photo',
      'avatar',
      'imagePath',
    ]).trim();

    return UserSummary(
      id: rawId.trim().isEmpty ? null : rawId.trim(),
      name: rawName,
      firstName: firstName,
      lastName: lastName,
      email: jsonString(source, ['email']),
      phone: jsonString(source, ['phone', 'phoneNumber', 'phone_number']),
      parentName: jsonString(source, [
        'parentName',
        'parent_name',
        'guardianName',
        'guardian_name',
      ]),
      role: jsonString(source, [
        'role',
        'userType',
        'user_type',
        'userRole',
        'user_role',
        'jobTitle',
        'job_title',
      ]),
      isActive: jsonBool(
        source,
        ['isActive', 'is_active', 'enabled'],
        fallback: true,
      ),
      dateOfJoin: displayDate(
        jsonString(source, [
          'dateOfJoin',
          'date_of_join',
          'createdAt',
          'created_at',
          'enrolledAt',
          'enrolled_at',
          'joinedAt',
          'joined_at',
        ]),
      ),
      age: int.tryParse(rawAge),
      imagePath: rawImage.isEmpty ? null : rawImage,
      circles: jsonList(source, ['circles', 'enrolledCircles']),
      availableCircles: jsonList(source, ['availableCircles']),
    );
  }

  String get circleSignature => circles
      .map((circle) => jsonString(circle, ['id', 'circleId', 'circle_id']))
      .where((value) => value.isNotEmpty)
      .join('|');

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'parentName': parentName,
      'role': role,
      'isActive': isActive,
      'dateOfJoin': dateOfJoin,
      'age': age,
      'imagePath': imagePath,
      'circles': circles,
      'availableCircles': availableCircles,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        firstName,
        lastName,
        email,
        phone,
        parentName,
        role,
        isActive,
        dateOfJoin,
        age,
        imagePath,
        circleSignature,
      ];
}
