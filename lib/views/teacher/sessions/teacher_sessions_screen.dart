import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/teacher/teacher_sessions_cubit.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/teacher/teacher_halaqah.dart';
import '../../../models/teacher/teacher_session.dart';
import '../../admin/shared/widgets/admin_action_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_confirm_dialog.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../shared/widgets/app_snackbar.dart';
import 'teacher_session_attendance_screen.dart';
import 'teacher_session_form_screen.dart';
import 'teacher_session_recitation_screen.dart';

class TeacherSessionsScreen extends StatelessWidget {
  final TeacherHalaqah halaqah;

  const TeacherSessionsScreen({super.key, required this.halaqah});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TeacherSessionsCubit(
        repository: getIt<TeacherRepository>(),
        halaqahId: halaqah.id,
      )..load(),
      child: _TeacherSessionsView(halaqah: halaqah),
    );
  }
}

class _TeacherSessionsView extends StatelessWidget {
  final TeacherHalaqah halaqah;

  const _TeacherSessionsView({required this.halaqah});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminSessionsTitle,
      onBack: () => Navigator.of(context).pop(),
      floatingActionButton: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? AppColors.darkCardBackground : AppColors.circleBgColor,
          border: Border.all(color: AppColors.adminGreen, width: 1.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () async {
            final cubit = context.read<TeacherSessionsCubit>();
            final saved = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: TeacherSessionFormScreen(
                    halaqahId: halaqah.id,
                    hasRecitation: halaqah.isQuran,
                  ),
                ),
              ),
            );
            if (saved == true && context.mounted) {
              cubit.load();
            }
          },
          child: const Icon(
            Icons.add_rounded,
            color: AppColors.adminGreen,
            size: 28,
          ),
        ),
      ),
      body: BlocBuilder<TeacherSessionsCubit, TeacherSessionsState>(
        builder: (context, state) {
          if (state.status == TeacherSessionsStatus.loading ||
              state.status == TeacherSessionsStatus.initial) {
            return const AppLoading();
          }

          if (state.status == TeacherSessionsStatus.failure) {
            return AppErrorState(
              message: state.errorMessage ?? AppStrings.errorOccurred,
              onRetry: () => context.read<TeacherSessionsCubit>().load(),
            );
          }

          if (state.sessions.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => context.read<TeacherSessionsCubit>().load(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                children: const [
                  SizedBox(height: 320),
                  AppEmptyState(
                    message: AppStrings.adminNoSessions,
                    icon: Icons.event_note_rounded,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<TeacherSessionsCubit>().load(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.p16,
                AppDimensions.p16,
                AppDimensions.p16,
                88,
              ),
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              itemCount: state.sessions.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppDimensions.p12,
                      top: AppDimensions.p4,
                    ),
                    child: Text(
                      AppStrings.adminPreviousSessions,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  );
                }
                return _SessionCard(
                  session: state.sessions[index - 1],
                  isQuran: halaqah.isQuran,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final TeacherSession session;
  final bool isQuran;

  const _SessionCard({required this.session, required this.isQuran});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p16),
      padding: const EdgeInsets.all(AppDimensions.p16),
      borderRadius: AppDimensions.radiusXL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  '${AppStrings.adminSessionDate}  ${session.date}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p8),
              Icon(
                Icons.calendar_month_outlined,
                color: isDark ? AppColors.primaryLight : AppColors.primary,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.p16),
          Row(
            children: [
              Expanded(
                child: _TimeColumn(
                  label: AppStrings.adminSessionStartTime,
                  time: session.startTime,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
              Expanded(
                child: _TimeColumn(
                  label: AppStrings.adminSessionEndTime,
                  time: session.endTime,
                ),
              ),
            ],
          ),
          if (session.notes.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.p14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimensions.p12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkInputBackground
                    : AppColors.noteBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.adminSessionNotes,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    session.notes,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppDimensions.p16),
          Row(
            children: [
              AdminActionButton(
                label: AppStrings.adminSessionRecitation,
                backgroundColor: AppColors.adminGreen,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TeacherSessionRecitationScreen(
                        sessionId: session.id,
                        circleId: session.halaqahId,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: AppDimensions.p12),
              AdminActionButton(
                label: AppStrings.adminSessionAttendance,
                backgroundColor: AppColors.adminGreen,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TeacherSessionAttendanceScreen(
                        sessionId: session.id,
                        circleId: session.halaqahId,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.p8),
          Row(
            children: [
              AdminActionButton(
                label: AppStrings.adminActionEdit,
                backgroundColor: AppColors.adminGold,
                onTap: () async {
                  final cubit = context.read<TeacherSessionsCubit>();
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: TeacherSessionFormScreen(
                          halaqahId: session.halaqahId,
                          hasRecitation: isQuran,
                          existingSession: session,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: AppDimensions.p12),
              AdminActionButton(
                label: AppStrings.adminActionDelete,
                backgroundColor: AppColors.adminRed,
                onTap: () => _confirmDelete(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: AppStrings.adminActionDelete,
      message: AppStrings.teacherDeleteSessionConfirm,
      confirmLabel: AppStrings.adminActionDelete,
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed != true || !context.mounted) return;
    final cubit = context.read<TeacherSessionsCubit>();
    final error = await cubit.deleteSession(session.id);
    if (!context.mounted) return;
    if (error == null) {
      AppSnackbar.showSuccess(context, AppStrings.adminDeletedSuccess);
    } else {
      AppSnackbar.showError(context, error);
    }
  }
}

class _TimeColumn extends StatelessWidget {
  final String label;
  final String time;

  const _TimeColumn({required this.label, required this.time});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.access_time_rounded,
              color: AppColors.accentGold,
              size: 14,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.textDark,
          ),
        ),
      ],
    );
  }
}
