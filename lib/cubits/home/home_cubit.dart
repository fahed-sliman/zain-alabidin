import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/dashboard_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final DashboardRepository _dashboardRepository;

  HomeCubit({required DashboardRepository dashboardRepository})
    : _dashboardRepository = dashboardRepository,
      super(const HomeState());

  Future<void> loadDashboard() async {
    emit(state.copyWith(status: HomeStatus.loading, clearFailure: true));

    try {
      final dashboard = await _dashboardRepository.getStudentDashboard();
      emit(
        state.copyWith(
          status: HomeStatus.success,
          dashboard: dashboard,
          clearFailure: true,
        ),
      );
    } on AppException catch (error) {
      emit(state.copyWith(status: HomeStatus.failure, failure: error.failure));
    } catch (_) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          failure: const Failure(AppStrings.homeFailed),
        ),
      );
    }
  }
}
