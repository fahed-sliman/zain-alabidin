import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/courses/courses_cubit.dart';
import '../../cubits/courses/courses_state.dart';
import '../shared/widgets/background_scaffold.dart';
import 'widgets/course_item_card.dart';
import 'widgets/course_tab_switch.dart';
import 'widgets/courses_header.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CoursesCubit>().fetchCourses();
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      showBackground: true,
      resizeToAvoidBottomInset: false,
      child: Column(
        children: [
          // Header Widget
          CoursesHeader(
            title: AppStrings.coursesScreenTitle,
            onBackTap: () => Navigator.pop(context),
            centerTitle: true,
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
    );
  }
}
