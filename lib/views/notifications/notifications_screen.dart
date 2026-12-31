import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_router.dart';
import '../../app/injection.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/navigation/navigation_cubit.dart';
import '../../cubits/notifications/notifications_cubit.dart';
import '../../cubits/notifications/notifications_state.dart';
import '../../data/repositories/notifications_repository.dart';
import '../../models/notification_model.dart';
import '../announcements/announcements_screen.dart';
import '../notes/notes_screen.dart';
import '../shared/widgets/app_async_gate.dart';
import '../shared/widgets/app_load_more.dart';
import '../shared/widgets/app_empty_state.dart';
import '../shared/widgets/app_notification_card.dart';
import '../shared/widgets/app_screen_scaffold.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationsCubit? _localCubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = _resolveCubit(context);
      cubit.fetchNotifications().then((_) {
        if (mounted) cubit.markAllRead();
      });
    });
  }

  NotificationsCubit _resolveCubit(BuildContext context) {
    try {
      return context.read<NotificationsCubit>();
    } catch (_) {
      return _localCubit ??= NotificationsCubit(
        notificationsRepository: getIt<NotificationsRepository>(),
      );
    }
  }

  @override
  void dispose() {
    _localCubit?.close();
    super.dispose();
  }

  bool _isAnnouncement(NotificationModel item) {
    final type = item.type.toLowerCase();
    return type.contains('announce') || type.contains('إعلان');
  }

  bool _isRecitation(NotificationModel item) {
    final type = item.type.toLowerCase();
    return type.contains('recit') || type.contains('quran') || type.contains('تسميع');
  }

  bool _isAttendance(NotificationModel item) {
    final type = item.type.toLowerCase();
    final text = '${item.title} ${item.body}'.toLowerCase();
    return type.contains('attend') ||
        type.contains('absence') ||
        type.contains('absent') ||
        type.contains('late') ||
        type.contains('present') ||
        type.contains('حضور') ||
        type.contains('غياب') ||
        type.contains('تأخر') ||
        type.contains('تأخير') ||
        text.contains('حضور') ||
        text.contains('غياب');
  }

  bool _isNote(NotificationModel item) {
    final type = item.type.toLowerCase();
    return type.contains('note') || type.contains('ملاحظة');
  }

  bool _isCourse(NotificationModel item) {
    final type = item.type.toLowerCase();
    return type.contains('course') || type.contains('دورة');
  }

  String _actionLabelFor(NotificationModel item) {
    if (_isAnnouncement(item)) return 'الانتقال إلى الإعلانات';
    if (_isRecitation(item)) return 'عرض التسميع';
    if (_isAttendance(item)) return 'عرض الحضور';
    if (_isNote(item)) return 'عرض الملاحظات';
    if (_isCourse(item)) return 'عرض الدورات';
    return 'عرض التفاصيل';
  }

  void _handleNotificationTap(BuildContext context, NotificationModel item) {
    if (_isAnnouncement(item)) {
      try {
        final nav = context.read<NavigationCubit>();
        Navigator.pop(context);
        nav.changeTab(3);
      } catch (_) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AnnouncementsScreen()),
        );
      }
      return;
    }
    if (_isRecitation(item)) {
      try {
        final nav = context.read<NavigationCubit>();
        Navigator.pop(context);
        nav.changeTab(1);
      } catch (_) {}
      return;
    }
    if (_isAttendance(item)) {
      Navigator.of(context).pushNamed(AppRoutes.attendance);
      return;
    }
    if (_isNote(item)) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NotesScreen()),
      );
      return;
    }
    if (_isCourse(item)) {
      Navigator.of(context).pushNamed(AppRoutes.courses);
    }
  }

  @override
  Widget build(BuildContext context) {
    NotificationsCubit? provided;
    try {
      provided = context.read<NotificationsCubit>();
    } catch (_) {
      provided = null;
    }

    final body = AppScreenScaffold(
      title: AppStrings.notificationsTitle,
      onBack: () => Navigator.pop(context),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          final isLoading = (state.status == NotificationsStatus.loading ||
                  state.status == NotificationsStatus.initial) &&
              state.notifications.isEmpty;
          final hasData = state.notifications.isNotEmpty || state.status == NotificationsStatus.success;
          return AppAsyncGate(
            isLoading: isLoading,
            hasData: hasData,
            errorMessage: state.status == NotificationsStatus.failure
                ? (state.failure?.message ?? AppStrings.errorOccurred)
                : null,
            onRetry: () => context.read<NotificationsCubit>().fetchNotifications(),
            child: state.notifications.isEmpty
                ? RefreshIndicator(
                    onRefresh: () => context.read<NotificationsCubit>().fetchNotifications(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      children: const [
                        SizedBox(height: 320),
                        AppEmptyState(
                          message: AppStrings.noNotifications,
                          icon: Icons.notifications_none_rounded,
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () => context.read<NotificationsCubit>().fetchNotifications(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppDimensions.p16),
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      itemCount: state.notifications.length + 1,
                      itemBuilder: (context, index) {
                        if (index == state.notifications.length) {
                          return AppLoadMore(
                            hasMore: state.hasMore,
                            isLoading: state.isLoadingMore,
                            onPressed: () =>
                                context.read<NotificationsCubit>().loadMore(),
                          );
                        }
                        final item = state.notifications[index];
                        return AppNotificationCard(
                          notification: item,
                          actionLabel: _actionLabelFor(item),
                          showUnreadDot: true,
                          onActionTap: () => _handleNotificationTap(context, item),
                        );
                      },
                    ),
                  ),
          );
        },
      ),
    );

    if (provided != null) return body;
    return BlocProvider<NotificationsCubit>.value(
      value: _localCubit ??= NotificationsCubit(
        notificationsRepository: getIt<NotificationsRepository>(),
      ),
      child: body,
    );
  }
}
