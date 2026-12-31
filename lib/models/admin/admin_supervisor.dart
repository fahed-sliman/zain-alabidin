import 'package:equatable/equatable.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_time_ext.dart';
import '../../core/utils/json_reader.dart';
import '../user_summary.dart';

class AdminSupervisor extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final bool isActive;
  final String joinedAt;

  const AdminSupervisor({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.role = '',
    this.isActive = true,
    this.joinedAt = '',
  });

  factory AdminSupervisor.fromJson(Map<String, dynamic> json) {
    return AdminSupervisor.fromUser(
      UserSummary.fromJson(json),
      joinedAt: displayDate(
        jsonString(json, [
          'createdAt',
          'created_at',
          'dateOfJoin',
          'date_of_join',
          'joinedAt',
          'joined_at',
        ]),
      ),
    );
  }

  factory AdminSupervisor.fromUser(
    UserSummary user, {
    String joinedAt = '',
    String createdAt = '',
  }) {
    final rawDate = [joinedAt, createdAt, user.dateOfJoin]
        .firstWhere((value) => value.trim().isNotEmpty, orElse: () => '');
    return AdminSupervisor(
      id: user.id ?? '',
      name: user.displayName.isEmpty ? user.name : user.displayName,
      email: user.email,
      phone: user.phone,
      role: user.role,
      isActive: user.isActive,
      joinedAt: displayDate(rawDate),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'isActive': isActive,
      'joinedAt': joinedAt,
    };
  }

  String get status =>
      isActive ? AppStrings.statusActive : AppStrings.statusInactive;

  String get createdAt => joinedAt;

  bool get hasId => id.trim().isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        role,
        isActive,
        joinedAt,
      ];
}
