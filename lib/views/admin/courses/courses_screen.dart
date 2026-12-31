import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../cubits/admin/admin_courses_cubit.dart';
import '../../../cubits/admin/admin_settings_cubit.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/users_repository.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_load_more.dart';
import '../../shared/widgets/app_header_bar.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../halaqat/admin_halaqat_screen.dart';
import '../settings/admin_settings_screen.dart';
import '../shared/widgets/admin_search_field.dart';
import '../shared/widgets/admin_settings_action.dart';
import 'create_course_screen.dart';
import 'edit_course_screen.dart';
import 'widgets/admin_course_card.dart';
import 'widgets/admin_course_tab_switch.dart';

class AdminCoursesScreen extends StatefulWidget {
  const AdminCoursesScreen({super.key});

  @override
  State<AdminCoursesScreen> createState() => _AdminCoursesScreenState();
}

class _AdminCoursesScreenState extends State<AdminCoursesScreen> {
  String _adminName = '';

  @override
  void initState() {
    super.initState();
    context.read<AdminCoursesCubit>().fetchCourses();
    _loadAdminName();
  }

  Future<void> _loadAdminName() async {
    final cached = (getIt<StorageService>().cachedAdminName ?? '').trim();
    if (mounted && cached.isNotEmpty) {
      setState(() => _adminName = cached);
    }
    try {
      final user = await getIt<UsersRepository>().fetchCurrentUser();
      final name = user.displayName.trim();
      if (name.isEmpty) return;
      await getIt<StorageService>().setCachedAdminName(name);
      if (mounted) setState(() => _adminName = name);
    } catch (_) {
      // Keep cached name when offline/unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fabAccent = isDark ? AppColors.primaryLight : AppColors.primary;
    final circleBg = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : AppColors.circleBgColor;
    final circleIcon = isDark ? Colors.white : AppColors.primary;

    return AppScreenScaffold(
      header: AppHeaderBar(
        centerTitle: false,
        titleWidget: GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<dynamic>(
                builder: (_) => BlocProvider(
                  create: (_) => AdminSettingsCubit(
                    authService: getIt<AuthService>(),
                    storageService: getIt<StorageService>(),
                    usersRepository: getIt<UsersRepository>(),
                    authRepository: getIt<AuthRepository>(),
                  )..loadProfile(),
                  child: const AdminSettingsScreen(),
                ),
              ),
            );
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 17.5,
                backgroundColor: circleBg,
                child: Icon(Icons.person, color: circleIcon, size: 20),
              ),
              const SizedBox(width: AppDimensions.p12),
              Flexible(
                child: Text(
                  _adminName.isEmpty ? AppStrings.adminSectionTitle : _adminName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: const [AdminSettingsAction()],
      ),
      resizeToAvoidBottomInset: false,
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? AppColors.darkCardBackground : Colors.white,
        foregroundColor: fabAccent,
        elevation: 3,
        shape: CircleBorder(side: BorderSide(color: fabAccent, width: 2)),
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AdminCreateCourseScreen()),
          );
          if (context.mounted) context.read<AdminCoursesCubit>().fetchCourses();
        },
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: BlocBuilder<AdminCoursesCubit, AdminCoursesState>(
        builder: (context, state) {
          final isLoading = (state.status == AdminCoursesStatus.loading ||
                  state.status == AdminCoursesStatus.initial) &&
              state.allCourses.isEmpty;
          final hasData = state.allCourses.isNotEmpty || state.status == AdminCoursesStatus.success;
          return AppAsyncGate(
            isLoading: isLoading,
            hasData: hasData,
            errorMessage: state.status == AdminCoursesStatus.failure
                ? (state.failure?.message ?? AppStrings.errorOccurred)
                : null,
            onRetry: () => context.read<AdminCoursesCubit>().fetchCourses(),
            child: Builder(
              builder: (context) {
                final courses = state.filteredCourses;
                final cubit = context.read<AdminCoursesCubit>();
                return Column(
                  children: [
                    AdminSearchField(
                      hint: AppStrings.adminSearchCourses,
                      onChanged: (query) => cubit.search(query),
                    ),
                    AdminCourseTabSwitch(
                      selectedTab: state.selectedTab,
                      onTabChanged: (tab) {
                        context.read<AdminCoursesCubit>().changeTab(tab);
                      },
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => context.read<AdminCoursesCubit>().fetchCourses(),
                        child: courses.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                children: [
                                  SizedBox(
                                    height: 320,
                                    child: AppEmptyState(
                                      message: state.query.trim().isEmpty
                                          ? AppStrings.adminNoCourses
                                          : AppStrings.adminNoResults,
                                      icon: state.query.trim().isEmpty
                                          ? Icons.menu_book_outlined
                                          : Icons.search_off_rounded,
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  AppDimensions.p16,
                                  AppDimensions.p4,
                                  AppDimensions.p16,
                                  AppDimensions.p48,
                                ),
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                itemCount: courses.length + 1,
                                itemBuilder: (context, index) {
                                  if (index == courses.length) {
                                    return AppLoadMore(
                                      hasMore: state.hasMore,
                                      isLoading: state.isLoadingMore,
                                      onPressed: () => cubit.loadMore(),
                                    );
                                  }
                                  final course = courses[index];
                                  return AdminCourseCard(
                                    course: course,
                                    onCourseDeleted: () =>
                                        context.read<AdminCoursesCubit>().fetchCourses(),
                                    onView: course.hasId
                                        ? () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => AdminHalaqatScreen(
                                                  courseId: course.id,
                                                  courseName: course.name,
                                                ),
                                              ),
                                            );
                                          }
                                        : null,
                                    onEdit: course.hasId
                                        ? () async {
                                            await Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    AdminEditCourseScreen(course: course),
                                              ),
                                            );
                                            if (context.mounted) {
                                              context.read<AdminCoursesCubit>().fetchCourses();
                                            }
                                          }
                                        : null,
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
        },
      ),
    );
  }
}
