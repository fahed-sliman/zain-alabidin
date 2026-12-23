import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/teacher/teacher_home_cubit.dart';
import '../../../models/teacher/teacher_halaqah.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_header_bar.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/background_scaffold.dart';
import '../halaqat/teacher_halaqah_manage_screen.dart';
import '../notifications/teacher_notifications_screen.dart';
import 'widgets/teacher_halaqah_card.dart';

class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BackgroundScaffold(
      showBackground: true,
      child: BlocBuilder<TeacherHomeCubit, TeacherHomeState>(
        builder: (context, state) {
          final teacherName = (state.profile?.name ?? '').trim().isNotEmpty
              ? state.profile!.name
              : AppStrings.teacherRoleLabel;

          return Column(
            children: [
              // Top Header (matches AppHeaderBar height, radius, and color)
              AppHeaderBar(
                centerTitle: false,
                titleWidget: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 17.5,
                      backgroundColor: AppColors.circleBgColor,
                      child: Icon(
                        Icons.person,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.p12),
                    Flexible(
                      child: Text(
                        teacherName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  Material(
                    color: AppColors.circleBgColor,
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                const TeacherNotificationsScreen(),
                          ),
                        );
                      },
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.adminRed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Segmented Toggle: حلقات القرآن / الحلقات العلمية
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.p20,
                  vertical: AppDimensions.p20,
                ),
                child: Container(
                  height: 50,
                  width: 300,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCardBackground : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SegmentTab(
                          label: AppStrings.teacherQuranHalaqat,
                          isSelected:
                              state.selectedType == TeacherHalaqahType.quran,
                          onTap: () => context
                              .read<TeacherHomeCubit>()
                              .selectType(TeacherHalaqahType.quran),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SegmentTab(
                          label: AppStrings.teacherScientificHalaqat,
                          isSelected:
                              state.selectedType ==
                              TeacherHalaqahType.scientific,
                          onTap: () => context
                              .read<TeacherHomeCubit>()
                              .selectType(TeacherHalaqahType.scientific),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Halaqat List
              Expanded(child: _buildBody(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, TeacherHomeState state) {
    if (state.status == TeacherHomeStatus.loading ||
        state.status == TeacherHomeStatus.initial) {
      return const AppLoading();
    }

    if (state.status == TeacherHomeStatus.failure) {
      return AppErrorState(
        message: state.errorMessage ?? AppStrings.errorOccurred,
        onRetry: () => context.read<TeacherHomeCubit>().load(),
      );
    }

    final items = state.filteredHalaqat;
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<TeacherHomeCubit>().load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          children: const [
            SizedBox(height: 320),
            AppEmptyState(
              message: AppStrings.teacherNoHalaqat,
              icon: Icons.menu_book_rounded,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<TeacherHomeCubit>().load(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.p20,
          0,
          AppDimensions.p20,
          AppDimensions.p20,
        ),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final halaqah = items[index];
          return TeacherHalaqahCard(
            halaqah: halaqah,
            onView: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TeacherHalaqahManageScreen(halaqah: halaqah),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.adminGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isSelected
                ? Colors.white
                : (isDark ? AppColors.textMutedDark : AppColors.textMuted),
          ),
        ),
      ),
    );
  }
}
