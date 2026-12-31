import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/courses/courses_cubit.dart';
import '../../cubits/courses/courses_state.dart';
import '../shared/widgets/app_empty_state.dart';
import '../shared/widgets/app_error_state.dart';
import '../shared/widgets/app_load_more.dart';
import '../shared/widgets/app_loading.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import 'widgets/course_item_card.dart';
import 'widgets/course_tab_switch.dart';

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
    return AppScreenScaffold(
      title: AppStrings.coursesScreenTitle,
      onBack: () => Navigator.pop(context),
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<CoursesCubit, CoursesState>(
        builder: (context, state) {
          if (state.status == CoursesStatus.loading ||
              state.status == CoursesStatus.initial) {
            return const AppLoading();
          }

          if (state.status == CoursesStatus.failure) {
            return AppErrorState(
              message: state.failure?.message ?? AppStrings.errorOccurred,
              onRetry: () => context.read<CoursesCubit>().fetchCourses(),
            );
          }

          return Column(
            children: [
              CourseTabSwitch(
                selectedTab: state.selectedTab,
                onTabChanged: (tab) {
                  context.read<CoursesCubit>().changeTab(tab);
                },
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<CoursesCubit>().fetchCourses(),
                  child: state.filteredCourses.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                          children: const [
                            SizedBox(height: 320),
                            AppEmptyState(
                              message: AppStrings.noCourses,
                              icon: Icons.menu_book_outlined,
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.p16,
                          ),
                          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                          itemCount: state.filteredCourses.length + 1,
                          itemBuilder: (context, index) {
                            if (index == state.filteredCourses.length) {
                              return AppLoadMore(
                                hasMore: state.hasMore,
                                isLoading: state.isLoadingMore,
                                onPressed: () =>
                                    context.read<CoursesCubit>().loadMore(),
                              );
                            }
                            return CourseItemCard(
                              course: state.filteredCourses[index],
                            );
                          },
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
