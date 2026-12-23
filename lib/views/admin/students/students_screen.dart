import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_list_cubit.dart';
import '../../../data/repositories/admin/admin_courses_repository.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../models/admin/admin_course.dart';
import '../../../models/admin/admin_halaqah.dart';
import '../../../models/admin/admin_student.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_settings_action.dart';
import 'edit_student_screen.dart';
import 'register_student_screen.dart';
import 'student_details_screen.dart';
import 'widgets/admin_student_card.dart';

class AdminStudentsScreen extends StatefulWidget {
  const AdminStudentsScreen({super.key});

  @override
  State<AdminStudentsScreen> createState() => _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends State<AdminStudentsScreen> {
  static const String _all = '__all__';

  String _selectedCourse = _all;
  String _selectedHalaqah = _all;
  List<AdminCourse> _courses = const <AdminCourse>[];
  List<AdminHalaqah> _halaqat = const <AdminHalaqah>[];

  @override
  void initState() {
    super.initState();
    _loadCourses();
    _fetchStudents();
  }

  Future<void> _loadCourses() async {
    try {
      final courses = await getIt<AdminCoursesRepository>().fetchCourses();
      if (!mounted) return;
      final options = courses
          .where((course) => course.hasId && course.name.isNotEmpty)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      setState(() => _courses = options);
    } catch (_) {
      // Keep the unfiltered students list usable if options cannot be loaded.
    }
  }

  Future<void> _loadHalaqat(String courseId) async {
    try {
      final halaqat = await getIt<AdminReadRepository>().fetchHalaqat(courseId);
      if (!mounted) return;
      final options = halaqat
          .where((halaqah) => halaqah.hasId && halaqah.name.isNotEmpty)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      setState(() => _halaqat = options);
    } catch (_) {
      if (mounted) setState(() => _halaqat = const <AdminHalaqah>[]);
    }
  }

  Future<void> _fetchStudents() async {
    await context.read<AdminListCubit<AdminStudent>>().fetchItems(
          courseId: _selectedCourse == _all ? null : _selectedCourse,
          circleId: _selectedHalaqah == _all ? null : _selectedHalaqah,
        );
  }

  void _onCourseChanged(String? value) {
    final courseId = value ?? _all;
    setState(() {
      _selectedCourse = courseId;
      _selectedHalaqah = _all;
      _halaqat = const <AdminHalaqah>[];
    });
    if (courseId != _all) _loadHalaqat(courseId);
    _fetchStudents();
  }

  void _onHalaqahChanged(String? value) {
    setState(() => _selectedHalaqah = value ?? _all);
    _fetchStudents();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fabAccent = isDark ? AppColors.primaryLight : AppColors.primary;

    return AppScreenScaffold(
      title: AppStrings.adminStudentsTitle,
      actions: const [AdminSettingsAction()],
      resizeToAvoidBottomInset: false,
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? AppColors.darkCardBackground : Colors.white,
        foregroundColor: fabAccent,
        elevation: 3,
        shape: CircleBorder(side: BorderSide(color: fabAccent, width: 2)),
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => const AdminRegisterStudentScreen(),
            ),
          );
          if (created == true && context.mounted) {
            _fetchStudents();
          }
        },
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body:
          BlocBuilder<
            AdminListCubit<AdminStudent>,
            AdminListState<AdminStudent>
          >(
            builder: (context, state) {
              if (state.status == AdminListStatus.loading ||
                  state.status == AdminListStatus.initial) {
                return const AppLoading();
              }

              if (state.status == AdminListStatus.failure) {
                return AppErrorState(
                  message: state.failure?.message ?? AppStrings.errorOccurred,
                  onRetry: _fetchStudents,
                );
              }

              final students = state.items;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.p16,
                  AppDimensions.p12,
                  AppDimensions.p16,
                  AppDimensions.p48,
                ),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Two dropdown filters matching Figma 45: الدورة & الحلقة
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdown(
                            context,
                            label: 'الدورة',
                            value: _selectedCourse,
                            allLabel: 'جميع الدورات',
                            items: [
                              for (final course in _courses)
                                DropdownMenuItem<String>(
                                  value: course.id,
                                  child: Text(course.name),
                                ),
                            ],
                            onChanged: _onCourseChanged,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.p12),
                        Expanded(
                          child: _buildDropdown(
                            context,
                            label: 'الحلقة',
                            value: _selectedHalaqah,
                            allLabel: 'جميع الحلقات',
                            items: [
                              for (final halaqah in _halaqat)
                                DropdownMenuItem<String>(
                                  value: halaqah.id,
                                  child: Text(halaqah.name),
                                ),
                            ],
                            onChanged: _onHalaqahChanged,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.p20),

                    // Section header: الطلاب
                    Text(
                      AppStrings.adminStudentsLabel,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.p12),

                    // Students List
                    if (students.isEmpty)
                      const AppEmptyState(
                        message: AppStrings.adminNoStudents,
                        icon: Icons.groups_outlined,
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          return AdminStudentCard(
                            student: student,
                            onView: student.hasId
                                ? () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AdminStudentDetailsScreen(
                                          student: student,
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                            onEdit: student.hasId
                                ? () async {
                                    final updated = await Navigator.of(context)
                                        .push<bool>(
                                      MaterialPageRoute(
                                        builder: (_) => AdminEditStudentScreen(
                                          student: student,
                                        ),
                                      ),
                                    );
                                    if (updated == true && context.mounted) {
                                      _fetchStudents();
                                    }
                                  }
                                : null,
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Widget _buildDropdown(
    BuildContext context, {
    required String label,
    required String value,
    required String allLabel,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : AppColors.primary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkInputBackground : Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: isDark
                  ? AppColors.darkCardBackground
                  : Colors.white,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
              items: [
                DropdownMenuItem<String>(
                  value: _all,
                  child: Text(
                    allLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ),
                ...items,
              ],
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
