import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../cubits/attendance/attendance_cubit.dart';
import '../../../cubits/attendance/attendance_state.dart';
import '../../../models/attendance_model.dart';
import '../../shared/widgets/app_filter_chip.dart';

/// Inline dropdown chip with the four attendance statuses
/// (all / present / absent / late) and applies the choice to the cubit.
class StatusDropdown extends StatelessWidget {
  final AttendanceState state;

  const StatusDropdown({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final label = switch (state.selectedKind) {
      null => AppStrings.filterStatus,
      AttendanceKind.present => AppStrings.present,
      AttendanceKind.absent => AppStrings.absent,
      AttendanceKind.late => AppStrings.late,
    };

    final options = <({String label, AttendanceKind? value})>[
      (label: AppStrings.allStatuses, value: null),
      (label: AppStrings.present, value: AttendanceKind.present),
      (label: AppStrings.absent, value: AttendanceKind.absent),
      (label: AppStrings.late, value: AttendanceKind.late),
    ];

    return AppFilterDropdown<AttendanceKind?>(
      label: label,
      isSelected: state.selectedKind != null,
      options: options,
      onSelected: (selected) =>
          context.read<AttendanceCubit>().filterByKind(selected),
    );
  }
}
