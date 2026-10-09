import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_router.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/date_time_ext.dart';
import '../../cubits/recitation/recitation_cubit.dart';
import '../../cubits/recitation/recitation_state.dart';
import '../shared/widgets/app_empty_state.dart';
import '../shared/widgets/app_error_state.dart';
import '../shared/widgets/app_loading.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/app_section_title.dart';
import 'widgets/filter_row.dart';
import 'widgets/record_list.dart';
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

  Future<void> _pickSurah(RecitationState state) async {
    final cubit = context.read<RecitationCubit>();
    final choice = await showModalBottomSheet<String?>(
      context: context,
      builder: (sheetContext) => _OptionSheet(
        title: AppStrings.chooseSurah,
        options: state.surahNames,
      ),
    );
    cubit.filterByName(choice);
  }

  Future<void> _pickDate() async {
    final cubit = context.read<RecitationCubit>();
    final now = DateTime.now();
    final choices = List.generate(
      7,
      (index) => now.subtract(Duration(days: index)),
    );
    final labels = choices.map((date) {
      final iso = isoDate(date);
      return iso == todayIso() ? AppStrings.today : displayDate(iso);
    }).toList();

    final choice = await showModalBottomSheet<String?>(
      context: context,
      builder: (sheetContext) =>
          _OptionSheet(title: AppStrings.chooseDate, options: labels),
    );

    if (choice == null) {
      await cubit.filterByDate(null);
      return;
    }

    final index = labels.indexOf(choice);
    if (index >= 0) {
      await cubit.filterByDate(isoDate(choices[index]));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScreenScaffold(
      title: AppStrings.navRecitation,
      body: BlocBuilder<RecitationCubit, RecitationState>(
        builder: (context, state) {
          if (state.status == RecitationStatus.loading ||
              state.status == RecitationStatus.initial) {
            return const AppLoading();
          }

          if (state.status == RecitationStatus.failure) {
            return AppErrorState(
              message: state.failure?.message ?? AppStrings.errorOccurred,
              onRetry: () =>
                  context.read<RecitationCubit>().fetchRecitationData(),
            );
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(AppDimensions.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RecitationFiltersRow(
                  selectedCourse: state.selectedCourse,
                  selectedDate: state.selectedDate == null
                      ? null
                      : displayDate(state.selectedDate),
                  onCourseTap: () => _pickSurah(state),
                  onDateTap: _pickDate,
                ),
                const SizedBox(height: AppDimensions.p16),
                SummaryCard(
                  summary: state.data.summary,
                  onViewSurahsTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.surahList);
                  },
                ),
                const SizedBox(height: AppDimensions.p24),
                const AppSectionTitle(title: AppStrings.recitationLog),
                const SizedBox(height: AppDimensions.p12),
                if (state.records.isEmpty)
                  const AppEmptyState(
                    message: AppStrings.noData,
                    icon: Icons.menu_book_outlined,
                  )
                else
                  RecitationRecordList(records: state.records),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Shared bottom-sheet list used by the recitation filters. Pops `null` when
/// the "الكل" row (or the backdrop) is chosen.
class _OptionSheet extends StatelessWidget {
  final String title;
  final List<String> options;

  const _OptionSheet({required this.title, required this.options});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.p16),
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: options.length + 1,
              itemBuilder: (context, index) {
                final isAll = index == 0;
                final entry = isAll ? AppStrings.allOption : options[index - 1];
                return ListTile(
                  title: Text(entry),
                  textColor: isDark ? Colors.white : null,
                  onTap: () => Navigator.of(context).pop(isAll ? null : entry),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
