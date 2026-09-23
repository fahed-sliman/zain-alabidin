import 'package:equatable/equatable.dart';
import '../../models/child_model.dart';

enum SelectChildStatus { initial, loading, success, selected, failure }

class SelectChildState extends Equatable {
  final List<ChildModel> children;
  final SelectChildStatus status;
  final ChildModel? selectedChild;

  const SelectChildState({
    this.children = const [],
    this.status = SelectChildStatus.initial,
    this.selectedChild,
  });

  SelectChildState copyWith({
    List<ChildModel>? children,
    SelectChildStatus? status,
    ChildModel? selectedChild,
  }) {
    return SelectChildState(
      children: children ?? this.children,
      status: status ?? this.status,
      selectedChild: selectedChild ?? this.selectedChild,
    );
  }

  @override
  List<Object?> get props => [children, status, selectedChild];
}