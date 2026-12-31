import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/dashboard_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final DashboardRepository _dashboardRepository;
  final StorageService? _storageService;
  final AuthService? _authService;

  HomeCubit({
    required DashboardRepository dashboardRepository,
    StorageService? storageService,
    AuthService? authService,
  }) : _dashboardRepository = dashboardRepository,
       _storageService = storageService,
       _authService = authService,
       super(
         HomeState(
           cachedStudentName: _initialCachedName(storageService, authService),
         ),
       );

  static String _initialCachedName(
    StorageService? storageService,
    AuthService? authService,
  ) {
    final fromStorage = (storageService?.cachedStudentName ?? '').trim();
    if (fromStorage.isNotEmpty) return fromStorage;
    return '';
  }

  Future<void> loadDashboard() async {
    emit(state.copyWith(status: HomeStatus.loading, clearFailure: true));

    try {
      final dashboard = await _dashboardRepository.getStudentDashboard();
      if (isClosed) return;
      final name = dashboard.studentName.trim();
      final existingCached =
          (await _authService?.readStudentName())?.trim() ??
          (_storageService?.cachedStudentName ?? '').trim();
      if (isClosed) return;
      final useName = name.isNotEmpty ? name : existingCached;
      if (useName.isNotEmpty) {
        await _storageService?.setCachedStudentName(useName);
        await _authService?.writeStudentName(useName);
        if (isClosed) return;
      }
      emit(
        state.copyWith(
          status: HomeStatus.success,
          dashboard: dashboard,
          clearFailure: true,
          cachedStudentName: useName.isNotEmpty ? useName : state.cachedStudentName,
        ),
      );
    } on AppException catch (error) {
      final cached = (await _authService?.readStudentName())?.trim() ?? '';
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          failure: error.failure,
          cachedStudentName:
              cached.isNotEmpty ? cached : state.cachedStudentName,
        ),
      );
    } catch (_) {
      final cached = (await _authService?.readStudentName())?.trim() ?? '';
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          failure: const Failure(AppStrings.homeFailed),
          cachedStudentName:
              cached.isNotEmpty ? cached : state.cachedStudentName,
        ),
      );
    }
  }
}
