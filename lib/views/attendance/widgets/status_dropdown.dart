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
      null => AppStrings.allStatuses,
      AttendanceKind.present => AppStrings.present,
      AttendanceKind.absent => AppStrings.absent,
      AttendanceKind.late => AppStrings.late,
    };

    final available = state.availableKinds;
    final options = <({String label, AttendanceKind? value})>[
      (label: AppStrings.allStatuses, value: null),
      if (available.isEmpty || available.contains(AttendanceKind.present))
        (label: AppStrings.present, value: AttendanceKind.present),
      if (available.isEmpty || available.contains(AttendanceKind.absent))
        (label: AppStrings.absent, value: AttendanceKind.absent),
      if (available.isEmpty || available.contains(AttendanceKind.late))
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
