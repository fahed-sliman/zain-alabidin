import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../../app/app_router.dart';
import '../../core/services/storage_service.dart';
import '../../cubits/onboarding/onboarding_cubit.dart';
import '../../cubits/onboarding/onboarding_state.dart';
import '../../models/onboarding_model.dart';
import 'widgets/onboarding_controls.dart';
import 'widgets/onboarding_page_item.dart';
import 'widgets/onboarding_skip_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding(BuildContext context) async {
    await context.read<OnboardingCubit>().completeOnboarding();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final items = OnboardingModel.items;

    return BlocProvider(
      create: (context) => OnboardingCubit(
        totalPages: items.length,
        storageService: context.read<StorageService>(),
      ),
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: SafeArea(
              child: BlocConsumer<OnboardingCubit, OnboardingState>(
                listener: (context, state) {
                  _pageController.animateToPage(
                    state.pageIndex,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                builder: (context, state) {
                  return Column(
                    children: [
                      OnboardingSkipButton(
                        onPressed: () => _finishOnboarding(context),
                      ),
                      Expanded(
                        flex: 4,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: items.length,
                          onPageChanged: (index) {
                            context.read<OnboardingCubit>().pageChanged(index);
                          },
                          itemBuilder: (context, index) {
                            return OnboardingPageItem(
                              item: items[index],
                              isDark: isDark,
                            );
                          },
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: OnboardingControls(
                          isLastPage: state.isLastPage,
                          currentPageIndex: state.pageIndex,
                          totalItems: items.length,
                          isDark: isDark,
                          onActionPressed: () {
                            if (state.isLastPage) {
                              _finishOnboarding(context);
                            } else {
                              context
                                  .read<OnboardingCubit>()
                                  .nextPageRequested();
                            }
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
