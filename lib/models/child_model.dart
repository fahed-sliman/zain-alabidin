import 'package:equatable/equatable.dart';

import '../core/constants/app_assets.dart';

class ChildModel extends Equatable {
  final String id;
  final String name;
  final String avatarPath;
  final bool isActive;
  final String level;

  const ChildModel({
    required this.id,
    required this.name,
    required this.avatarPath,
    required this.isActive,
    this.level = '',
  });

  /// Placeholder children used until the children API is connected.
  static const List<ChildModel> mockChildren = [
    ChildModel(
      id: '1',
      name: 'أحمد السعيد',
      avatarPath: AppAssets.childAvatar,
      isActive: true,
      level: 'الصف الرابع الابتدائي',
    ),
    ChildModel(
      id: '2',
      name: 'عبد الرحمن السعيد',
      avatarPath: AppAssets.childAvatar,
      isActive: false,
      level: 'الصف الثاني الإعدادي',
    ),
  ];

  /// Resolves a persisted [id] back to a child so the session can be restored
  /// on launch, when the full child object was not stored.
  static ChildModel? mockById(String id) {
    for (final child in mockChildren) {
      if (child.id == id) return child;
    }
    return null;
  }

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      avatarPath: json['avatar_path'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? false,
      level: json['level'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar_path': avatarPath,
      'is_active': isActive,
      'level': level,
    };
  }

  @override
  List<Object?> get props => [id, name, avatarPath, isActive, level];
}
