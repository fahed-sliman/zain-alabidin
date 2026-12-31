import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../cubits/admin/admin_data_cubit.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../../models/admin/admin_halaqah.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_confirm_dialog.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import 'admin_halaqah_manage_screen.dart';
import 'create_halaqah_screen.dart';
import 'edit_halaqah_screen.dart';
import 'widgets/admin_halaqah_card.dart';
import '../../shared/widgets/app_snackbar.dart';

/// The course id is passed in by the previous page — never inferred from a
/// circle row. It is the only trusted source for `GET /courses/admin/{id}/circles`.
class AdminHalaqatScreen extends StatelessWidget {
  final String courseId;
  final String courseName;

  const AdminHalaqatScreen({
    super.key,
    required this.courseId,
    this.courseName = '',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminDataCubit<AdminHalaqah>>(
      create: (_) => AdminDataCubit<AdminHalaqah>(
        fetch: () => getIt<AdminReadRepository>().fetchHalaqat(courseId),
      )..load(),
      child: _AdminHalaqatView(courseId: courseId, courseName: courseName),
    );
  }
}
class _AdminHalaqatView extends StatelessWidget {
  final String courseId;
  final String courseName;

  const _AdminHalaqatView({required this.courseId, required this.courseName});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fabAccent = isDark ? AppColors.primaryLight : AppColors.primary;

    return AppScreenScaffold(
      title: courseName.isEmpty ? AppStrings.adminHalaqat : courseName,
      onBack: () => Navigator.of(context).pop(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? AppColors.darkCardBackground : Colors.white,
        foregroundColor: fabAccent,
        elevation: 3,
        shape: CircleBorder(side: BorderSide(color: fabAccent, width: 2)),
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AdminCreateHalaqahScreen(
                courseId: courseId,
                courseName: courseName,
              ),
            ),
          );
          if (context.mounted) context.read<AdminDataCubit<AdminHalaqah>>().load();
        },
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: BlocBuilder<AdminDataCubit<AdminHalaqah>, AdminDataState<AdminHalaqah>>(
        builder: (context, state) {
          final isLoading = (state.status == AdminDataStatus.loading ||
                  state.status == AdminDataStatus.initial) &&
              state.items.isEmpty;
          final hasData = state.items.isNotEmpty || state.status == AdminDataStatus.success;
          return AppAsyncGate(
            isLoading: isLoading,
            hasData: hasData,
            errorMessage: state.status == AdminDataStatus.failure
                ? (state.failure?.message ?? AppStrings.adminHalaqatLoadError)
                : null,
            onRetry: () => context.read<AdminDataCubit<AdminHalaqah>>().load(),
            child: Builder(builder: (context) {
              final halaqat = state.items;
              if (halaqat.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => context.read<AdminDataCubit<AdminHalaqah>>().load(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    children: const [
                      SizedBox(height: 320),
                      AppEmptyState(message: AppStrings.adminHalaqatEmpty, icon: Icons.menu_book_outlined),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => context.read<AdminDataCubit<AdminHalaqah>>().load(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(AppDimensions.p16, AppDimensions.p16, AppDimensions.p16, AppDimensions.p48),
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  itemCount: halaqat.length,
                  itemBuilder: (context, index) {
                    final halaqah = halaqat[index];
                    return AdminHalaqahCard(
                      halaqah: halaqah,
                      onView: halaqah.hasId
                          ? () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => AdminHalaqahManageScreen(halaqah: halaqah)),
                              );
                              if (context.mounted) context.read<AdminDataCubit<AdminHalaqah>>().load();
                            }
                          : null,
                      onEdit: halaqah.hasId
                          ? () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => AdminEditHalaqahScreen(halaqah: halaqah)),
                              );
                              if (context.mounted) context.read<AdminDataCubit<AdminHalaqah>>().load();
                            }
                          : null,
                      onDelete: halaqah.hasId
                          ? () async {
                              final confirmed = await showAppConfirmDialog(
                                context,
                                title: AppStrings.adminDeleteConfirmTitle,
                                message: AppStrings.adminDeleteConfirmMessage,
                                confirmLabel: AppStrings.adminActionDelete,
                                cancelLabel: AppStrings.cancel,
                                isDestructive: true,
                                icon: Icons.delete_outline_rounded,
                              );
                              if (!confirmed || !context.mounted) return;
                              try {
                                await getIt<AdminWriteRepository>().deleteCircle(halaqah.id);
                                if (!context.mounted) return;
                                AppSnackbar.showSuccess(
                                  context,
                                  AppStrings.adminDeletedSuccess,
                                );
                                context.read<AdminDataCubit<AdminHalaqah>>().load();
                              } on AppException catch (error) {
                                if (context.mounted) {
                                  AppSnackbar.showError(
                                    context,
                                    error.failure.message,
                                  );
                                }
                              } catch (_) {
                                if (context.mounted) {
                                  AppSnackbar.showError(
                                    context,
                                    AppStrings.errorOccurred,
                                  );
                                }
                              }
                            }
                          : null,
                    );
                  },
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
