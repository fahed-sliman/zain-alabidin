import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_data_cubit.dart';
import '../../../data/repositories/admin/admin_sessions_repository.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../../models/admin/admin_halaqah.dart';
import '../../../models/admin/admin_session.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_session_form_sheet.dart';
import 'admin_session_attendance_screen.dart';
import 'admin_session_recitation_screen.dart';

class AdminSessionsScreen extends StatelessWidget {
  final AdminHalaqah halaqah;

  const AdminSessionsScreen({super.key, required this.halaqah});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminDataCubit<AdminSession>>(
      create: (_) => AdminDataCubit<AdminSession>(
        fetch: () => getIt<AdminSessionsRepository>().fetchSessions(halaqah.id),
      )..load(),
      child: _AdminSessionsView(halaqah: halaqah),
    );
  }
}

class _AdminSessionsView extends StatelessWidget {
  final AdminHalaqah halaqah;

  const _AdminSessionsView({required this.halaqah});

  String get circleId => halaqah.id;

  Future<AdminSessionFormResult?> _openSessionSheet(
    BuildContext context, {
    AdminSession? session,
  }) {
    return showAdminSessionFormSheet(
      context: context,
      title: session == null
          ? AppStrings.teacherCreateSession
          : AppStrings.teacherEditSession,
      halaqah: halaqah,
      session: session,
    );
  }

  Future<void> _createSession(BuildContext context) async {
    final result = await _openSessionSheet(context);
    if (result == null || !context.mounted) return;
    try {
      await getIt<AdminWriteRepository>().createSession(
        circleId: circleId,
        startTime: result.startTime,
        endTime: result.endTime,
        notes: result.notes.isEmpty ? null : result.notes,
      );
      if (context.mounted) {
        context.read<AdminDataCubit<AdminSession>>().load();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> _editSession(BuildContext context, AdminSession session) async {
    final result = await _openSessionSheet(context, session: session);
    if (result == null || !context.mounted) return;
    try {
      await getIt<AdminWriteRepository>().updateSession(
        session.id,
        startTime: result.startTime,
        endTime: result.endTime,
        notes: result.notes,
      );
      if (context.mounted) {
        context.read<AdminDataCubit<AdminSession>>().load();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> _deleteSession(
    BuildContext context,
    AdminSession session,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.adminActionDelete),
        content: const Text(AppStrings.adminConfirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppStrings.adminActionDelete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await getIt<AdminWriteRepository>().deleteSession(session.id);
      if (context.mounted) {
        context.read<AdminDataCubit<AdminSession>>().load();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fabAccent = isDark ? AppColors.primaryLight : AppColors.primary;

    return AppScreenScaffold(
      title: AppStrings.adminSessionsTitle,
      onBack: () => Navigator.of(context).pop(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? AppColors.darkCardBackground : Colors.white,
        foregroundColor: fabAccent,
        elevation: 3,
        shape: CircleBorder(side: BorderSide(color: fabAccent, width: 2)),
        onPressed: () => _createSession(context),
        child: const Icon(Icons.add_rounded),
      ),
      body:
          BlocBuilder<
            AdminDataCubit<AdminSession>,
            AdminDataState<AdminSession>
          >(
            builder: (context, state) {
              if (state.status == AdminDataStatus.loading ||
                  state.status == AdminDataStatus.initial) {
                return const AppLoading();
              }
              if (state.status == AdminDataStatus.failure) {
                return AppErrorState(
                  message: state.failure?.message ?? AppStrings.errorOccurred,
                  onRetry: () =>
                      context.read<AdminDataCubit<AdminSession>>().load(),
                );
              }
              final sessions = state.items;
              if (sessions.isEmpty) {
                return const AppEmptyState(
                  message: AppStrings.adminNoSessions,
                  icon: Icons.event_note_rounded,
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppDimensions.p16),
                physics: const BouncingScrollPhysics(),
                itemCount: sessions.length + 1,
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
                  return _buildSessionCard(context, sessions[index - 1]);
                },
              );
            },
          ),
    );
  }

  Widget _buildSessionCard(BuildContext context, AdminSession session) {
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
              Icon(
                Icons.calendar_month_rounded,
                color: isDark ? AppColors.primaryLight : AppColors.adminGreen,
                size: 20,
              ),
              const SizedBox(width: AppDimensions.p8),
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
              IconButton(
                onPressed: () => _editSession(context, session),
                icon: Icon(
                  Icons.edit_outlined,
                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                ),
              ),
              IconButton(
                onPressed: () => _deleteSession(context, session),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.adminRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.p14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkInputBackground
                        : AppColors.lightScaffold,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        color: AppColors.accentGold,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${AppStrings.adminSessionStartTime} : ${session.startTime}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkInputBackground
                        : AppColors.lightScaffold,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        color: AppColors.accentGold,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${AppStrings.adminSessionEndTime} : ${session.endTime}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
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
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: session.hasId
                        ? () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AdminSessionRecitationScreen(
                                  sessionId: session.id,
                                  sessionDate: session.date,
                                  circleId: circleId,
                                ),
                              ),
                            );
                            if (context.mounted) {
                              context
                                  .read<AdminDataCubit<AdminSession>>()
                                  .load();
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusS,
                        ),
                      ),
                    ),
                    child: Text(
                      AppStrings.adminSessionRecitation,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p12),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: session.hasId
                        ? () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AdminSessionAttendanceScreen(
                                  sessionId: session.id,
                                  sessionDate: session.date,
                                ),
                              ),
                            );
                            if (context.mounted) {
                              context
                                  .read<AdminDataCubit<AdminSession>>()
                                  .load();
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusS,
                        ),
                      ),
                    ),
                    child: Text(
                      AppStrings.adminSessionAttendance,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
