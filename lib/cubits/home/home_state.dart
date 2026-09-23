import 'package:equatable/equatable.dart';
import '../../models/child_model.dart';
import '../../models/dashboard_model.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final DashboardData? data;
  final ChildModel? selectedChild;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.data,
    this.selectedChild,
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    DashboardData? data,
    ChildModel? selectedChild,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      data: data ?? this.data,
      selectedChild: selectedChild ?? this.selectedChild,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, data, selectedChild, errorMessage];
}