import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/injection.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../cubits/admin/admin_settings_cubit.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/notifications_repository.dart';
import '../../../../data/repositories/users_repository.dart';
import '../../../shared/widgets/app_header_bar.dart';
import '../../notifications/admin_notifications_screen.dart';
import '../../settings/admin_settings_screen.dart';

/// Shared unread count across all Admin tabs so clearing the badge on one tab
/// immediately clears every Admin header and avoids 5 duplicate requests.
class AdminUnreadBadge {
  AdminUnreadBadge._();

  static final ValueNotifier<int> count = ValueNotifier<int>(0);
  static bool _inFlight = false;
  static DateTime? _lastFetchedAt;

  static void clear() {
    count.value = 0;
    _lastFetchedAt = DateTime.now();
  }

  static Future<void> refresh({bool force = false}) async {
    if (_inFlight) return;
    final last = _lastFetchedAt;
    if (!force &&
        last != null &&
        DateTime.now().difference(last) < const Duration(seconds: 15)) {
      return;
    }
    _inFlight = true;
    try {
      final unread = await getIt<NotificationsRepository>()
          .fetchUnreadNotificationsCount();
      count.value = unread;
      _lastFetchedAt = DateTime.now();
    } catch (_) {
      // Keep the header usable when the count endpoint is unavailable.
    } finally {
      _inFlight = false;
    }
  }
}

class AdminSettingsAction extends StatefulWidget {
  const AdminSettingsAction({super.key});

  @override
  State<AdminSettingsAction> createState() => _AdminSettingsActionState();
}

class _AdminSettingsActionState extends State<AdminSettingsAction> {
  @override
  void initState() {
    super.initState();
    AdminUnreadBadge.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ValueListenableBuilder<int>(
          valueListenable: AdminUnreadBadge.count,
          builder: (context, unreadCount, _) {
            return HeaderCircleButton(
              icon: Icons.notifications_none_rounded,
              showBadge: unreadCount > 0,
              badgeCount: unreadCount,
              onTap: () async {
                AdminUnreadBadge.clear();
                await Navigator.of(context).push<dynamic>(
                  MaterialPageRoute<dynamic>(
                    builder: (_) => const AdminNotificationsScreen(),
                  ),
                );
                if (mounted) AdminUnreadBadge.refresh(force: true);
              },
            );
          },
        ),
        const SizedBox(width: 8),
        HeaderCircleButton(
          icon: Icons.person_outline_rounded,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<dynamic>(
                builder: (_) => BlocProvider(
                  create: (_) => AdminSettingsCubit(
                    authService: getIt<AuthService>(),
                    storageService: getIt<StorageService>(),
                    usersRepository: getIt<UsersRepository>(),
                    authRepository: getIt<AuthRepository>(),
                  )..loadProfile(),
                  child: const AdminSettingsScreen(),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
