import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../app/app_router.dart';
import '../../cubits/home/home_cubit.dart';
import '../../cubits/home/home_state.dart';
import '../../cubits/notifications/notifications_cubit.dart';
import '../notes/notes_screen.dart';
import '../notifications/notifications_screen.dart';
import '../shared/widgets/app_empty_state.dart';
import '../shared/widgets/app_error_state.dart';
import '../shared/widgets/app_loading.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/app_section_title.dart';
import 'widgets/announcement_card.dart';
import 'widgets/course_card.dart';
import 'widgets/home_header.dart';
import 'widgets/progress_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openNotifications(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  void _openNotes(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state.status == HomeStatus.loading ||
            state.status == HomeStatus.initial) {
          return const AppScreenScaffold(
            header: SizedBox.shrink(),
            body: AppLoading(),
          );
        }

        if (state.status == HomeStatus.failure) {
          return AppScreenScaffold(
            header: const SizedBox.shrink(),
            body: AppErrorState(
              message: state.failure?.message ?? AppStrings.homeFailed,
              onRetry: () => context.read<HomeCubit>().loadDashboard(),
            ),
          );
        }

        final dashboard = state.dashboard;

        return AppScreenScaffold(
          resizeToAvoidBottomInset: false,
          header: HomeHeader(
            childName: dashboard.studentName,
            avatarPath: dashboard.avatarPath,
            onNotificationTap: () => _openNotifications(context),
            onNotesTap: () => _openNotes(context),
            hasUnreadNotifications:
                context.watch<NotificationsCubit>().state.unreadCount > 0,
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.p16,
              vertical: AppDimensions.p12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppSectionTitle(title: AppStrings.progress),
                const SizedBox(height: AppDimensions.p16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ProgressCard(
                        title: AppStrings.latestRecitationTitle,
                        brief: dashboard.latestRecitation,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.p12),
                    Expanded(
                      child: ProgressCard(
                        title: AppStrings.homeworkTitle,
                        brief: dashboard.homeworkRecitation,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.p20),
                AppSectionTitle(
                  title: AppStrings.activeCoursesTab,
                  onSeeAllTap: () =>
                      Navigator.pushNamed(context, AppRoutes.courses),
                ),
                const SizedBox(height: AppDimensions.p16),
                if (dashboard.courses.isEmpty)
                  const AppEmptyState(
                    message: AppStrings.noCourses,
                    icon: Icons.menu_book_outlined,
                  )
                else
                  SizedBox(
                    height: 210,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: dashboard.courses.length,
                      itemBuilder: (context, index) {
                        return CourseCard(course: dashboard.courses[index]);
                      },
                    ),
                  ),
                const SizedBox(height: AppDimensions.p20),
                AppSectionTitle(
                  title: AppStrings.latestAnnouncements,
                  onSeeAllTap: () {},
                ),
                const SizedBox(height: AppDimensions.p16),
                if (dashboard.announcements.isEmpty)
                  const AppEmptyState(
                    message: AppStrings.noAnnouncements,
                    icon: Icons.campaign_outlined,
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: dashboard.announcements.length,
                    itemBuilder: (context, index) {
                      return AnnouncementCard(
                        announcement: dashboard.announcements[index],
                      );
                    },
                  ),
                const SizedBox(height: AppDimensions.p16),
              ],
            ),
          ),
        );
      },
    );
  }
}
