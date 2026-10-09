import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/profile/profile_cubit.dart';
import '../../../models/student_model.dart';
import '../../shared/widgets/app_section_title.dart';
import 'child_switch_tile.dart';

/// The "children" group on Profile: a subtle heading plus one switch tile per
/// child, each tapping into `ProfileCubit.switchChild`.
class ChildrenCard extends StatelessWidget {
  final List<StudentModel> children;
  final String? selectedChildId;

  const ChildrenCard({
    super.key,
    required this.children,
    required this.selectedChildId,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionTitle.subtle(title: AppStrings.childrenSection),
        const SizedBox(height: AppDimensions.p12),
        ...children.map(
          (child) => ChildSwitchTile(
            child: child,
            isSelected: child.id == selectedChildId,
            onTap: () => context.read<ProfileCubit>().switchChild(child),
          ),
        ),
      ],
    );
  }
}
