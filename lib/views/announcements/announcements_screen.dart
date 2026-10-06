import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_masjid/views/shared/widgets/app_card.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/announcements/announcements_cubit.dart';
import '../../cubits/announcements/announcements_state.dart';
import '../../models/dashboard_model.dart';
import '../shared/widgets/app_header_bar.dart';
import '../shared/widgets/background_scaffold.dart';
import 'announcement_detail_screen.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      showBackground: true,
      child: Column(
        children: [
          const AppHeaderBar(
            title: AppStrings.announcementsScreenTitle,
            centerTitle: true,
          ),
          Expanded(
            child: BlocBuilder<AnnouncementsCubit, AnnouncementsState>(
              builder: (context, state) {
                if (state.status == AnnouncementsStatus.loading ||
                    state.status == AnnouncementsStatus.initial) {
                  return const Center(child: CircularProgressIndicator());
                }

                final announcements = state.filteredAnnouncements;
                if (announcements.isEmpty) {
                  return const Center(child: Text(AppStrings.noAnnouncements));
                }

                final pinned = announcements.where((a) => a.isPinned).toList();
                final rest = announcements.where((a) => !a.isPinned).toList();

                return ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(AppDimensions.p16),
                  children: [
                    ...pinned.map((a) => _buildCard(context, a)),
                    if (pinned.isNotEmpty)
                      const SizedBox(height: AppDimensions.p24),
                    ...rest.map((a) => _buildCard(context, a)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, AnnouncementModel announcement) {
    return AnnouncementItemCard(
      announcement: announcement,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AnnouncementDetailScreen(announcement: announcement),
        ),
      ),
    );
  }
}

class AnnouncementItemCard extends StatelessWidget {
  final AnnouncementModel announcement;
  final VoidCallback? onTap;

  const AnnouncementItemCard({
    super.key,
    required this.announcement,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p16),
      padding: EdgeInsets.zero,
      borderRadius: AppDimensions.radiusXL,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppDimensions.radiusXL),
            ),
            child: Image.asset(
              announcement.imagePath,
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox(
                width: double.infinity,
                height: 180,
                child: Icon(Icons.image),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (announcement.date.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white10 : AppColors.badgeChipBg,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusS,
                        ),
                      ),
                      child: Text(
                        announcement.date,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white70 : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p12),
                ],
                Text(
                  announcement.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
                if (announcement.description.isNotEmpty) ...[
                  const SizedBox(height: AppDimensions.p8),
                  Text(
                    announcement.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
