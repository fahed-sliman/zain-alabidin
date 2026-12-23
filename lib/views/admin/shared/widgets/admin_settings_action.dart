import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/injection.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../cubits/admin/admin_settings_cubit.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/users_repository.dart';
import '../../../shared/widgets/app_header_bar.dart';
import '../../notifications/admin_notifications_screen.dart';
import '../../settings/admin_settings_screen.dart';

class AdminSettingsAction extends StatelessWidget {
  const AdminSettingsAction({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HeaderCircleButton(
          icon: Icons.notifications_none_rounded,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<dynamic>(
                builder: (_) => const AdminNotificationsScreen(),
              ),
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
