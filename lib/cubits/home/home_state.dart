import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/student_dashboard.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final StudentDashboard dashboard;
  final Failure? failure;
  final String cachedStudentName;

  const HomeState({
    this.status = HomeStatus.initial,
    this.dashboard = const StudentDashboard.empty(),
    this.failure,
    this.cachedStudentName = '',
  });

  String get displayStudentName {
    final fromApi = dashboard.studentName.trim();
    final cached = cachedStudentName.trim();
    if (fromApi.isNotEmpty) return fromApi;
    return cached;
  }

  HomeState copyWith({
    HomeStatus? status,
    StudentDashboard? dashboard,
    Failure? failure,
    bool clearFailure = false,
    String? cachedStudentName,
  }) {
    return HomeState(
      status: status ?? this.status,
      dashboard: dashboard ?? this.dashboard,
      failure: clearFailure ? null : failure ?? this.failure,
      cachedStudentName: cachedStudentName ?? this.cachedStudentName,
    );
  }

  @override
  List<Object?> get props => [status, dashboard, failure, cachedStudentName];
}
