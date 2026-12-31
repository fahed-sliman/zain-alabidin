import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/announcements/announcements_cubit.dart';
import '../../cubits/announcements/announcements_state.dart';
import '../../models/announcement_model.dart';
import '../shared/widgets/app_empty_state.dart';
import '../shared/widgets/app_error_state.dart';
import '../shared/widgets/app_load_more.dart';
import '../shared/widgets/app_loading.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import 'announcement_detail_screen.dart';
import 'widgets/announcement_item_card.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScreenScaffold(
      title: AppStrings.announcementsScreenTitle,
      body: BlocBuilder<AnnouncementsCubit, AnnouncementsState>(
        builder: (context, state) {
          if (state.status == AnnouncementsStatus.loading ||
              state.status == AnnouncementsStatus.initial) {
            return const AppLoading();
          }

          if (state.status == AnnouncementsStatus.failure) {
            return AppErrorState(
              message: state.failure?.message ?? AppStrings.errorOccurred,
              onRetry: () =>
                  context.read<AnnouncementsCubit>().fetchAnnouncements(),
            );
          }

          final announcements = state.filteredAnnouncements;
          if (announcements.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => context.read<AnnouncementsCubit>().fetchAnnouncements(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                children: const [
                  SizedBox(height: 320),
                  AppEmptyState(
                    message: AppStrings.noAnnouncements,
                    icon: Icons.campaign_outlined,
                  ),
                ],
              ),
            );
          }

          final pinned = announcements.where((a) => a.isPinned).toList();
          final rest = announcements.where((a) => !a.isPinned).toList();

          return RefreshIndicator(
            onRefresh: () => context.read<AnnouncementsCubit>().fetchAnnouncements(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.all(AppDimensions.p16),
              children: [
                ...pinned.map((a) => _buildCard(context, a)),
                if (pinned.isNotEmpty) const SizedBox(height: AppDimensions.p24),
                ...rest.map((a) => _buildCard(context, a)),
                AppLoadMore(
                  hasMore: state.hasMore,
                  isLoading: state.isLoadingMore,
                  onPressed: () =>
                      context.read<AnnouncementsCubit>().loadMore(),
                ),
              ],
            ),
          );
        },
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
