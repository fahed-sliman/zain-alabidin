import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/storage_service.dart';
import 'app_state.dart';

class AppCubit extends Cubit<AppState> {
  final StorageService _storageService;

  AppCubit(this._storageService) : super(AppInitialState());

  Future<void> checkInitialRoute() async {
    await Future.delayed(const Duration(milliseconds: 1500));

    if (_storageService.showOnboarding) {
      emit(AppNavigateToOnboarding());
    } else if (!_storageService.isLoggedIn) {
      emit(AppNavigateToLogin());
    } else {
      final childId = _storageService.selectedChildId;
      if (childId != null && childId.isNotEmpty) {
        emit(AppNavigateToHome(childId));
      } else {
        emit(AppNavigateToSelectChild());
      }
    }
  }
}
