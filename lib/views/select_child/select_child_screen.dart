import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_masjid/app/app_router.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_dimensions.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/core/services/auth_service.dart';
import 'package:my_masjid/core/services/storage_service.dart';
import 'package:my_masjid/cubits/select_child/select_child_cubit.dart';
import 'package:my_masjid/cubits/select_child/select_child_state.dart';
import 'package:my_masjid/data/repositories/student_repository.dart';
import 'package:my_masjid/views/select_child/widgets/child_card_item.dart';
import 'package:my_masjid/views/shared/widgets/app_loading.dart';
import 'package:my_masjid/views/shared/widgets/background_scaffold.dart';
import 'package:my_masjid/views/shared/widgets/gold_bottom_bar.dart';
import 'package:my_masjid/views/shared/widgets/logo_header.dart';

class SelectChildScreen extends StatelessWidget {
  const SelectChildScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SelectChildCubit(
        studentRepository: getIt<StudentRepository>(),
        storageService: context.read<StorageService>(),
        authService: getIt<AuthService>(),
      ),
      child: BackgroundScaffold(
        showBackground: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p24),
          child: Column(
            children: [
              const LogoHeader(
                title: AppStrings.selectChildTitle,
                subtitle: AppStrings.selectChildSubtitle,
              ),
              const SizedBox(height: AppDimensions.p32),

              Expanded(
                child: BlocConsumer<SelectChildCubit, SelectChildState>(
                  listenWhen: (previous, current) =>
                      current.status == SelectChildStatus.selected,
                  listener: (context, state) {
                    if (state.selectedChild != null) {
                      Navigator.of(context).pushReplacementNamed(
                        AppRoutes.home,
                        arguments: state.selectedChild,
                      );
                    }
                  },
                  builder: (context, state) {
                    switch (state.status) {
                      case SelectChildStatus.initial:
                      case SelectChildStatus.loading:
                        return const AppLoading();

                      case SelectChildStatus.failure:
                        return _MessageView(
                          icon: Icons.error_outline,
                          title: AppStrings.errorOccurred,
                          message:
                              state.failure?.message ??
                              AppStrings.errorOccurred,
                          onRetry: () =>
                              context.read<SelectChildCubit>().loadChildren(),
                        );

                      case SelectChildStatus.empty:
                        return _MessageView(
                          icon: Icons.child_care_outlined,
                          title: AppStrings.noChildrenTitle,
                          message: AppStrings.noChildrenMessage,
                          onRetry: () =>
                              context.read<SelectChildCubit>().loadChildren(),
                        );

                      case SelectChildStatus.success:
                      case SelectChildStatus.selected:
                        return RefreshIndicator(
                          onRefresh: () =>
                              context.read<SelectChildCubit>().loadChildren(),
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            itemCount: state.children.length,
                            itemBuilder: (context, index) {
                              final child = state.children[index];
                              return ChildCardItem(
                                child: child,
                                onTap: () => context
                                    .read<SelectChildCubit>()
                                    .selectChild(child),
                              );
                            },
                          ),
                        );
                    }
                  },
                ),
              ),

              const GoldBottomBar(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onRetry;

  const _MessageView({
    required this.icon,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.p24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: AppDimensions.p16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimensions.p8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppDimensions.p24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }
}
