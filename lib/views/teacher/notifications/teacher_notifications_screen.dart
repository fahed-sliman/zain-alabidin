import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../cubits/teacher/teacher_navigation_cubit.dart';
import '../../../data/repositories/notifications_repository.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/notification_model.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_notification_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';

class TeacherNotificationsScreen extends StatefulWidget {
  const TeacherNotificationsScreen({super.key});

  @override
  State<TeacherNotificationsScreen> createState() =>
      _TeacherNotificationsScreenState();
}

class _TeacherNotificationsScreenState
    extends State<TeacherNotificationsScreen> {
  bool _isLoading = true;
  String? _error;
  List<NotificationModel> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final items = await getIt<TeacherRepository>().fetchNotifications();
      if (!mounted) return;
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error.failure.message;
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = AppStrings.errorOccurred;
      });
      return;
    }
    // Mark read best-effort after loading so the bell badge stays cleared.
    try {
      await getIt<NotificationsRepository>().markAllRead();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return AppScreenScaffold(
      title: AppStrings.notificationsTitle,
      onBack: () => Navigator.of(context).pop(),
      body: _isLoading
          ? const AppLoading()
          : _error != null
          ? AppErrorState(message: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: _items.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      children: const [
                        SizedBox(height: 320),
                        AppEmptyState(
                          message: 'لا توجد إشعارات',
                          icon: Icons.notifications_none_rounded,
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppDimensions.p16),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        final normalized = item.type.toLowerCase();
                        final isAnnouncement =
                            normalized.contains('announce') ||
                            normalized.contains('إعلان');
                        final actionLabel = isAnnouncement
                            ? AppStrings.teacherGoToAnnouncements
                            : AppStrings.teacherViewCourse;

                        return AppNotificationCard(
                          notification: item,
                          actionLabel: actionLabel,
                          onActionTap: () {
                            Navigator.of(context).pop();
                            if (isAnnouncement) {
                              context
                                  .read<TeacherNavigationCubit>()
                                  .changeTab(1);
                            }
                          },
                        );
                      },
                    ),
            ),
    );
  }
}
