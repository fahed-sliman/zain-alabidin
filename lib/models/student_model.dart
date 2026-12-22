import 'package:equatable/equatable.dart';

import '../core/constants/app_assets.dart';
import 'user_summary.dart';

/// A child as the backend knows them (`/users/students`).
///
/// The API returns `firstName`/`lastName`; the app shows them joined via
/// [displayName]. Avatars are a local asset — the endpoint has no image.
class StudentModel extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final bool isActive;

  const StudentModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.isActive = false,
  });

  const StudentModel.empty()
    : id = '',
      firstName = '',
      lastName = '',
      isActive = false;

  String get displayName {
    final joined = '$firstName $lastName'.trim();
    return joined.isEmpty ? firstName : joined;
  }

  String get avatarPath => AppAssets.childAvatar;

  bool get hasId => id.trim().isNotEmpty;

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel.fromUser(UserSummary.fromJson(json));
  }

  factory StudentModel.fromUser(UserSummary user) {
    return StudentModel(
      id: user.id ?? '',
      firstName: user.firstName,
      lastName: user.lastName,
      isActive: user.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [id, firstName, lastName, isActive];
}
