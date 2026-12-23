import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/injection.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/progress/progress_cubit.dart';
import '../../cubits/progress/progress_state.dart';
import '../../data/repositories/progress_repository.dart';
import '../shared/widgets/app_empty_state.dart';
import '../shared/widgets/app_error_state.dart';
import '../shared/widgets/app_loading.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import 'widgets/surah_progress_tile.dart';

class SurahListScreen extends StatelessWidget {
  const SurahListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProgressCubit(progressRepository: getIt<ProgressRepository>())
            ..fetchSurahProgress(),
      child: AppScreenScaffold(
        title: AppStrings.savedSurahsTitle,
        onBack: () => Navigator.of(context).pop(),
        body: BlocBuilder<ProgressCubit, ProgressState>(
          builder: (context, state) {
            if (state.status == ProgressStatus.loading ||
                state.status == ProgressStatus.initial) {
              return const AppLoading();
            }

            if (state.status == ProgressStatus.failure) {
              return AppErrorState(
                message: state.failure?.message ?? AppStrings.errorOccurred,
                onRetry: () =>
                    context.read<ProgressCubit>().fetchSurahProgress(),
              );
            }

            if (state.surahs.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => context.read<ProgressCubit>().fetchSurahProgress(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  children: const [
                    SizedBox(height: 320),
                    AppEmptyState(
                      message: AppStrings.noSurahProgress,
                      icon: Icons.menu_book_outlined,
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => context.read<ProgressCubit>().fetchSurahProgress(),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.p8,
                  horizontal: AppDimensions.p16,
                ),
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                itemCount: state.surahs.length,
                itemBuilder: (context, index) {
                  return SurahProgressTile(
                    index: index,
                    surah: state.surahs[index],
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
