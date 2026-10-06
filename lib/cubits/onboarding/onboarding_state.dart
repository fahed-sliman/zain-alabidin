import 'package:equatable/equatable.dart';

class OnboardingState extends Equatable {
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

  @override
  List<Object?> get props => [pageIndex, isLastPage];
}
