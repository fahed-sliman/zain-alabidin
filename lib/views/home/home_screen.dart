import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/home/home_cubit.dart';
import '../../cubits/home/home_state.dart';
import '../../models/child_model.dart';
import 'widgets/announcement_card.dart';
import 'widgets/course_card.dart';
import 'widgets/custom_bottom_navigation.dart';
import 'widgets/home_header.dart';
import 'widgets/progress_card.dart';
import 'widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final selectedChild =
      ModalRoute.of(context)?.settings.arguments as ChildModel?;

      if (selectedChild != null) {
        context.read<HomeCubit>().loadDashboardData(selectedChild);
      }
      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Prevents body resize issues when bottom bar or keyboard appears
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state.status == HomeStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = state.data;
          final currentChild = state.selectedChild;

          if (data == null || currentChild == null) {
            return const Center(
              child: Text('لم يتم اختيار طفل'),
            );
          }

          return SafeArea(
            bottom: false,
            child: Column(
              children: [
                // 1. Fixed Header
                HomeHeader(
                  childName: currentChild.name,
                  avatarPath: currentChild.avatarPath,
                  onNotificationTap: () {},
                  onEditTap: () {},
                ),

                // 2. Main Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section 1: Progress
                        const SectionHeader(title: 'التقدم'),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ProgressCard(task: data.recentRecitation),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ProgressCard(task: data.currentHomework),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        SectionHeader(
                          title: 'دوراتي الحالية',
                          onSeeAllTap: () {
                            Navigator.pushNamed(context, '/courses');
                          },
                        ),
                        const SizedBox(height: 16),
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

                        const SizedBox(height: 20),

                        // Section 3: Recent Announcements
                        SectionHeader(
                          title: 'الإعلانات الأخيرة',
                          onSeeAllTap: () {},
                        ),
                        const SizedBox(height: 16),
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
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}