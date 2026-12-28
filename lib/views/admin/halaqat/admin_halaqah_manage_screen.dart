import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_data_cubit.dart';
import '../../../cubits/admin/admin_halaqah_detail_cubit.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../data/repositories/admin/admin_sessions_repository.dart';
import '../../../models/admin/admin_halaqah.dart';
import '../../../models/admin/admin_student.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_avatar.dart';
import 'admin_sessions_screen.dart';
import 'admin_student_notes_screen.dart';

class AdminHalaqahManageScreen extends StatelessWidget {
  final AdminHalaqah halaqah;

  const AdminHalaqahManageScreen({super.key, required this.halaqah});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AdminHalaqahDetailCubit>(
          create: (_) => AdminHalaqahDetailCubit(
            repository: getIt<AdminReadRepository>(),
            id: halaqah.id,
          )..load(),
        ),
        BlocProvider<AdminDataCubit<AdminStudent>>(
          create: (_) => AdminDataCubit<AdminStudent>(
            fetch: () =>
                getIt<AdminReadRepository>().fetchHalaqatStudents(halaqah.id),
          )..load(),
        ),
      ],
      child: _AdminHalaqahManageView(halaqah: halaqah),
    );
  }
}

class _AdminHalaqahManageView extends StatefulWidget {
  final AdminHalaqah halaqah;

  const _AdminHalaqahManageView({required this.halaqah});

  @override
  State<_AdminHalaqahManageView> createState() => _AdminHalaqahManageViewState();
}

class _AdminHalaqahManageViewState extends State<_AdminHalaqahManageView> {
  int? _sessionsCount;

  @override
  void initState() {
    super.initState();
    _loadSessionsCount();
  }

  Future<void> _loadSessionsCount() async {
    try {
      final sessions = await getIt<AdminSessionsRepository>().fetchSessions(widget.halaqah.id);
      if (!mounted) return;
      setState(() => _sessionsCount = sessions.length);
    } catch (_) {
      // keep null -> show '-'
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final detail = context.watch<AdminHalaqahDetailCubit>().state;
    final halaqah = detail.halaqah ?? widget.halaqah;

    return AppScreenScaffold(
      title: AppStrings.adminHalaqahManage,
      onBack: () => Navigator.of(context).pop(),
      body: BlocBuilder<AdminDataCubit<AdminStudent>, AdminDataState<AdminStudent>>(
        builder: (context, state) {
          final students = state.items;
          final isLoading = (state.status == AdminDataStatus.loading || state.status == AdminDataStatus.initial) && students.isEmpty;
          final hasData = students.isNotEmpty || state.status == AdminDataStatus.success;
          return AppAsyncGate(
            isLoading: isLoading,
            hasData: hasData,
            errorMessage: state.status == AdminDataStatus.failure ? (state.failure?.message ?? 'تعذر تحميل الطلاب') : null,
            onRetry: () => context.read<AdminDataCubit<AdminStudent>>().load(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.p16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppDimensions.p16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.primaryDark : AppColors.primary,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.3 : 0.1,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        halaqah.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.p14),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppDimensions.p12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusL,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    _sessionsCount?.toString() ?? '-',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    AppStrings.adminSessionsCount,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.accentGold,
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
                                vertical: AppDimensions.p12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusL,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '${students.isNotEmpty ? students.length : halaqah.studentsCount}',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    AppStrings.adminHalaqahStudentsCount,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.accentGold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.p14),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AdminSessionsScreen(halaqah: halaqah),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? AppColors.darkCardBackground
                                : Colors.white,
                            foregroundColor: AppColors.accentGold,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusM,
                              ),
                            ),
                          ),
                          child: const Text(
                            AppStrings.adminViewSessions,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accentGold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.p24),
                Text(
                  AppStrings.adminStudentsLabel,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
                const SizedBox(height: AppDimensions.p12),
                if (students.isEmpty)
                  const AppEmptyState(message: 'لا يوجد طلاب في هذه الحلقة')
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      return AppCard(
                        margin: const EdgeInsets.only(
                          bottom: AppDimensions.p10,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.p16,
                          vertical: AppDimensions.p12,
                        ),
                        borderRadius: AppDimensions.radiusXL,
                        child: Row(
                          children: [
                            AdminAvatar(
                              initials: student.initials,
                              imageUrl: student.imageUrl,
                            ),
                            const SizedBox(width: AppDimensions.p12),
                            Text(
                              student.name,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textDark,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: Container(
                                padding: const EdgeInsets.all(AppDimensions.p8),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white10
                                      : AppColors.avatarBg,
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusS,
                                  ),
                                ),
                                child: Icon(
                                  Icons.edit_note_rounded,
                                  color: isDark
                                      ? AppColors.primaryLight
                                      : AppColors.primary,
                                  size: 22,
                                ),
                              ),
                              onPressed: student.hasId
                                  ? () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AdminStudentNotesScreen(
                                            studentId: student.id,
                                            studentName: student.name,
                                            halaqahName: halaqah.name,
                                            circleId: halaqah.id,
                                          ),
                                        ),
                                      );
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      );
                    },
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
