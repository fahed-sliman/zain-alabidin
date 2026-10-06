import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/attendance/attendance_cubit.dart';
import '../../cubits/attendance/attendance_state.dart';
import '../../models/attendance_model.dart';
import '../shared/widgets/app_filter_chip.dart';
import '../shared/widgets/app_header_bar.dart';
import '../shared/widgets/background_scaffold.dart';
import 'widgets/attendance_record_card.dart';
import 'widgets/attendance_summary_card.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BackgroundScaffold(
      showBackground: true,
      child: Column(
        children: [
          const AppHeaderBar(
            title: AppStrings.attendanceScreenTitle,
            centerTitle: true,
          ),
          Expanded(
            child: BlocBuilder<AttendanceCubit, AttendanceState>(
              builder: (context, state) {
                if (state.status == AttendanceStatus.loading ||
                    state.status == AttendanceStatus.initial) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = state.data;
                if (data == null) {
                  return const Center(child: Text(AppStrings.noAttendanceData));
                }

                final records = state.filteredRecords;

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(AppDimensions.p16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FiltersRow(),
                      const SizedBox(height: AppDimensions.p16),
                      AttendanceSummaryCard(summary: data.summary),
                      const SizedBox(height: AppDimensions.p24),
                      Text(
                        AppStrings.attendanceLog,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.p12),
                      if (records.isEmpty)
                        _EmptyState(isDark: isDark)
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: records.length,
                          itemBuilder: (context, index) {
                            return AttendanceRecordCard(record: records[index]);
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isDark;

  const _EmptyState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.p40),
      child: Center(
        child: Text(
          AppStrings.noAttendanceData,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _FiltersRow extends StatelessWidget {
  const _FiltersRow();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          AppStrings.filterResults,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
          ),
        ),
        Row(
          children: [
            _KindDropdown(state: context.watch<AttendanceCubit>().state),
            const SizedBox(width: AppDimensions.p8),
            // _SessionDropdown(state: context.watch<AttendanceCubit>().state),
          ],
        ),
      ],
    );
  }
}

class _KindDropdown extends StatelessWidget {
  final AttendanceState state;

  const _KindDropdown({required this.state});

  @override
  Widget build(BuildContext context) {
    final label = switch (state.selectedKind) {
      null => "الدورة",
      AttendanceKind.present => AppStrings.present,
      AttendanceKind.absent => AppStrings.absent,
      AttendanceKind.late => AppStrings.late,
    };

    return AppFilterChip(
      label: label,
      isSelected: state.selectedKind != null,
      onTap: () => _showOptions(context),
    );
  }

  Future<void> _showOptions(BuildContext context) async {
    final cubit = context.read<AttendanceCubit>();

    final options = <(String, AttendanceKind?)>[
      (AppStrings.allStatuses, null),
      (AppStrings.present, AttendanceKind.present),
      (AppStrings.absent, AttendanceKind.absent),
      (AppStrings.late, AttendanceKind.late),
    ];

    final selected = await showModalBottomSheet<AttendanceKind?>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options
                .map(
                  (option) => ListTile(
                    title: Text(
                      option.$1,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    onTap: () => Navigator.pop(context, option.$2),
                  ),
                )
                .toList(),
          ),
        );
      },
    );

    cubit.filterByKind(selected);
  }
}
