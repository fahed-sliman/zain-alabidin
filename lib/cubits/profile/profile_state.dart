import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/parent_model.dart';
import '../../models/student_model.dart';

enum ProfileStatus {
  initial,
  loading,
  loggingOut,
  success,
  childChanged,
  loggedOut,
  failure,
}

class ProfileState extends Equatable {
  final ProfileStatus status;
  final ParentModel parent;
  final List<StudentModel> children;
  final StudentModel? selectedChild;
  final Failure? failure;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.parent = const ParentModel.empty(),
    this.children = const [],
    this.selectedChild,
    this.failure,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    ParentModel? parent,
    List<StudentModel>? children,
    StudentModel? selectedChild,
    Failure? failure,
    bool clearFailure = false,
    bool clearChild = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      parent: parent ?? this.parent,
      children: children ?? this.children,
      selectedChild: clearChild ? null : selectedChild ?? this.selectedChild,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, parent, children, selectedChild, failure];
}
