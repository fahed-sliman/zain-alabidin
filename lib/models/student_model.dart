import 'package:equatable/equatable.dart';

import '../core/constants/app_assets.dart';
import '../core/utils/initials.dart';
import 'user_summary.dart';

/// A child as the backend knows them (`/users/students`).
///
/// The API returns `firstName`/`lastName`; the app shows them joined via
/// [displayName]. When [imageUrl] is empty, views fall back to [initials].
class StudentModel extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String imageUrl;
  final bool isActive;

  const StudentModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.imageUrl = '',
    this.isActive = false,
  });

  const StudentModel.empty()
    : id = '',
      firstName = '',
      lastName = '',
      imageUrl = '',
      isActive = false;

  String get displayName {
    final joined = '$firstName $lastName'.trim();
    return joined.isEmpty ? firstName : joined;
  }

  String get initials => nameInitials(displayName);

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
      imageUrl: user.imagePath ?? '',
      isActive: user.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'imageUrl': imageUrl,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [id, firstName, lastName, imageUrl, isActive];
}
