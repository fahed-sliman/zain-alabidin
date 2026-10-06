import 'package:flutter/material.dart';
import 'package:my_masjid/core/constants/app_colors.dart';
import 'package:my_masjid/core/constants/app_dimensions.dart';
import 'package:my_masjid/views/shared/widgets/app_header_bar.dart';
import 'package:my_masjid/views/shared/widgets/background_scaffold.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  final List<Map<String, dynamic>> _notes = const [
    {
      'teacher': 'أ. حسن الحموي',
      'desc': 'شفاف داخل المسجد ولعب في أوقات',
      'date': '9/9/2026',
    },
    {
      'teacher': 'أ. محمود الحلبي',
      'desc': 'أحكام تجويد ممتازة وحفظ متقن',
      'date': '9/9/2026',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      showBackground: true,
      child: Column(
        children: [
          AppHeaderBar(
            title: "الملاحظات",
            centerTitle: true,
            leading: HeaderCircleButton(
              icon: Icons.arrow_forward_ios_rounded,
              onTap: () => Navigator.pop(context),
              iconSize: 18,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppDimensions.p16),
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                return _NoteCard(data: _notes[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _NoteCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Theme-driven dynamic colors
    final cardBg = isDark
        ? AppColors.darkCardBackground
        : AppColors.lightCardBackground;
    final primaryTextColor = isDark ? AppColors.textLight : AppColors.textDark;
    final secondaryTextColor = isDark
        ? AppColors.textMutedDark
        : AppColors.textMuted;
    final badgeBg = isDark
        ? AppColors.primary.withValues(alpha: 0.2)
        : AppColors.primary.withValues(alpha: 0.1);
    final badgeTextColor = isDark ? AppColors.primaryLight : AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.center, // Centers the image vertically
        children: [
          // Centered Custom PNG Asset Image
          Container(
            width: 42,
            height: 42,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 1.5),
              color: AppColors.primary.withValues(alpha: 0.08),
            ),
            child: Image.asset(
              'images/notes_icon.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback in case asset path is missing or fails to load
                return const Icon(
                  Icons.edit_note_outlined,
                  color: AppColors.primary,
                  size: 20,
                );
              },
            ),
          ),
          const SizedBox(width: AppDimensions.p12),

          // Content Column with Top-Aligned Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Row inside Content: Teacher Name & Date Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Teacher Name
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'ملاحظة من : ',
                              style: TextStyle(
                                fontWeight: FontWeight.normal,
                                fontSize: 14,
                                color: isDark
                                    ? Colors.white70
                                    : AppColors.textSecondary,
                              ),
                            ),
                            TextSpan(
                              text: data['teacher'] as String,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: primaryTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.p8),

                    // Top-aligned Date Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        data['date'] as String,
                        style: TextStyle(
                          color: badgeTextColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Note Description
                Text(
                  data['desc'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
