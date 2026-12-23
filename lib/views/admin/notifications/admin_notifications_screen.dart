import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_data_cubit.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../models/notification_model.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_date_badge.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';

class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminDataCubit<NotificationModel>>(
      create: (_) => AdminDataCubit<NotificationModel>(
        fetch: () => getIt<AdminReadRepository>().fetchNotifications(),
      )..load(),
      child: const _AdminNotificationsView(),
    );
  }
}

class _AdminNotificationsView extends StatelessWidget {
  const _AdminNotificationsView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = context.watch<AdminDataCubit<NotificationModel>>().state;

    return AppScreenScaffold(
      title: AppStrings.notificationsTitle,
      onBack: () => Navigator.of(context).pop(),
      body: _buildBody(context, state, isDark),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AdminDataState<NotificationModel> state,
    bool isDark,
  ) {
    if (state.status == AdminDataStatus.loading ||
        state.status == AdminDataStatus.initial) {
      return const AppLoading();
    }
    if (state.status == AdminDataStatus.failure) {
      return AppErrorState(
        message: state.failure?.message ?? 'تعذر تحميل الإشعارات',
        onRetry: () =>
            context.read<AdminDataCubit<NotificationModel>>().load(),
      );
    }
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () =>
            context.read<AdminDataCubit<NotificationModel>>().load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          children: const [
            SizedBox(height: 320),
            AppEmptyState(
              message: 'لا توجد إشعارات',
              icon: Icons.notifications_none_rounded,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<AdminDataCubit<NotificationModel>>().load(),
      child: ListView.builder(
        padding: const EdgeInsets.all(AppDimensions.p16),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        itemCount: state.items.length,
        itemBuilder: (context, index) {
          final item = state.items[index];
          final style = _styleFor(item.type, isDark);
          return AppCard(
            margin: const EdgeInsets.only(bottom: AppDimensions.p12),
            padding: const EdgeInsets.all(AppDimensions.p16),
            borderRadius: AppDimensions.radiusXL,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? Colors.white10 : style.backgroundColor,
                    border: Border.all(
                      color: style.iconColor.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(style.icon, color: style.iconColor, size: 22),
                ),
                const SizedBox(width: AppDimensions.p12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.body,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.textMutedDark
                              : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Text(
                          style.actionLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.primaryLight
                                : AppColors.primary,
                            decoration: TextDecoration.underline,
                            decorationColor: isDark
                                ? AppColors.primaryLight
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimensions.p8),
                AppDateBadge(date: item.date),
              ],
            ),
          );
        },
      ),
    );
  }

  _NotificationStyle _styleFor(String type, bool isDark) {
    final normalized = type.toLowerCase();
    final primaryIcon = isDark ? AppColors.primaryLight : AppColors.primary;
    if (normalized.contains('announcement') ||
        normalized.contains('إعلان')) {
      return const _NotificationStyle(
        icon: Icons.campaign_outlined,
        iconColor: AppColors.accentGold,
        backgroundColor: AppColors.iconGoldBg,
        actionLabel: 'الانتقال إلى الإعلانات',
      );
    }
    if (normalized.contains('course') || normalized.contains('دورة')) {
      return _NotificationStyle(
        icon: Icons.menu_book_outlined,
        iconColor: primaryIcon,
        backgroundColor: AppColors.avatarBg,
        actionLabel: 'عرض الدورة',
      );
    }
    return _NotificationStyle(
      icon: Icons.notifications_none_rounded,
      iconColor: primaryIcon,
      backgroundColor: AppColors.avatarBg,
      actionLabel: 'عرض التفاصيل',
    );
  }
}

class _NotificationStyle {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String actionLabel;

  const _NotificationStyle({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.actionLabel,
  });
}
