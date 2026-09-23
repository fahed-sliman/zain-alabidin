import 'package:flutter_bloc/flutter_bloc.dart';
import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final int totalPages;

  OnboardingCubit({required this.totalPages})
    : super(OnboardingState.initial());

  void pageChanged(int index) {
    emit(state.copyWith(pageIndex: index, isLastPage: index == totalPages - 1));
  }

  void nextPageRequested() {
    if (state.pageIndex < totalPages - 1) {
      pageChanged(state.pageIndex + 1);
    }
  }
}
