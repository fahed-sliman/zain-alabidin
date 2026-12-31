import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_masjid/cubits/navigation/navigation_cubit.dart';

import '../../app/app_router.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/home/home_cubit.dart';
import '../../cubits/home/home_state.dart';
import '../../cubits/notifications/notifications_cubit.dart';
import '../announcements/announcement_detail_screen.dart';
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
import 'widgets/progress_empty_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openNotifications(BuildContext context) {
    final navCubit = context.read<NavigationCubit>();
    final notifCubit = context.read<NotificationsCubit>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<NavigationCubit>.value(value: navCubit),
            BlocProvider<NotificationsCubit>.value(value: notifCubit),
          ],
          child: const NotificationsScreen(),
        ),
      ),
    );
  }

  void _openNotes(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotesScreen()),
    );
  }

  void _openAnnouncements(BuildContext context, int index) {
    context.read<NavigationCubit>().changeTab(index);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final dashboard = state.dashboard;
        final headerName = state.displayStudentName.isNotEmpty
            ? state.displayStudentName
            : dashboard.studentName;

        final unreadCount =
            context.watch<NotificationsCubit>().state.unreadCount;

        if (state.status == HomeStatus.loading ||
            state.status == HomeStatus.initial) {
          return AppScreenScaffold(
            header: HomeHeader(
              childName: headerName,
              avatarPath: dashboard.avatarPath,
              imageUrl: dashboard.imageUrl,
              onNotificationTap: () => _openNotifications(context),
              onNotesTap: () => _openNotes(context),
              hasUnreadNotifications: unreadCount > 0,
              unreadCount: unreadCount,
            ),
            body: const AppLoading(),
          );
        }
        if (state.status == HomeStatus.failure) {
          return AppScreenScaffold(
            header: HomeHeader(
              childName: headerName,
              avatarPath: dashboard.avatarPath,
              imageUrl: dashboard.imageUrl,
              onNotificationTap: () => _openNotifications(context),
              onNotesTap: () => _openNotes(context),
              hasUnreadNotifications: unreadCount > 0,
              unreadCount: unreadCount,
            ),
            body: AppErrorState(
              message: state.failure?.message ?? AppStrings.homeFailed,
              onRetry: () => context.read<HomeCubit>().loadDashboard(),
            ),
          );
        }

        return AppScreenScaffold(
          resizeToAvoidBottomInset: false,
          header: HomeHeader(
            childName: headerName,
            avatarPath: dashboard.avatarPath,
            imageUrl: dashboard.imageUrl,
            onNotificationTap: () => _openNotifications(context),
            onNotesTap: () => _openNotes(context),
            hasUnreadNotifications: unreadCount > 0,
            unreadCount: unreadCount,
          ),
          // 1. إضافة RefreshIndicator لتحديث الصفحة عند السحب للأسفل
          body: RefreshIndicator(
            onRefresh: () async {
              // استدعاء دالة إعادة تحميل البيانات في الـ HomeCubit
              await context.read<HomeCubit>().loadDashboard();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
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
                        child: dashboard.hasRecitation
                            ? ProgressCard(
                                title: AppStrings.latestRecitationTitle,
                                brief: dashboard.latestRecitation,
                              )
                            : const ProgressEmptyCard(
                                title: AppStrings.latestRecitationTitle,
                                message: AppStrings.noRecitation,
                                icon: Icons.menu_book_outlined,
                              ),
                      ),
                      const SizedBox(width: AppDimensions.p12),
                      Expanded(
                        child: dashboard.hasHomework
                            ? ProgressCard(
                                title: AppStrings.homeworkTitle,
                                brief: dashboard.homeworkRecitation,
                              )
                            : const ProgressEmptyCard(
                                title: AppStrings.homeworkTitle,
                                message: AppStrings.noHomework,
                                icon: Icons.assignment_outlined,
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
                    onSeeAllTap: () => _openAnnouncements(context, 3),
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
                        final a = dashboard.announcements[index];
                        return AnnouncementCard(
                          announcement: a,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AnnouncementDetailScreen(announcement: a),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  const SizedBox(height: AppDimensions.p16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
