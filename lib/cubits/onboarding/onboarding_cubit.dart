import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/storage_service.dart';
import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final int totalPages;
  final StorageService? _storageService;

  OnboardingCubit({required this.totalPages, StorageService? storageService})
      : _storageService = storageService,
        super(OnboardingState.initial());

  void pageChanged(int index) {
    emit(state.copyWith(pageIndex: index, isLastPage: index == totalPages - 1));
  }

  void nextPageRequested() {
    if (state.pageIndex < totalPages - 1) {
      pageChanged(state.pageIndex + 1);
    }
  }

  Future<void> completeOnboarding() async {
    if (_storageService != null) {
      await _storageService.setOnboardingSeen();
    }
  }
}
