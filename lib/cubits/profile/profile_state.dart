import 'package:equatable/equatable.dart';

import '../../models/child_model.dart';
import '../../models/parent_model.dart';

enum ProfileStatus { initial, loading, success, childChanged, loggedOut }

class ProfileState extends Equatable {
  final ProfileStatus status;
  final ParentModel parent;
  final List<ChildModel> children;
  final ChildModel? selectedChild;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.parent = const ParentModel(
      name: '',
      email: '',
      registrationDate: '',
    ),
    this.children = const [],
    this.selectedChild,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    ParentModel? parent,
    List<ChildModel>? children,
    ChildModel? selectedChild,
  }) {
    return ProfileState(
      status: status ?? this.status,
      parent: parent ?? this.parent,
      children: children ?? this.children,
      selectedChild: selectedChild ?? this.selectedChild,
    );
  }

  @override
  List<Object?> get props => [status, parent, children, selectedChild];
}
