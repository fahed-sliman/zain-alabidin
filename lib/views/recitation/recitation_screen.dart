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

  List<({String label, String? value})> _courseOptions(RecitationState state) {
    return [
      (label: AppStrings.allOption, value: null),
      ...state.surahNames.map((name) => (label: name, value: name)),
    ];
  }

  List<({String label, String? value})> _dateOptions() {
    final now = DateTime.now();
    return [
      (label: AppStrings.allOption, value: null),
      ...List.generate(7, (index) {
        final iso = isoDate(now.subtract(Duration(days: index)));
        final label = iso == todayIso() ? AppStrings.today : displayDate(iso);
        return (label: label, value: iso);
      }),
    ];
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

          return RefreshIndicator(
            onRefresh: () => context.read<RecitationCubit>().fetchRecitationData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.all(AppDimensions.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RecitationFiltersRow(
                    selectedCourse: state.selectedCourse,
                    selectedDate: state.selectedDate == null
                        ? null
                        : displayDate(state.selectedDate),
                    courseOptions: _courseOptions(state),
                    dateOptions: _dateOptions(),
                    onCourseSelected: (choice) =>
                        context.read<RecitationCubit>().filterByName(choice),
                    onDateSelected: (iso) =>
                        context.read<RecitationCubit>().filterByDate(iso),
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
            ),
          );
        },
      ),
    );
  }
}
