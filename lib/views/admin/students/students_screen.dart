import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_list_cubit.dart';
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
  String _selectedCourse = 'جميع الدورات';
  String _selectedHalaqah = 'جميع الحلقات';

  // Only the unfiltered option is available until course/circle filter values
  // are supplied by the API; never show invented halaqah names.
  final List<String> _courses = <String>['جميع الدورات'];

  final List<String> _halaqat = <String>['جميع الحلقات'];

  @override
  void initState() {
    super.initState();
    context.read<AdminListCubit<AdminStudent>>().fetchItems();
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
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AdminRegisterStudentScreen(),
            ),
          );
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
                  onRetry: () =>
                      context.read<AdminListCubit<AdminStudent>>().fetchItems(),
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
                            items: _courses,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCourse = val);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: AppDimensions.p12),
                        Expanded(
                          child: _buildDropdown(
                            context,
                            label: 'الحلقة',
                            value: _selectedHalaqah,
                            items: _halaqat,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedHalaqah = val);
                              }
                            },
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
                                ? () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => AdminEditStudentScreen(
                                          student: student,
                                        ),
                                      ),
                                    );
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
    required List<String> items,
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
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
