import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_masjid/views/Notification/NotificationsScreen.dart';
import 'package:my_masjid/views/home/widgets/announcement_card.dart';
import 'package:my_masjid/views/notes/NotesScreen.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/home/home_cubit.dart';
import '../../cubits/home/home_state.dart';
import '../shared/widgets/background_scaffold.dart';
import 'widgets/course_card.dart';
import 'widgets/home_header.dart';
import 'widgets/progress_card.dart';
import 'widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      showBackground: true,
      resizeToAvoidBottomInset: false,
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state.status == HomeStatus.loading || state.data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = state.data!;
          final currentChild = state.selectedChild;

          return Column(
            children: [
              // In your HomeScreen, update the HomeHeader:
              HomeHeader(
                childName: currentChild?.name ?? data.childName,
                avatarPath: currentChild?.avatarPath ?? data.avatarPath,
                onNotificationTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                },
                onNotesTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotesScreen()),
                  );
                },
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.p16,
                    vertical: AppDimensions.p12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: AppStrings.progress),
                      const SizedBox(height: AppDimensions.p16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ProgressCard(task: data.recentRecitation),
                          ),
                          const SizedBox(width: AppDimensions.p12),
                          Expanded(
                            child: ProgressCard(task: data.currentHomework),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.p20),
                      SectionHeader(
                        title: AppStrings.activeCoursesTab,
                        onSeeAllTap: () {
                          Navigator.pushNamed(context, '/courses');
                        },
                      ),
                      const SizedBox(height: AppDimensions.p16),
                      SizedBox(
                        height: 210,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: data.activeCourses.length,
                          itemBuilder: (context, index) {
                            return CourseCard(
                              course: data.activeCourses[index],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppDimensions.p20),
                      SectionHeader(
                        title: AppStrings.latestAnnouncements,
                        onSeeAllTap: () {},
                      ),
                      const SizedBox(height: AppDimensions.p16),
                      ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: data.recentAnnouncements.length,
                        itemBuilder: (context, index) {
                          return AnnouncementCard(
                            announcement: data.recentAnnouncements[index],
                          );
                        },
                      ),
                      const SizedBox(height: AppDimensions.p16),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
