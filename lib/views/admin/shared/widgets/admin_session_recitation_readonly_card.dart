import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/grade_label.dart';
import '../../../../core/utils/initials.dart';
import '../../../../core/utils/surah_names.dart';
import '../../../../models/admin/admin_session_recitation.dart';
import '../../../shared/widgets/app_card.dart';
import 'admin_avatar.dart';

class AdminSessionRecitationReadOnlyCard extends StatelessWidget {
  final AdminSessionRecitationRecord record;
  final bool expanded;
  final VoidCallback onToggle;

  const AdminSessionRecitationReadOnlyCard({
    super.key,
    required this.record,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surahName = _surahName(record.surahId);
    final homeworkSurahName = record.homeworkSurah.trim().isNotEmpty
        ? record.homeworkSurah
        : _surahName(record.requiredSurahId);
    final reciteMax = SurahNames.ayahCountForSurahId(record.surahId);
    final homeworkMax = SurahNames.ayahCountForSurahId(record.requiredSurahId);
    final displayName = record.studentName.trim().isNotEmpty
        ? record.studentName
        : AppStrings.unknownStudent;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p14),
      borderRadius: AppDimensions.radiusXL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            child: Row(
              children: [
                AdminAvatar(
                  initials: nameInitials(displayName),
                  imageUrl: record.imageUrl,
                ),
                const SizedBox(width: AppDimensions.p12),
                Expanded(
                  child: Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.accentGold,
                  size: 26,
                ),
              ],
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: AppDimensions.p12),
            Divider(
              height: 1,
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            const SizedBox(height: AppDimensions.p14),
            if (!record.hasRecitation)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.p12,
                  vertical: AppDimensions.p16,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkInputBackground
                      : AppColors.inputBackground,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Text(
                  AppStrings.noRecitation,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textMuted,
                  ),
                ),
              )
            else ...[
            _ReadOnlyField(
              label: AppStrings.adminFromSurah,
              icon: Icons.menu_book_outlined,
              value: surahName,
              isDark: isDark,
            ),
            const SizedBox(height: AppDimensions.p10),
            Row(
              children: [
                Expanded(
                  child: _ReadOnlyField(
                    label: '${AppStrings.adminFromAyah} (1-$reciteMax)',
                    icon: Icons.format_list_numbered_rounded,
                    value: '${record.fromAyah}',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: AppDimensions.p8),
                Expanded(
                  child: _ReadOnlyField(
                    label: '${AppStrings.adminToAyah} (1-$reciteMax)',
                    icon: Icons.format_list_numbered_rounded,
                    value: '${record.toAyah}',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: AppDimensions.p8),
                Expanded(
                  child: _ReadOnlyField(
                    label: AppStrings.adminGrade,
                    icon: Icons.star_rounded,
                    value: gradeLabel(displayGradeFromApi(record.grade)),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.p16),
            Text(
              AppStrings.adminHomework,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.accentGold : AppColors.primary,
              ),
            ),
            const SizedBox(height: AppDimensions.p8),
            _ReadOnlyField(
              label: AppStrings.adminFromSurah,
              icon: Icons.bookmark_border_rounded,
              value: homeworkSurahName,
              isDark: isDark,
            ),
            const SizedBox(height: AppDimensions.p10),
            Row(
              children: [
                Expanded(
                  child: _ReadOnlyField(
                    label: '${AppStrings.adminFromAyah} (1-$homeworkMax)',
                    icon: Icons.format_list_numbered_rounded,
                    value: '${record.homeworkFromAyah}',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: AppDimensions.p8),
                Expanded(
                  child: _ReadOnlyField(
                    label: '${AppStrings.adminToAyah} (1-$homeworkMax)',
                    icon: Icons.format_list_numbered_rounded,
                    value: '${record.homeworkToAyah}',
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.p14),
            Row(
              children: [
                Icon(
                  Icons.edit_note_rounded,
                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: AppDimensions.p4),
                Text(
                  AppStrings.teacherNotesLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.p8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.p10,
                vertical: AppDimensions.p10,
              ),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkInputBackground
                    : AppColors.inputBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Text(
                record.notes.trim().isEmpty ? AppStrings.noData : record.notes,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: isDark
                      ? AppColors.textMutedDark
                      : AppColors.textSecondary,
                ),
              ),
            ),
            ],
          ],
        ],
      ),
    );
  }

  String _surahName(int id) {
    final index = id - 1;
    if (index < 0 || index >= SurahNames.arabic.length) {
      return SurahNames.arabic.first;
    }
    return SurahNames.arabic[index];
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final bool isDark;

  const _ReadOnlyField({
    required this.label,
    required this.icon,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isDark ? AppColors.primaryLight : AppColors.primary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkInputBackground
                : AppColors.inputBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white : AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
