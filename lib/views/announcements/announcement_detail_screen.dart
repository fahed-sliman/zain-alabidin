import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/announcement_model.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import 'widgets/hero_image.dart';
import 'widgets/meta_row.dart';

/// Full announcement: hero image, title, date/category row and description.
class AnnouncementDetailScreen extends StatelessWidget {
  final AnnouncementModel announcement;

  const AnnouncementDetailScreen({super.key, required this.announcement});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.announcementDetailsTitle,
      onBack: () => Navigator.pop(context),
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(AppDimensions.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnnouncementCoverImage(imageUrl: announcement.imageUrl),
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
            AnnouncementMetaRow(
              date: announcement.date,
              category: announcement.category,
            ),
            const SizedBox(height: AppDimensions.p20),
            Text(
              announcement.content,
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
    );
  }
}
