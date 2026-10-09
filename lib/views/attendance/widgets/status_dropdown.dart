import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/attendance/attendance_cubit.dart';
import '../../../cubits/attendance/attendance_state.dart';
import '../../../models/attendance_model.dart';
import '../../shared/widgets/app_filter_chip.dart';

/// Chip that opens a bottom sheet with the four attendance statuses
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
