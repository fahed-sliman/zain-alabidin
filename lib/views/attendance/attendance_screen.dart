import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/attendance/attendance_cubit.dart';
import '../../cubits/attendance/attendance_state.dart';
import '../shared/widgets/app_empty_state.dart';
import '../shared/widgets/app_error_state.dart';
import '../shared/widgets/app_loading.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/app_section_title.dart';
import 'widgets/attendance_record_card.dart';
import 'widgets/attendance_summary_card.dart';
import 'widgets/filters_row.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScreenScaffold(
      title: AppStrings.attendanceScreenTitle,
      body: BlocBuilder<AttendanceCubit, AttendanceState>(
        builder: (context, state) {
          if (state.status == AttendanceStatus.loading ||
              state.status == AttendanceStatus.initial) {
            return const AppLoading();
          }

          if (state.status == AttendanceStatus.failure) {
            return AppErrorState(
              message: state.failure?.message ?? AppStrings.errorOccurred,
              onRetry: () => context.read<AttendanceCubit>().fetchAttendance(),
            );
          }

          final records = state.filteredRecords;

          return RefreshIndicator(
            onRefresh: () => context.read<AttendanceCubit>().fetchAttendance(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.all(AppDimensions.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AttendanceFiltersRow(),
                  const SizedBox(height: AppDimensions.p16),
                  AttendanceSummaryCard(summary: state.data.summary),
                  const SizedBox(height: AppDimensions.p24),
                  AppSectionTitle(title: AppStrings.attendanceLog),
                  const SizedBox(height: AppDimensions.p12),
                  if (records.isEmpty)
                    const AppEmptyState(message: AppStrings.noAttendanceData)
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
            ),
          );
        },
      ),
    );
  }
}
