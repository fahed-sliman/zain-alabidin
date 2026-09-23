import 'package:equatable/equatable.dart';

class ChildModel extends Equatable {
  final String id;
  final String name;
  final String avatarPath;
  final bool isActive;

  const ChildModel({
    required this.id,
    required this.name,
    required this.avatarPath,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, name, avatarPath, isActive];
}