import 'package:equatable/equatable.dart';

import '../../core/constants/app_strings.dart';
import '../user_summary.dart';

class AdminSupervisor extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final bool isActive;

  const AdminSupervisor({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.role = '',
    this.isActive = true,
  });

  factory AdminSupervisor.fromJson(Map<String, dynamic> json) {
    return AdminSupervisor.fromUser(UserSummary.fromJson(json));
  }

  factory AdminSupervisor.fromUser(UserSummary user) {
    return AdminSupervisor(
      id: user.id ?? '',
      name: user.displayName.isEmpty ? user.name : user.displayName,
      email: user.email,
      phone: user.phone,
      role: user.role,
      isActive: user.isActive,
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
    };
  }

  String get status =>
      isActive ? AppStrings.statusActive : AppStrings.statusInactive;

  bool get hasId => id.trim().isNotEmpty;

  @override
  List<Object?> get props => [id, name, email, phone, role, isActive];
}
