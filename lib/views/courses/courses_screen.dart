import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/courses/courses_cubit.dart';
import '../../cubits/courses/courses_state.dart';
import '../home/widgets/custom_bottom_navigation.dart';
import 'widgets/course_item_card.dart';
import 'widgets/course_tab_switch.dart';
import 'widgets/courses_header.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  int _bottomNavIndex = 1; // Default selected on "التسميع / الدورات"

  @override
  void initState() {
    super.initState();
    context.read<CoursesCubit>().fetchCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header Widget
            CoursesHeader(
              title: 'جميع الدورات',
              onBackTap: () => Navigator.pop(context),
            ),

            // Scrollable Content
            Expanded(
              child: BlocBuilder<CoursesCubit, CoursesState>(
                builder: (context, state) {
                  if (state.status == CoursesStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return Column(
                    children: [
                      // Quran vs Scientific Tab Toggle
                      CourseTabSwitch(
                        selectedTab: state.selectedTab,
                        onTabChanged: (tab) {
                          context.read<CoursesCubit>().changeTab(tab);
                        },
                      ),

                      // List of filtered course cards
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          physics: const BouncingScrollPhysics(),
                          itemCount: state.filteredCourses.length,
                          itemBuilder: (context, index) {
                            return CourseItemCard(
                              course: state.filteredCourses[index],
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // bottomNavigationBar: CustomBottomNavigation(
      //   currentIndex: _bottomNavIndex,
      //   onTap: (index) {
      //     if (index == 0) {
      //       Navigator.pop(context);
      //     } else {
      //       setState(() => _bottomNavIndex = index);
      //     }
      //   },
      // ),
    );
  }
}