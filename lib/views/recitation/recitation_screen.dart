import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/recitation/recitation_cubit.dart';
import '../../cubits/recitation/recitation_state.dart';
import '../shared/widgets/app_header_bar.dart';
import '../shared/widgets/background_scaffold.dart';
import 'widgets/recitation_record_card.dart';
import 'widgets/summary_card.dart';

class RecitationScreen extends StatefulWidget {
  const RecitationScreen({super.key});

  @override
  State<RecitationScreen> createState() => _RecitationScreenState();
}

class _RecitationScreenState extends State<RecitationScreen> {
  @override
  void initState() {
    super.initState();
    context.read<RecitationCubit>().fetchRecitationData();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BackgroundScaffold(
      showBackground: true,
      child: Column(
        children: [
          const AppHeaderBar(
            title: AppStrings.navRecitation,
            centerTitle: true,
          ),
          Expanded(
            child: BlocBuilder<RecitationCubit, RecitationState>(
              builder: (context, state) {
                if (state.status == RecitationStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = state.data;
                if (data == null) {
                  return const Center(child: Text(AppStrings.noData));
                }

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(AppDimensions.p16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dropdown Filters
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تصفية النتائج',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textMuted,
                            ),
                          ),
                          Row(
                            children: [
                              _buildFilterDropdown('الدورة', isDark),
                              const SizedBox(width: AppDimensions.p8),
                              _buildFilterDropdown('التاريخ', isDark),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: AppDimensions.p16),

                      // Section 1: Achievement Summary
                      SummaryCard(
                        summary: data.summary,
                        onViewSurahsTap: () {
                          Navigator.of(context).pushNamed('/surah-list');
                        },
                      ),

                      const SizedBox(height: AppDimensions.p24),

                      // Section 2: Recitation Log Title
                      Text(
                        'سجل التسميع',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: AppDimensions.p12),

                      // Section 3: Records List
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: data.records.length,
                        itemBuilder: (context, index) {
                          return RecitationRecordCard(
                            record: data.records[index],
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.arrow_drop_down,
            color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
            size: 18,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.textLight : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
