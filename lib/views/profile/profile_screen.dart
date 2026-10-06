import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/theme_bloc/theme_bloc.dart';
import '../../core/theme/theme_bloc/theme_event.dart';
import '../../core/theme/theme_bloc/theme_state.dart';
import '../../cubits/profile/profile_cubit.dart';
import '../../cubits/profile/profile_state.dart';
import '../../models/child_model.dart';
import '../shared/widgets/app_header_bar.dart';
import '../shared/widgets/background_scaffold.dart';
import 'widgets/child_switch_tile.dart';
import 'widgets/parent_info_card.dart';
import 'widgets/profile_menu_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ProfileStatus.loggedOut) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/login', (route) => false);
        } else if (state.status == ProfileStatus.childChanged &&
            state.selectedChild != null) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/home',
            (route) => false,
            arguments: state.selectedChild,
          );
        }
      },
      child: BackgroundScaffold(
        showBackground: true,
        child: Column(
          children: [
            const AppHeaderBar(
              title: AppStrings.profileScreenTitle,
              centerTitle: true,
            ),
            Expanded(
              child: BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(AppDimensions.p16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ParentInfoCard(parent: state.parent),
                        const SizedBox(height: AppDimensions.p16),
                        _ChildrenCard(
                          children: state.children,
                          selectedChildId: state.selectedChild?.id,
                        ),

                        const SizedBox(height: AppDimensions.p24),
                        _SectionTitle(label: AppStrings.settingsSection),
                        const SizedBox(height: AppDimensions.p12),
                        const _ThemeToggleTile(),

                        const SizedBox(height: AppDimensions.p16),
                        ProfileMenuTile(
                          icon: Icons.logout_rounded,
                          title: AppStrings.logout,
                          isDestructive: true,
                          onTap: () => _confirmLogout(context),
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppStrings.logoutConfirmTitle),
          content: const Text(AppStrings.logoutConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(AppStrings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                AppStrings.logout,
                style: TextStyle(color: AppColors.errorText),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout ?? false) {
      await cubit.logout();
    }
  }
}

class _ChildrenCard extends StatelessWidget {
  final List<ChildModel> children;
  final String? selectedChildId;

  const _ChildrenCard({required this.children, required this.selectedChildId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.childrenSection,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
          ),
        ),

        const SizedBox(height: AppDimensions.p12),
        ...children.map(
          (child) => ChildSwitchTile(
            child: child,
            isSelected: child.id == selectedChildId,
            onTap: () => context.read<ProfileCubit>().switchChild(child),
          ),
        ),
      ],
    );
  }
}

class _ThemeToggleTile extends StatelessWidget {
  const _ThemeToggleTile();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState.themeMode == ThemeMode.dark;

        return ProfileMenuTile(
          icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
          title: AppStrings.darkMode,
          subtitle: AppStrings.darkModeSubtitle,
          onTap: () => context.read<ThemeBloc>().add(ToggleThemeEvent()),
          trailing: Switch(
            value: isDark,
            onChanged: (_) => context.read<ThemeBloc>().add(ToggleThemeEvent()),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;

  const _SectionTitle({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
      ),
    );
  }
}
