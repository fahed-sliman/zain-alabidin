import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_list_cubit.dart';
import '../../../models/admin/admin_announcement.dart';
import '../../../models/announcement_model.dart';
import '../../announcements/announcement_detail_screen.dart';
import '../../announcements/widgets/announcement_item_card.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_load_more.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_search_field.dart';
import '../shared/widgets/admin_settings_action.dart';
import 'create_announcement_screen.dart';
import 'edit_announcement_screen.dart';

class AdminAnnouncementsScreen extends StatefulWidget {
  const AdminAnnouncementsScreen({super.key});

  @override
  State<AdminAnnouncementsScreen> createState() =>
      _AdminAnnouncementsScreenState();
}

class _AdminAnnouncementsScreenState extends State<AdminAnnouncementsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AdminListCubit<AdminAnnouncement>>().fetchItems();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fabAccent = isDark ? AppColors.primaryLight : AppColors.primary;

    return AppScreenScaffold(
      title: AppStrings.adminAnnouncementsTitle,
      actions: const [AdminSettingsAction()],
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? AppColors.darkCardBackground : Colors.white,
        foregroundColor: fabAccent,
        elevation: 3,
        shape: CircleBorder(side: BorderSide(color: fabAccent, width: 2)),
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => const AdminCreateAnnouncementScreen(),
            ),
          );
          if (created == true && context.mounted) {
            context.read<AdminListCubit<AdminAnnouncement>>().fetchItems();
          }
        },
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body:
          BlocBuilder<
            AdminListCubit<AdminAnnouncement>,
            AdminListState<AdminAnnouncement>
          >(
            builder: (context, state) {
              final isLoading = (state.status == AdminListStatus.loading ||
                      state.status == AdminListStatus.initial) &&
                  state.items.isEmpty;
              final hasData = state.items.isNotEmpty || state.status == AdminListStatus.success;
              return AppAsyncGate(
                isLoading: isLoading,
                hasData: hasData,
                errorMessage: state.status == AdminListStatus.failure
                    ? (state.failure?.message ?? AppStrings.errorOccurred)
                    : null,
                onRetry: () => context
                    .read<AdminListCubit<AdminAnnouncement>>()
                    .fetchItems(),
                child: Builder(builder: (context) {
                  final cubit = context.read<AdminListCubit<AdminAnnouncement>>();
                  final announcements = cubit.visibleItems;
                  if (announcements.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () => context.read<AdminListCubit<AdminAnnouncement>>().fetchItems(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        children: const [
                          SizedBox(height: 320),
                          AppEmptyState(
                            message: AppStrings.adminNoAnnouncements,
                            icon: Icons.campaign_outlined,
                          ),
                        ],
                      ),
                    );
                  }

                  final pinned = announcements.where((a) => a.isPinned).toList();
                  final rest = announcements.where((a) => !a.isPinned).toList();

                  Future<void> openEdit(AdminAnnouncement a) async {
                    final changed = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => AdminEditAnnouncementScreen(announcement: a),
                      ),
                    );
                    if (changed == true && context.mounted) {
                      context.read<AdminListCubit<AdminAnnouncement>>().fetchItems();
                    }
                  }

                  void openDetail(AdminAnnouncement a) {
                    final model = AnnouncementModel(
                      id: a.id,
                      title: a.title,
                      content: a.content,
                      date: a.date,
                      imageUrl: a.imageUrl,
                      category: a.category,
                      isPinned: a.isPinned,
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AnnouncementDetailScreen(announcement: model),
                      ),
                    );
                  }

                  Widget buildCard(AdminAnnouncement a) {
                    final model = AnnouncementModel(
                      id: a.id,
                      title: a.title,
                      content: a.content,
                      date: a.date,
                      imageUrl: a.imageUrl,
                      category: a.category,
                      isPinned: a.isPinned,
                    );
                    return Stack(
                      children: [
                        AnnouncementItemCard(
                          announcement: model,
                          onTap: () => openDetail(a),
                        ),
                        PositionedDirectional(
                          top: AppDimensions.p10,
                          end: AppDimensions.p10,
                          child: Material(
                            color: (isDark ? AppColors.darkCardBackground : Colors.white)
                                .withValues(alpha: 0.92),
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: AppStrings.adminEditAnnouncement,
                              onPressed: () => openEdit(a),
                              icon: Icon(
                                Icons.edit_rounded,
                                size: 18,
                                color: isDark ? AppColors.primaryLight : AppColors.primary,
                              ),
                              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => context.read<AdminListCubit<AdminAnnouncement>>().fetchItems(),
                    child: ListView(
                      padding: const EdgeInsets.all(AppDimensions.p16),
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      children: [
                        AdminSearchField(
                          hint: AppStrings.adminSearchAnnouncements,
                          onChanged: (query) => cubit.search(query),
                        ),
                        ...pinned.map(buildCard),
                        if (pinned.isNotEmpty && rest.isNotEmpty)
                          const SizedBox(height: AppDimensions.p12),
                        ...rest.map(buildCard),
                        AppLoadMore(
                          hasMore: state.hasMore,
                          isLoading: state.isLoadingMore,
                          onPressed: () => cubit.loadMore(),
                        ),
                      ],
                    ),
                  );
                }),
              );
            },
          ),
    );
  }
}
