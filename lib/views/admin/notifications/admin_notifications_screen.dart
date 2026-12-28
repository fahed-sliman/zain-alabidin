import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/services/admin_cache_service.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_data_cubit.dart';
import '../../../cubits/admin/admin_navigation_cubit.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../data/repositories/notifications_repository.dart';
import '../../../models/notification_model.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_notification_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../admin_gate.dart';
import '../shared/widgets/admin_bottom_navigation.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() =>
      _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await getIt<NotificationsRepository>().markAllRead();
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminDataCubit<NotificationModel>>(
      create: (_) => AdminDataCubit<NotificationModel>(
        fetch: () => getIt<AdminReadRepository>().fetchNotifications(),
        readCache: () async {
          final cache = getIt<AdminCacheService>();
          final cached = await cache.readMapList('admin_notifications');
          if (cached == null) return null;
          return cached.map(NotificationModel.fromJson).toList();
        },
        writeCache: (items) async {
          final cache = getIt<AdminCacheService>();
          await cache.writeJson('admin_notifications', items.map((e) => e.toJson()).toList());
        },
      )..load(),
      child: const _AdminNotificationsView(),
    );
  }
}

class _AdminNotificationsView extends StatelessWidget {
  const _AdminNotificationsView();

  String _actionLabelFor(String type) {
    final normalized = type.toLowerCase();
    if (normalized.contains('announce') || normalized.contains('إعلان')) {
      return 'الانتقال إلى الإعلانات';
    }
    if (normalized.contains('course') || normalized.contains('دورة')) {
      return 'عرض الدورة';
    }
    return 'عرض التفاصيل';
  }

  void _handleTap(BuildContext context, NotificationModel item) {
    final normalized = item.type.toLowerCase();
    if (normalized.contains('announce') || normalized.contains('إعلان')) {
      try {
        final isSuperAdmin = AdminRoleScope.isSuperAdminOf(context);
        final tabs = AdminBottomNavigation.visibleItems(
          isSuperAdmin: isSuperAdmin,
        );
        final index = tabs.indexWhere((t) => t.tab == AdminTab.announcements);
        final nav = context.read<AdminNavigationCubit>();
        Navigator.of(context).popUntil((route) => route.isFirst);
        if (index >= 0) nav.changeTab(index);
        return;
      } catch (_) {}
    }
    if (normalized.contains('course') || normalized.contains('دورة')) {
      try {
        final nav = context.read<AdminNavigationCubit>();
        Navigator.of(context).popUntil((route) => route.isFirst);
        nav.changeTab(0);
        return;
      } catch (_) {}
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminDataCubit<NotificationModel>>().state;

    return AppScreenScaffold(
      title: AppStrings.notificationsTitle,
      onBack: () => Navigator.of(context).pop(),
      body: _buildBody(context, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AdminDataState<NotificationModel> state,
  ) {
    final isLoading = (state.status == AdminDataStatus.loading ||
            state.status == AdminDataStatus.initial) &&
        state.items.isEmpty;
    final hasData = state.items.isNotEmpty || state.status == AdminDataStatus.success;
    return AppAsyncGate(
      isLoading: isLoading,
      hasData: hasData,
      errorMessage: state.status == AdminDataStatus.failure
          ? (state.failure?.message ?? 'تعذر تحميل الإشعارات')
          : null,
      onRetry: () => context.read<AdminDataCubit<NotificationModel>>().load(),
      child: Builder(builder: (context) {
        if (state.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => context.read<AdminDataCubit<NotificationModel>>().load(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              children: const [
                SizedBox(height: 320),
                AppEmptyState(
                  message: 'لا توجد إشعارات',
                  icon: Icons.notifications_none_rounded,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => context.read<AdminDataCubit<NotificationModel>>().load(),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppDimensions.p16),
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            itemCount: state.items.length,
            itemBuilder: (context, index) {
              final item = state.items[index];
              return AppNotificationCard(
                notification: item,
                actionLabel: _actionLabelFor(item.type),
                onActionTap: () => _handleTap(context, item),
              );
            },
          ),
        );
      }),
    );
  }
}
