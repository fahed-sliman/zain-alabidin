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

class AdminSettingsAction extends StatefulWidget {
  const AdminSettingsAction({super.key});

  @override
  State<AdminSettingsAction> createState() => _AdminSettingsActionState();
}

class _AdminSettingsActionState extends State<AdminSettingsAction> {
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _refreshUnreadCount();
  }

  Future<void> _refreshUnreadCount() async {
    try {
      final count = await getIt<NotificationsRepository>()
          .fetchUnreadNotificationsCount();
      if (!mounted) return;
      setState(() => _unreadCount = count);
    } catch (_) {
      // Keep the header usable when the count endpoint is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HeaderCircleButton(
          icon: Icons.notifications_none_rounded,
          showBadge: _unreadCount > 0,
          onTap: () async {
            await Navigator.of(context).push<dynamic>(
              MaterialPageRoute<dynamic>(
                builder: (_) => const AdminNotificationsScreen(),
              ),
            );
            if (mounted) _refreshUnreadCount();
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
