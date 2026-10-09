import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/student_dashboard.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final StudentDashboard dashboard;
  final Failure? failure;

  const HomeState({
    this.status = HomeStatus.initial,
    this.dashboard = const StudentDashboard.empty(),
    this.failure,
  });

  HomeState copyWith({
    HomeStatus? status,
    StudentDashboard? dashboard,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      dashboard: dashboard ?? this.dashboard,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, dashboard, failure];
}
