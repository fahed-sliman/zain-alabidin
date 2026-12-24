import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/admin/admin_halaqah.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

class AdminCircleAssignmentSection extends StatelessWidget {
  final bool isDark;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;
  final bool showQuran;
  final ValueChanged<bool> onTabChanged;
  final List<AdminHalaqah> quranOptions;
  final List<AdminHalaqah> scientificOptions;
  final Set<String> selectedQuranIds;
  final Set<String> selectedScientificIds;
  final String Function(String id, List<AdminHalaqah> options) nameForSelected;
  final VoidCallback onAddQuran;
  final VoidCallback onAddScientific;
  final void Function(Set<String> selectedIds, String id) onRemove;
  final bool disabled;
  final String? title;
  final String? subtitle;

  const AdminCircleAssignmentSection({
    super.key,
    required this.isDark,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.showQuran,
    required this.onTabChanged,
    required this.quranOptions,
    required this.scientificOptions,
    required this.selectedQuranIds,
    required this.selectedScientificIds,
    required this.nameForSelected,
    required this.onAddQuran,
    required this.onAddScientific,
    required this.onRemove,
    this.disabled = false,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark ? Colors.white : AppColors.textDark;
    final subtitleColor = isDark
        ? AppColors.textMutedDark
        : AppColors.textMuted;
    final accent = isDark ? AppColors.primaryLight : AppColors.adminGreen;

    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.all(AppDimensions.p16),
        borderRadius: AppDimensions.radius2XL,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Icon(
                    Icons.menu_book_outlined,
                    color: accent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppDimensions.p12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title ?? AppStrings.adminAssignHalaqat,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle ?? AppStrings.adminAssignHalaqatSubtitle,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.p16),
            if (loading)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.p16,
                ),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: accent,
                    ),
                  ),
                ),
              )
            else if (error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.p12),
                decoration: BoxDecoration(
                  color: AppColors.errorBgLight,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  border: Border.all(
                    color: AppColors.errorText.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.errorText,
                      size: 18,
                    ),
                    const SizedBox(width: AppDimensions.p8),
                    Expanded(
                      child: Text(
                        error!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.errorText,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onRetry,
                      child: const Text(AppStrings.retry),
                    ),
                  ],
                ),
              ),
            _buildTabs(accent: accent),
            const SizedBox(height: AppDimensions.p16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: showQuran
                  ? KeyedSubtree(
                      key: const ValueKey('quran-circles'),
                      child: _buildGroup(
                        title: AppStrings.adminQuranCirclesLabel,
                        count: selectedQuranIds.length,
                        emptyLabel: AppStrings.adminNoQuranCircles,
                        addLabel: AppStrings.adminAddAnotherQuranCircle,
                        options: quranOptions,
                        selectedIds: selectedQuranIds,
                        titleColor: titleColor,
                        borderColor: borderColor,
                        accent: accent,
                        onAdd: onAddQuran,
                      ),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('scientific-circles'),
                      child: _buildGroup(
                        title: AppStrings.adminScientificCirclesLabel,
                        count: selectedScientificIds.length,
                        emptyLabel: AppStrings.adminNoScientificCircles,
                        addLabel: AppStrings.adminAddAnotherScientificCircle,
                        options: scientificOptions,
                        selectedIds: selectedScientificIds,
                        titleColor: titleColor,
                        borderColor: borderColor,
                        accent: accent,
                        onAdd: onAddScientific,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs({required Color accent}) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkInputBackground
            : AppColors.inputBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _tab(
              label: AppStrings.adminQuranCirclesLabel,
              count: selectedQuranIds.length,
              selected: showQuran,
              accent: accent,
              onTap: () => onTabChanged(true),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _tab(
              label: AppStrings.adminScientificCirclesLabel,
              count: selectedScientificIds.length,
              selected: !showQuran,
              accent: accent,
              onTap: () => onTabChanged(false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab({
    required String label,
    required int count,
    required bool selected,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final fg = selected
        ? Colors.white
        : (isDark ? Colors.white70 : AppColors.textDark);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                constraints: const BoxConstraints(minWidth: 20),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.2)
                      : accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.25)
                        : accent.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroup({
    required String title,
    required int count,
    required String emptyLabel,
    required String addLabel,
    required List<AdminHalaqah> options,
    required Set<String> selectedIds,
    required Color titleColor,
    required Color borderColor,
    required Color accent,
    required VoidCallback onAdd,
  }) {
    final selected = selectedIds.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
            ),
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.06),
                border: Border.all(color: accent.withValues(alpha: 0.55)),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.p12),
        if (selected.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.p14,
              vertical: AppDimensions.p14,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkInputBackground
                  : AppColors.inputBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              emptyLabel,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
              ),
            ),
          )
        else
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: selected.map((id) {
                final name = nameForSelected(id, options);
                return Container(
                  constraints: const BoxConstraints(maxWidth: 260),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkInputBackground
                        : AppColors.adminInputBg,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    border: Border.all(
                      color: accent.withValues(alpha: isDark ? 0.35 : 0.28),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : AppColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Semantics(
                        button: true,
                        label: AppStrings.adminRemoveCircle,
                        child: InkWell(
                          onTap: disabled
                              ? null
                              : () => onRemove(selectedIds, id),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: AppDimensions.p4),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: (disabled || loading) ? null : onAdd,
            icon: Icon(Icons.add_rounded, color: accent, size: 20),
            label: Text(
              addLabel,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: accent.withValues(alpha: 0.45)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusL),
              ),
              backgroundColor: accent.withValues(alpha: isDark ? 0.08 : 0.04),
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> showAdminCirclePicker({
  required BuildContext context,
  required String title,
  required List<AdminHalaqah> options,
  required Set<String> selectedIds,
  required void Function(Set<String> result) onConfirm,
  required String Function(AdminHalaqah circle) displayName,
}) async {
  final temp = Set<String>.from(selectedIds);
  final courseNames = <String>[AppStrings.allOption];
  for (final option in options) {
    final course = option.courseName.trim();
    if (course.isNotEmpty && !courseNames.contains(course)) {
      courseNames.add(course);
    }
  }
  var selectedCourse = AppStrings.allOption;
  final result = await showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
      return Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setSheetState) {
            final visibleOptions = options
                .where(
                  (option) =>
                      selectedCourse == AppStrings.allOption ||
                      option.courseName.trim() == selectedCourse,
                )
                .toList();
            return SafeArea(
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.75,
                ),
                margin: const EdgeInsets.all(AppDimensions.p16),
                padding: const EdgeInsets.all(AppDimensions.p16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkCardBackground
                      : AppColors.lightCardBackground,
                  borderRadius: BorderRadius.circular(AppDimensions.radius2XL),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                    ),
                    if (courseNames.length > 1) ...[
                      const SizedBox(height: AppDimensions.p12),
                      Row(
                        children: [
                          Text(
                            '${AppStrings.adminCourseFilterLabel}:',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: AppDimensions.p8),
                          Expanded(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: selectedCourse,
                              items: courseNames
                                  .map(
                                    (course) => DropdownMenuItem<String>(
                                      value: course,
                                      child: Text(
                                        course,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) => setSheetState(() {
                                selectedCourse = value ?? AppStrings.allOption;
                              }),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppDimensions.p12),
                    if (options.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.p24,
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.adminNoAvailableCircles,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: visibleOptions.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                          ),
                          itemBuilder: (context, index) {
                            final option = visibleOptions[index];
                            final selected = temp.contains(option.id);
                            return CheckboxListTile(
                              value: selected,
                              onChanged: (value) => setSheetState(() {
                                value == true
                                    ? temp.add(option.id)
                                    : temp.remove(option.id);
                              }),
                              activeColor: AppColors.primary,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                displayName(option),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.textDark,
                                ),
                              ),
                              subtitle: option.teacherName.trim().isEmpty
                                  ? null
                                  : Text(
                                      option.teacherName,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark
                                            ? AppColors.textMutedDark
                                            : AppColors.textMuted,
                                      ),
                                    ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: AppDimensions.p12),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        label: AppStrings.confirm,
                        onPressed: () => Navigator.of(sheetContext).pop(temp),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  );
  if (result != null) onConfirm(result);
}
