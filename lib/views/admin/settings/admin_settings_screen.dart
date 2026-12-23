import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/app_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_settings_cubit.dart';
import '../../profile/widgets/theme_toggle_tile.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_confirm_dialog.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_menu_tile.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../shared/widgets/app_section_title.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<AdminSettingsCubit, AdminSettingsState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == AdminSettingsStatus.loggedOut) {
          final navigator = appNavigatorKey.currentState ?? Navigator.of(context);
          navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
        }
      },
      child: AppScreenScaffold(
        title: AppStrings.profileScreenTitle,
        onBack: () => Navigator.of(context).pop(),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppDimensions.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account info card — values come from /users/get_current_user.
              BlocBuilder<AdminSettingsCubit, AdminSettingsState>(
                buildWhen: (previous, current) =>
                    previous.user != current.user ||
                    previous.profileStatus != current.profileStatus,
                builder: (context, state) {
                  return AppCard(
                    padding: const EdgeInsets.all(AppDimensions.p16),
                    borderRadius: AppDimensions.radius2XL,
                    child: _AccountInfo(state: state, isDark: isDark),
                  );
                },
              ),
              const SizedBox(height: AppDimensions.p24),

              // Settings Section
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
              BlocBuilder<AdminSettingsCubit, AdminSettingsState>(
                buildWhen: (p, c) => p.status != c.status,
                builder: (context, state) {
                  final loading = state.status == AdminSettingsStatus.loggingOut;
                  return AppMenuTile(
                    icon: loading ? Icons.hourglass_top_rounded : Icons.logout_rounded,
                    title: loading ? AppStrings.loading : AppStrings.logout,
                    isDestructive: true,
                    onTap: loading ? null : () => _confirmLogout(context),
                  );
                },
              ),
              const SizedBox(height: AppDimensions.p24),
              Center(
                child: Text(
                  AppStrings.adminTitle,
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
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final cubit = context.read<AdminSettingsCubit>();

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

class _AccountInfo extends StatelessWidget {
  final AdminSettingsState state;
  final bool isDark;

  const _AccountInfo({required this.state, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (state.profileStatus == AdminSettingsProfileStatus.loading ||
        state.profileStatus == AdminSettingsProfileStatus.initial) {
      return const SizedBox(
        height: 80,
        child: AppLoading.center(),
      );
    }

    if (state.profileStatus == AdminSettingsProfileStatus.failure) {
      return _InfoFailure(
        message: state.failure?.message,
        onRetry: () => context.read<AdminSettingsCubit>().loadProfile(),
      );
    }

    final user = state.user;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.accountInfo,
          style: TextStyle(
            color: isDark ? AppColors.accentGold : AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: AppDimensions.p14),
        _InfoRow(
          label: AppStrings.adminNameLabel,
          value: user.displayName,
          isDark: isDark,
        ),
        const SizedBox(height: AppDimensions.p12),
        Divider(
          height: 1,
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        const SizedBox(height: AppDimensions.p12),
        _InfoRow(
          label: AppStrings.emailLabel,
          value: user.email,
          isDark: isDark,
        ),
        const SizedBox(height: AppDimensions.p12),
        Divider(
          height: 1,
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        const SizedBox(height: AppDimensions.p12),
        _InfoRow(
          label: AppStrings.registrationDate,
          value: user.dateOfJoin,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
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
            value.isEmpty ? '-' : value,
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

class _InfoFailure extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _InfoFailure({this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AppErrorState(message: message, onRetry: onRetry);
  }
}
