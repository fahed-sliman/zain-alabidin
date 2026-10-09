import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/navigation/navigation_cubit.dart';
import 'package:my_masjid/cubits/onboarding/onboarding_cubit.dart';
import 'package:my_masjid/cubits/onboarding/onboarding_state.dart';

import '../support/fakes.dart';

void main() {
  group('NavigationCubit', () {
    test('starts on the first tab and changes on request', () {
      final cubit = NavigationCubit();
      addTearDown(cubit.close);

      expect(cubit.state, 0);
      cubit.changeTab(3);
      expect(cubit.state, 3);
    });
  });

  group('OnboardingCubit', () {
    test('pageChanged tracks the last page', () {
      final cubit = OnboardingCubit(totalPages: 3);
      addTearDown(cubit.close);

      expect(cubit.state.pageIndex, 0);
      expect(cubit.state.isLastPage, isFalse);

      cubit.pageChanged(2);
      expect(cubit.state.pageIndex, 2);
      expect(cubit.state.isLastPage, isTrue);
    });

    test('nextPageRequested advances without overshooting', () {
      final cubit = OnboardingCubit(totalPages: 2);
      addTearDown(cubit.close);

      cubit.nextPageRequested();
      expect(cubit.state.pageIndex, 1);

      cubit.nextPageRequested();
      expect(cubit.state.pageIndex, 1);
    });

    test('completeOnboarding marks it seen in storage', () async {
      final storage = await createStorageService();
      final cubit = OnboardingCubit(totalPages: 3, storageService: storage);
      addTearDown(cubit.close);

      expect(storage.showOnboarding, isTrue);
      await cubit.completeOnboarding();
      expect(storage.showOnboarding, isFalse);
    });

    test('completeOnboarding is safe without storage', () async {
      final cubit = OnboardingCubit(totalPages: 3);
      addTearDown(cubit.close);

      await expectLater(cubit.completeOnboarding(), completes);
    });

    test('the initial state is on the first page', () {
      expect(
        OnboardingState.initial(),
        const OnboardingState(pageIndex: 0, isLastPage: false),
      );
    });
  });
}
