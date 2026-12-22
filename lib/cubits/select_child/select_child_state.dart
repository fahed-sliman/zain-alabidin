import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/student_model.dart';

enum SelectChildStatus { initial,empty , loading, success, selected, failure }

class SelectChildState extends Equatable {
  final List<StudentModel> children;
  final SelectChildStatus status;
  final StudentModel? selectedChild;
  final Failure? failure;

  const SelectChildState({
    this.children = const [],
    this.status = SelectChildStatus.initial,
    this.selectedChild,
    this.failure,
  });

  SelectChildState copyWith({
    List<StudentModel>? children,
    SelectChildStatus? status,
    StudentModel? selectedChild,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return SelectChildState(
      children: children ?? this.children,
      status: status ?? this.status,
      selectedChild: selectedChild ?? this.selectedChild,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [children, status, selectedChild, failure];
}
