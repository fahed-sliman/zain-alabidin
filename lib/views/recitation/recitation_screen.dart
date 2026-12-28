import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_router.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/date_time_ext.dart';
import '../../cubits/recitation/recitation_cubit.dart';
import '../../cubits/recitation/recitation_state.dart';
import '../../models/course_model.dart';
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
  List<CourseModel>? _cachedCourseSource;
  List<({String label, String? value})>? _cachedCourseOptions;

  @override
  void initState() {
    super.initState();
    context.read<RecitationCubit>().fetchRecitationData();
  }

  List<({String label, String? value})> _courseOptions(RecitationState state) {
    if (!identical(_cachedCourseSource, state.courses) ||
        _cachedCourseOptions == null) {
      _cachedCourseSource = state.courses;
      final enrolled = state.courses.where((c) => c.isEnrolled).toList();
      _cachedCourseOptions = <({String label, String? value})>[
        (label: AppStrings.allOption, value: null),
        ...enrolled.map((course) => (label: course.name, value: course.id)),
      ];
    }
    return _cachedCourseOptions!;
  }

  String _isoFromDisplayDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return '';
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return value;
    final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(value);
    if (m == null) return '';
    final d = m.group(1)!.padLeft(2, '0');
    final mo = m.group(2)!.padLeft(2, '0');
    final y = m.group(3)!;
    return '$y-$mo-$d';
  }

  List<({String label, String? value})> _dateOptionsFor(RecitationState state) {
    final today = todayIso();
    final dates = <String>{};
    for (final r in state.data.records) {
      final iso = _isoFromDisplayDate(r.sessionDate);
      if (iso.isNotEmpty) dates.add(iso);
    }
    if (state.selectedDate != null && state.selectedDate!.isNotEmpty) {
      dates.add(state.selectedDate!);
    }
    final sorted = dates.toList()..sort((a, b) => b.compareTo(a));
    return [
      (label: AppStrings.allOption, value: null),
      ...sorted.map((iso) {
        final label = iso == today ? AppStrings.today : displayDate(iso);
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
                    selectedCourse: state.selectedCourseName,
                    selectedDate: state.selectedDate == null
                        ? null
                        : displayDate(state.selectedDate),
                    courseOptions: _courseOptions(state),
                    dateOptions: _dateOptionsFor(state),
                    onCourseSelected: (choice) =>
                        context.read<RecitationCubit>().filterByCourse(choice),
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
