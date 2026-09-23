class OnboardingState {
  final int pageIndex;
  final bool isLastPage;

  const OnboardingState({required this.pageIndex, required this.isLastPage});

  factory OnboardingState.initial() {
    return const OnboardingState(pageIndex: 0, isLastPage: false);
  }

  OnboardingState copyWith({int? pageIndex, bool? isLastPage}) {
    return OnboardingState(
      pageIndex: pageIndex ?? this.pageIndex,
      isLastPage: isLastPage ?? this.isLastPage,
    );
  }
}
