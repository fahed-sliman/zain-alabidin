import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../cubits/admin/admin_list_cubit.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../../models/admin/admin_supervisor.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_load_more.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_search_field.dart';
import '../shared/widgets/admin_settings_action.dart';
import '../shared/widgets/admin_text_field.dart';
import 'edit_supervisor_screen.dart';
import 'widgets/admin_supervisor_card.dart';
import '../../shared/widgets/app_snackbar.dart';

class AdminSupervisorsScreen extends StatefulWidget {
  const AdminSupervisorsScreen({super.key});

  @override
  State<AdminSupervisorsScreen> createState() => _AdminSupervisorsScreenState();
}

class _AdminSupervisorsScreenState extends State<AdminSupervisorsScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AdminListCubit<AdminSupervisor>>().fetchItems();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _addSupervisor() async {
    if (_nameController.text.trim().isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminSupervisorNameRequired);
      return;
    }
    if (_emailController.text.trim().isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminTeacherEmailRequired);
      return;
    }

    try {
      await getIt<AdminWriteRepository>().createSupervisor(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
      );
      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      context.read<AdminListCubit<AdminSupervisor>>().fetchItems();
      AppSnackbar.showSuccess(context, AppStrings.adminSavedSuccess);
    } on AppException catch (error) {
      if (!mounted) return;
      AppSnackbar.showError(context, error.failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminSupervisorsTitle,
      actions: const [AdminSettingsAction()],
      body: BlocBuilder<
        AdminListCubit<AdminSupervisor>,
        AdminListState<AdminSupervisor>
      >(
        builder: (context, state) {
          final cubit = context.read<AdminListCubit<AdminSupervisor>>();
          final supervisors = cubit.visibleItems;
          final isLoading = (state.status == AdminListStatus.loading || state.status == AdminListStatus.initial) && supervisors.isEmpty;
          final hasData = supervisors.isNotEmpty || state.status == AdminListStatus.success;

          return ListView(
            padding: const EdgeInsets.all(AppDimensions.p16),
            physics: const BouncingScrollPhysics(),
            children: [
              // Top Card: إضافة مشرف
              AppCard(
                padding: const EdgeInsets.all(AppDimensions.p16),
                borderRadius: AppDimensions.radiusXL,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.adminAddSupervisor,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.p14),
                    AdminTextField(
                      label: AppStrings.adminSupervisorNameLabel,
                      controller: _nameController,
                    ),
                    AdminTextField(
                      label: AppStrings.adminEmailLabel,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: AppDimensions.p8),
                    AppButton(
                      label: AppStrings.adminAddSupervisor,
                      icon: Icons.person_add_alt_1_outlined,
                      backgroundColor: AppColors.adminGreen,
                      onPressed: _addSupervisor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.p20),

              AdminSearchField(
                hint: AppStrings.adminSearchSupervisors,
                onChanged: (query) => cubit.search(query),
              ),

              // Section Header
              Text(
                AppStrings.adminAllSupervisors,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
              ),
              const SizedBox(height: AppDimensions.p12),

              AppAsyncGate(
                isLoading: isLoading,
                hasData: hasData,
                errorMessage: state.status == AdminListStatus.failure ? (state.failure?.message ?? AppStrings.errorOccurred) : null,
                onRetry: () => context.read<AdminListCubit<AdminSupervisor>>().fetchItems(),
                child: supervisors.isEmpty
                    ? const AppEmptyState(
                        message: AppStrings.adminNoSupervisors,
                        icon: Icons.admin_panel_settings_outlined,
                      )
                    : Column(
                        children: [
                          ...supervisors.map((supervisor) {
                            final openEditor = supervisor.hasId
                                ? () async {
                                    final updated = await Navigator.of(context).push<bool>(
                                      MaterialPageRoute(builder: (_) => AdminEditSupervisorScreen(supervisor: supervisor)),
                                    );
                                    if (updated == true && context.mounted) {
                                      context.read<AdminListCubit<AdminSupervisor>>().fetchItems();
                                    }
                                  }
                                : null;
                            return AdminSupervisorCard(supervisor: supervisor, onTap: openEditor, onEdit: openEditor);
                          }),
                          AppLoadMore(
                            hasMore: state.hasMore,
                            isLoading: state.isLoadingMore,
                            onPressed: () => cubit.loadMore(),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
