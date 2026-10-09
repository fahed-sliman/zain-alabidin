import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import 'app_state.dart';

class AppCubit extends Cubit<AppState> {
  final StorageService _storageService;
  final AuthService _authService;

  AppCubit({
    required StorageService storageService,
    required AuthService authService,
  }) : _storageService = storageService,
       _authService = authService,
       super(AppInitialState());

  Future<void> checkInitialRoute() async {
    await Future.delayed(const Duration(milliseconds: 1500));

    if (_storageService.showOnboarding) {
      emit(AppNavigateToOnboarding());
      return;
    }

    if (!await _authService.isAuthenticated()) {
      emit(AppNavigateToLogin());
      return;
    }

    final childId = await _authService.readStudentId();
    if (childId != null && childId.isNotEmpty) {
      emit(AppNavigateToHome(childId));
    } else {
      emit(AppNavigateToSelectChild());
    }
  }
}
