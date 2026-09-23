// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:my_masjid/views/onboarding/widgets/onboarding_skip_button.dart';
// import '../../cubits/onboarding/onboarding_cubit.dart';
// import '../../cubits/onboarding/onboarding_state.dart';
// import '../../models/onboarding_model.dart';
// import 'widgets/onboarding_controls.dart';
// import 'widgets/onboarding_page_item.dart';

// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({super.key});

//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }

// class _OnboardingScreenState extends State<OnboardingScreen> {
//   late final PageController _pageController;

//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController();
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }

//   void _navigateToLogin() {
//     Navigator.of(context).pushReplacementNamed('/login');
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final isDark = theme.brightness == Brightness.dark;
//     final items = OnboardingModel.items;

//     return BlocProvider(
//       create: (_) => OnboardingCubit(totalPages: items.length),
//       child: Scaffold(
//         body: SafeArea(
//           child: BlocConsumer<OnboardingCubit, OnboardingState>(
//             listener: (context, state) {
//               _pageController.animateToPage(
//                 state.pageIndex,
//                 duration: const Duration(milliseconds: 300),
//                 curve: Curves.easeInOut,
//               );
//             },
//             builder: (context, state) {
//               return Column(
//                 children: [
//                   OnboardingSkipButton(onPressed: _navigateToLogin),
//                   Expanded(
//                     flex: 4,
//                     child: PageView.builder(
//                       controller: _pageController,
//                       itemCount: items.length,
//                       onPageChanged: (index) {
//                         context.read<OnboardingCubit>().pageChanged(index);
//                       },
//                       itemBuilder: (context, index) {
//                         return OnboardingPageItem(
//                           item: items[index],
//                           isDark: isDark,
//                         );
//                       },
//                     ),
//                   ),
//                   Expanded(
//                     flex: 1,
//                     child: OnboardingControls(
//                       isLastPage: state.isLastPage,
//                       currentPageIndex: state.pageIndex,
//                       totalItems: items.length,
//                       isDark: isDark,
//                       onActionPressed: () {
//                         if (state.isLastPage) {
//                           _navigateToLogin();
//                         } else {
//                           context.read<OnboardingCubit>().nextPageRequested();
//                         }
//                       },
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart'; // 1. Add import
import 'package:my_masjid/views/onboarding/widgets/onboarding_skip_button.dart';
import '../../cubits/onboarding/onboarding_cubit.dart';
import '../../cubits/onboarding/onboarding_state.dart';
import '../../models/onboarding_model.dart';
import 'widgets/onboarding_controls.dart';
import 'widgets/onboarding_page_item.dart';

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

    // 2. Dismiss native splash right after the first frame completes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final items = OnboardingModel.items;

    return BlocProvider(
      create: (_) => OnboardingCubit(totalPages: items.length),
      child: Scaffold(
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
                  OnboardingSkipButton(onPressed: _navigateToLogin),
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
                          _navigateToLogin();
                        } else {
                          context.read<OnboardingCubit>().nextPageRequested();
                        }
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
