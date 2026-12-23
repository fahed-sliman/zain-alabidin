import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/teacher/teacher_navigation_cubit.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/notification_model.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_date_badge.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';

class TeacherNotificationsScreen extends StatefulWidget {
  const TeacherNotificationsScreen({super.key});

  @override
  State<TeacherNotificationsScreen> createState() =>
      _TeacherNotificationsScreenState();
}

class _TeacherNotificationsScreenState
    extends State<TeacherNotificationsScreen> {
  bool _isLoading = true;
  List<NotificationModel> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final items = await getIt<TeacherRepository>().fetchNotifications();
    if (!mounted) return;
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.notificationsTitle,
      onBack: () => Navigator.of(context).pop(),
      body: _isLoading
          ? const AppLoading()
          : RefreshIndicator(
              onRefresh: _load,
              child: _items.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      children: const [
                        SizedBox(height: 320),
                        AppEmptyState(
                          message: 'لا توجد إشعارات',
                          icon: Icons.notifications_none_rounded,
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppDimensions.p16),
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final isAnnouncement = item.type == 'announcement';
                final iconColor = isAnnouncement
                    ? AppColors.adminGold
                    : AppColors.adminGreen;
                final bgColor = isAnnouncement
                    ? AppColors.iconGoldBg
                    : AppColors.avatarBg;
                final actionLabel = isAnnouncement
                    ? AppStrings.teacherGoToAnnouncements
                    : AppStrings.teacherViewCourse;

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
                          color: isDark ? Colors.white10 : bgColor,
                          border: Border.all(
                            color: iconColor.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          isAnnouncement
                              ? Icons.campaign_outlined
                              : Icons.menu_book_rounded,
                          color: iconColor,
                          size: 22,
                        ),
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
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textDark,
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
                              onTap: () {
                                Navigator.of(context).pop();
                                if (isAnnouncement) {
                                  context
                                      .read<TeacherNavigationCubit>()
                                      .changeTab(1);
                                }
                              },
                              child: Text(
                                actionLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.adminGreen,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.adminGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (item.createdAt.isNotEmpty) ...[
                        const SizedBox(width: AppDimensions.p8),
                        AppDateBadge(date: item.createdAt),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
    );
  }
}
