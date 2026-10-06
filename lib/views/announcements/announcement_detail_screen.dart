import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/dashboard_model.dart';
import '../shared/widgets/app_header_bar.dart';
import '../shared/widgets/background_scaffold.dart';

/// Full announcement: hero image, title, date and the full description.
class AnnouncementDetailScreen extends StatelessWidget {
  final AnnouncementModel announcement;

  const AnnouncementDetailScreen({
    super.key,
    required this.announcement,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BackgroundScaffold(
      showBackground: true,
      resizeToAvoidBottomInset: false,
      child: Column(
        children: [
          AppHeaderBar(
            title: AppStrings.announcementDetailsTitle,
            centerTitle: true,
            leading: HeaderCircleButton(
              icon: Icons.arrow_forward_ios_rounded,
              onTap: () => Navigator.pop(context),
              iconSize: 18,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(AppDimensions.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusXL),
                    child: SizedBox(
                      width: double.infinity,
                      height: 180,
                      child: announcement.imagePath.isEmpty
                          ? _placeholder()
                          : Image.asset(
                              announcement.imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _placeholder(),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p20),
                  Text(
                    announcement.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p12),
                  Row(
                    children: [
                      if (announcement.date.isNotEmpty) ...[
                        const Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: AppColors.accentGold,
                        ),
                        const SizedBox(width: AppDimensions.p4),
                        Text(
                          announcement.date,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.textMutedDark
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                      if (announcement.category.isNotEmpty) ...[
                        const SizedBox(width: AppDimensions.p12),
                        const Icon(
                          Icons.label_rounded,
                          size: 14,
                          color: AppColors.accentGold,
                        ),
                        const SizedBox(width: AppDimensions.p4),
                        Text(
                          announcement.category,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.textMutedDark
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppDimensions.p20),
                  Text(
                    announcement.description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.8,
                      color: isDark ? Colors.white70 : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.avatarBg,
      child: const Icon(
        Icons.campaign_rounded,
        size: 48,
        color: AppColors.primary,
      ),
    );
  }
}
