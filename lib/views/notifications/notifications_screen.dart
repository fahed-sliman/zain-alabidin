import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/injection.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/notifications/notifications_cubit.dart';
import '../../cubits/notifications/notifications_state.dart';
import '../../data/repositories/notifications_repository.dart';
import '../shared/widgets/app_empty_state.dart';
import '../shared/widgets/app_error_state.dart';
import '../shared/widgets/app_loading.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import 'widgets/notification_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit(
        notificationsRepository: getIt<NotificationsRepository>(),
      )..fetchNotifications(),
      child: AppScreenScaffold(
        title: AppStrings.notificationsTitle,
        onBack: () => Navigator.pop(context),
        body: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) {
            if (state.status == NotificationsStatus.loading ||
                state.status == NotificationsStatus.initial) {
              return const AppLoading();
            }

            if (state.status == NotificationsStatus.failure) {
              return AppErrorState(
                message: state.failure?.message ?? AppStrings.errorOccurred,
                onRetry: () =>
                    context.read<NotificationsCubit>().fetchNotifications(),
              );
            }

            if (state.notifications.isEmpty) {
              return RefreshIndicator(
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
              );
            }

            return RefreshIndicator(
              onRefresh: () => context.read<NotificationsCubit>().fetchNotifications(),
              child: ListView.builder(
                padding: const EdgeInsets.all(AppDimensions.p16),
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                itemCount: state.notifications.length,
                itemBuilder: (context, index) {
                  return NotificationCard(
                    notification: state.notifications[index],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
