import 'package:flutter/material.dart';
import 'package:my_masjid/core/constants/app_colors.dart';
import 'package:my_masjid/views/shared/widgets/app_card.dart';
import 'package:my_masjid/views/shared/widgets/app_header_bar.dart';
import 'package:my_masjid/views/shared/widgets/background_scaffold.dart'
    show BackgroundScaffold;

class SurahListScreen extends StatelessWidget {
  const SurahListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BackgroundScaffold(
      showBackground: true,
      child: Column(
        children: [
          AppHeaderBar(
            title: "السور المحفوظة",
            // centerTitle: true,
            leading: HeaderCircleButton(
              icon: Icons.arrow_forward_ios_rounded,
              onTap: () {
                Navigator.of(context).pop();
              },
              iconSize: 18,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 16.0,
              ),
              children: List.generate(12, (index) {
                // Sample data - replace with your actual data
                final int totalVerses = index == 0 ? 7 : 286;
                final int completedVerses = index == 0 ? 7 : 100;
                final double progress = completedVerses / totalVerses;
                final bool isCompleted = progress == 1.0;

                return AppCard(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      // Surah Badge (Right side in RTL)
                      Container(
                        width: 70,
                        height: 70,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(
                              'assets/images/surah_background.png',
                            ),
                            fit: BoxFit.contain,
                          ),
                        ),
                        child: Stack(
                          children: [
                            // Surah Name in Center
                            Positioned.fill(
                              child: Align(
                                alignment: Alignment.center,
                                child: Text(
                                  _getSurahName(index),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.primaryLight
                                        : Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                            // Surah Number at Bottom Center
                            Positioned(
                              bottom: 8,
                              left: 0,
                              right: 0,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.primaryLight
                                        : Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Surah Info and Progress (Left side in RTL)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Surah Name and Status
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'سورة ${_getSurahName(index)}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: !isDark
                                          ? AppColors.textDark
                                          : AppColors.textLight,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isCompleted)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      // Fixed syntax error and used primary color with opacity
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'مكتملة',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Progress Bar and Verse Count
                            Row(
                              children: [
                                // Verse Count

                                // Progress Bar
                                Expanded(
                                  child: Container(
                                    height: 24,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isCompleted
                                            ? AppColors.primary
                                            : (isDark
                                                  ? AppColors.darkBorder
                                                  : AppColors.lightBorder),
                                        width: 1,
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        // Background
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            color: isCompleted
                                                ? AppColors.primary.withOpacity(
                                                    0.05,
                                                  )
                                                : (isDark
                                                      ? AppColors
                                                            .darkInputBackground
                                                      : AppColors
                                                            .inputBackground),
                                          ),
                                        ),
                                        // Progress Fill (Using ONLY primary colors)
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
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
                                        // Percentage Text
                                        Positioned.fill(
                                          child: Center(
                                            child: Text(
                                              '${(progress * 100).toInt()}%',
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
                                  '$completedVerses/$totalVerses آية',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  String _getSurahName(int index) {
    final List<String> surahNames = [
      'الفاتحة',
      'البقرة',
      'آل عمران',
      'النساء',
      'المائدة',
      'الأنعام',
      'الأعراف',
      'الأنفال',
      'التوبة',
      'يونس',
      'هود',
      'يوسف',
    ];
    return index < surahNames.length
        ? surahNames[index]
        : 'السورة ${index + 1}';
  }
}
