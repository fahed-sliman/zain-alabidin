import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/profile/profile_cubit.dart';
import '../../cubits/profile/profile_state.dart';
import '../shared/widgets/app_confirm_dialog.dart';
import '../shared/widgets/app_menu_tile.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/app_section_title.dart';
import 'widgets/children_card.dart';
import 'widgets/parent_info_card.dart';
import 'widgets/theme_toggle_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ProfileStatus.loggedOut) {
          final navigator = appNavigatorKey.currentState ?? Navigator.of(context);
          navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
        } else if (state.status == ProfileStatus.childChanged &&
            state.selectedChild != null) {
          final navigator = appNavigatorKey.currentState ?? Navigator.of(context);
          navigator.pushNamedAndRemoveUntil(
            AppRoutes.home,
            (route) => false,
            arguments: state.selectedChild,
          );
        }
      },
      child: AppScreenScaffold(
        title: AppStrings.profileScreenTitle,
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: () => context.read<ProfileCubit>().loadProfile(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.all(AppDimensions.p16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  ParentInfoCard(parent: state.parent),
                  const SizedBox(height: AppDimensions.p16),
                  ChildrenCard(
                    children: state.children,
                    selectedChildId: state.selectedChild?.id,
                  ),
                  const SizedBox(height: AppDimensions.p24),
                  const AppSectionTitle.subtle(
                    title: AppStrings.settingsSection,
                  ),
                  const SizedBox(height: AppDimensions.p12),
                  const ThemeToggleTile(),
                  const SizedBox(height: AppDimensions.p16),
                  AppMenuTile(
                    icon: state.status == ProfileStatus.loggingOut
                        ? Icons.hourglass_top_rounded
                        : Icons.logout_rounded,
                    title: state.status == ProfileStatus.loggingOut
                        ? AppStrings.loading
                        : AppStrings.logout,
                    isDestructive: true,
                    onTap: state.status == ProfileStatus.loggingOut
                        ? null
                        : () => _confirmLogout(context),
                  ),
                  const SizedBox(height: AppDimensions.p24),
                  Center(
                    child: Text(
                      AppStrings.appName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();

    final shouldLogout = await showAppConfirmDialog(
      context,
      title: AppStrings.logoutConfirmTitle,
      message: AppStrings.logoutConfirmMessage,
      confirmLabel: AppStrings.logout,
    );

    if (shouldLogout && context.mounted) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
      await cubit.logout();
    }
  }
}
