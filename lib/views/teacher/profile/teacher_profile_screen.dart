import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/app_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/teacher/teacher_profile_cubit.dart';
import '../../profile/widgets/theme_toggle_tile.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_confirm_dialog.dart';
import '../../shared/widgets/app_menu_tile.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../shared/widgets/app_section_title.dart';

class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<TeacherProfileCubit, TeacherProfileState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == TeacherProfileStatus.loggedOut) {
          appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
            AppRoutes.login,
            (route) => false,
          );
        }
      },
      child: BlocBuilder<TeacherProfileCubit, TeacherProfileState>(
        builder: (context, state) {
          final teacherName = (state.profile?.name ?? '').trim().isNotEmpty
              ? state.profile!.name
              : AppStrings.teacherRoleLabel;
          final teacherEmail = (state.profile?.email ?? '').trim().isNotEmpty
              ? state.profile!.email
              : '-';

          return AppScreenScaffold(
            title: AppStrings.profileScreenTitle,
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(AppDimensions.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(AppDimensions.p16),
                    borderRadius: AppDimensions.radius2XL,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          AppStrings.accountInfo,
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.p14),
                        _ProfileInfoRow(
                          label: AppStrings.teacherRoleLabel,
                          value: teacherName,
                          isDark: isDark,
                        ),
                        const SizedBox(height: AppDimensions.p12),
                        Divider(
                          height: 1,
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                        const SizedBox(height: AppDimensions.p12),
                        _ProfileInfoRow(
                          label: AppStrings.emailLabel,
                          value: teacherEmail,
                          isDark: isDark,
                        ),
                        const SizedBox(height: AppDimensions.p12),
                        Divider(
                          height: 1,
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                        const SizedBox(height: AppDimensions.p12),
                        _ProfileInfoRow(
                          label: AppStrings.registrationDate,
                          value: (state.profile?.dateOfJoin ?? '').trim().isNotEmpty
                              ? state.profile!.dateOfJoin
                              : '-',
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p24),
                  const AppSectionTitle.subtle(
                    title: AppStrings.settingsSection,
                  ),
                  const SizedBox(height: AppDimensions.p12),
                  const ThemeToggleTile(),
                  const SizedBox(height: AppDimensions.p12),
                  AppMenuTile(
                    icon: Icons.info_outline_rounded,
                    title: AppStrings.adminAbout,
                    subtitle: AppStrings.adminAboutSubtitle,
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: AppStrings.appName,
                        applicationVersion: '1.0.0',
                      );
                    },
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  BlocBuilder<TeacherProfileCubit, TeacherProfileState>(
                    buildWhen: (p, c) => p.isLoggingOut != c.isLoggingOut,
                    builder: (context, s) {
                      return AppMenuTile(
                        icon: s.isLoggingOut ? Icons.hourglass_top_rounded : Icons.logout_rounded,
                        title: s.isLoggingOut ? AppStrings.loading : AppStrings.logout,
                        isDestructive: true,
                        onTap: s.isLoggingOut ? null : () => _confirmLogout(context),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: AppStrings.logoutConfirmTitle,
      message: AppStrings.logoutConfirmMessage,
      confirmLabel: AppStrings.logout,
    );
    if (confirmed && context.mounted) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
      await context.read<TeacherProfileCubit>().logout();
    }
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _ProfileInfoRow({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.p8),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
