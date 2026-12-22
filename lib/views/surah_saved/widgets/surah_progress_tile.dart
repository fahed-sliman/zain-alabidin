import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/surah_progress.dart';
import '../../shared/widgets/app_card.dart';

/// One surah row: decorative badge (name + number), status chip and a
/// recited-versus-total progress bar.
class SurahProgressTile extends StatelessWidget {
  final int index;
  final SurahProgress surah;

  const SurahProgressTile({
    super.key,
    required this.index,
    required this.surah,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = surah.progress;
    final isCompleted = surah.isCompleted || progress >= 1;
    final badgeColor = isDark ? AppColors.primaryLight : Colors.black;
    final name = surah.arabicName;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          _SurahBadge(index: index, badgeColor: badgeColor, name: name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TitleRow(
                  title: '${AppStrings.surah} $name',
                  isCompleted: isCompleted,
                  titleColor: isDark ? AppColors.textLight : AppColors.textDark,
                ),
                const SizedBox(height: 8),
                _ProgressBar(
                  progress: progress,
                  isCompleted: isCompleted,
                  isDark: isDark,
                  counterLabel:
                      '${surah.recitedAyahsCount}/${surah.totalAyahs} ${AppStrings.ayahUnit}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahBadge extends StatelessWidget {
  final int index;
  final String name;
  final Color badgeColor;

  const _SurahBadge({
    required this.index,
    required this.name,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      height: 70,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppAssets.surahBackground),
          fit: BoxFit.contain,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.center,
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: badgeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Text(
              '${index + 1}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: badgeColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  final String title;
  final bool isCompleted;
  final Color titleColor;

  const _TitleRow({
    required this.title,
    required this.isCompleted,
    required this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
        ),
        if (isCompleted)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              AppStrings.surahCompleted,
              style: TextStyle(
                fontSize: 10,
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  final bool isCompleted;
  final bool isDark;
  final String counterLabel;

  const _ProgressBar({
    required this.progress,
    required this.isCompleted,
    required this.isDark,
    required this.counterLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 24,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCompleted
                    ? AppColors.primary
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: isCompleted
                        ? AppColors.primary.withValues(alpha: 0.05)
                        : (isDark
                              ? AppColors.darkInputBackground
                              : AppColors.inputBackground),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryLight,
                            AppColors.primaryDark,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Text(
                      () {
                        final pct = progress * 100;
                        final text = pct == pct.roundToDouble()
                            ? pct.toStringAsFixed(0)
                            : pct
                                  .toStringAsFixed(2)
                                  .replaceFirst(RegExp(r'0+$'), '')
                                  .replaceFirst(RegExp(r'\.$'), '');
                        return '$text%';
                      }(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isCompleted
                            ? AppColors.primaryDark
                            : AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          counterLabel,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
