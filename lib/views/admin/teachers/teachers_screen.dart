import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../../cubits/admin/admin_list_cubit.dart';
import '../../../models/admin/admin_teacher.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_load_more.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_search_field.dart';
import '../shared/widgets/admin_settings_action.dart';
import '../shared/widgets/admin_status_filter_switch.dart';
import '../shared/widgets/admin_text_field.dart';
import 'edit_teacher_screen.dart';
import 'teacher_details_screen.dart';
import 'widgets/admin_teacher_card.dart';
import '../../shared/widgets/app_snackbar.dart';

class AdminTeachersScreen extends StatefulWidget {
  const AdminTeachersScreen({super.key});

  @override
  State<AdminTeachersScreen> createState() => _AdminTeachersScreenState();
}

class _AdminTeachersScreenState extends State<AdminTeachersScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  AdminStatusFilter _selectedFilter = AdminStatusFilter.all;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    context.read<AdminListCubit<AdminTeacher>>().fetchItems();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _addTeacher() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (name.isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminTeacherNameRequired);
      return;
    }
    if (email.isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminTeacherEmailRequired);
      return;
    }
    setState(() => _isSaving = true);
    try {
      await getIt<AdminWriteRepository>().createTeacher(name: name, email: email);
      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      context.read<AdminListCubit<AdminTeacher>>().fetchItems();
      AppSnackbar.showSuccess(context, AppStrings.adminSavedSuccess);
    } on AppException catch (error) {
      if (!mounted) return;
      AppSnackbar.showError(context, error.failure.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _openDetails(AdminTeacher teacher) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => AdminTeacherDetailsScreen(teacher: teacher)));
    if (mounted) context.read<AdminListCubit<AdminTeacher>>().fetchItems();
  }

  Future<void> _openEdit(AdminTeacher teacher) async {
    final result = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => AdminEditTeacherScreen(teacher: teacher)));
    if (result == true && mounted) {
      context.read<AdminListCubit<AdminTeacher>>().fetchItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminTeachersTitle,
      actions: const [AdminSettingsAction()],
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<AdminListCubit<AdminTeacher>, AdminListState<AdminTeacher>>(
        builder: (context, state) {
          final cubit = context.read<AdminListCubit<AdminTeacher>>();
          final allTeachers = cubit.visibleItems;
          final isLoading = (state.status == AdminListStatus.loading || state.status == AdminListStatus.initial) && allTeachers.isEmpty;
          final hasData = allTeachers.isNotEmpty || state.status == AdminListStatus.success;
          final teachers = switch (_selectedFilter) {
            AdminStatusFilter.all => allTeachers,
            AdminStatusFilter.active => allTeachers.where((t) => t.isActive).toList(),
            AdminStatusFilter.inactive => allTeachers.where((t) => !t.isActive).toList(),
          };

          return AppAsyncGate(
            isLoading: isLoading,
            hasData: hasData,
            errorMessage: state.status == AdminListStatus.failure ? (state.failure?.message ?? AppStrings.errorOccurred) : null,
            onRetry: () => context.read<AdminListCubit<AdminTeacher>>().fetchItems(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.p16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                AppCard(
                  padding: const EdgeInsets.all(AppDimensions.p16),
                  borderRadius: AppDimensions.radius2XL,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.adminAddTeacherTitle,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.textDark),
                      ),
                      const SizedBox(height: AppDimensions.p16),
                      AdminTextField(
                        label: AppStrings.adminTeacherNameLabel,
                        hint: AppStrings.adminTeacherNameLabel,
                        controller: _nameController,
                      ),
                      AdminTextField(
                        label: AppStrings.emailLabel,
                        hint: 'name@example.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: AppDimensions.p4),
                      SizedBox(
                        width: double.infinity,
                        child: AppButton(
                          label: AppStrings.adminActionSave,
                          icon: Icons.save_outlined,
                          onPressed: _isSaving ? null : _addTeacher,
                        ),
                      ),
                    ],
                  ),
                ),
                AdminSearchField(
                  hint: AppStrings.adminSearchTeachers,
                  onChanged: (query) => cubit.search(query),
                ),
                const SizedBox(height: AppDimensions.p4),
                AdminStatusFilterSwitch(
                  selected: _selectedFilter,
                  onChanged: (value) => setState(() => _selectedFilter = value),
                ),
                const SizedBox(height: AppDimensions.p16),
                Text(
                  AppStrings.adminAllTeachers,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.textDark),
                ),
                const SizedBox(height: AppDimensions.p12),
                if (teachers.isEmpty)
                  const AppEmptyState(message: AppStrings.adminNoTeachers, icon: Icons.school_outlined)
                else
                  Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: teachers.length,
                        itemBuilder: (context, index) {
                          final teacher = teachers[index];
                          return AdminTeacherCard(
                            teacher: teacher,
                            onView: teacher.hasId ? () => _openDetails(teacher) : null,
                            onEdit: teacher.hasId ? () => _openEdit(teacher) : null,
                          );
                        },
                      ),
                      AppLoadMore(
                        hasMore: state.hasMore,
                        isLoading: state.isLoadingMore,
                        onPressed: () => cubit.loadMore(),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          );
        },
      ),
    );
  }
}
