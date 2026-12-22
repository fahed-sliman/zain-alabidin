import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../models/admin/admin_student.dart';
import '../../../models/recitation_model.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../shared/widgets/app_section_title.dart';
import '../../recitation/widgets/filter_row.dart';
import '../../recitation/widgets/record_list.dart';
import '../../recitation/widgets/summary_card.dart';
import 'student_surah_progress_screen.dart';

class AdminStudentRecitationScreen extends StatefulWidget {
  final AdminStudent student;

  const AdminStudentRecitationScreen({super.key, required this.student});

  @override
  State<AdminStudentRecitationScreen> createState() =>
      _AdminStudentRecitationScreenState();
}

class _AdminStudentRecitationScreenState
    extends State<AdminStudentRecitationScreen> {
  bool _loading = true;
  String? _error;
  RecitationPageData _page = const RecitationPageData.empty();
  String? _selectedSurah;
  String? _selectedDate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await getIt<AdminReadRepository>().fetchStudentRecitationPage(
        widget.student.id,
      );
      if (!mounted) return;
      setState(() {
        _page = page;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<({String label, String? value})> get _dateOptions {
    final seen = <String>{};
    final options = <({String label, String? value})>[
      (label: AppStrings.allOption, value: null),
    ];
    for (final r in _page.records) {
      final key = r.sessionDate.trim();
      if (key.isEmpty || !seen.add(key)) continue;
      options.add((label: key, value: key));
    }
    return options;
  }

  List<({String label, String? value})> get _surahOptions {
    return [
      (label: AppStrings.allOption, value: null),
      ..._page.surahNames.map((name) => (label: name, value: name)),
    ];
  }

  List<RecitationRecord> get _filtered {
    return _page.records.where((r) {
      final bySurah = _selectedSurah == null || _selectedSurah == r.surahName;
      final byDate = _selectedDate == null ||
          _selectedDate!.isEmpty ||
          r.sessionDate.trim() == _selectedDate;
      return bySurah && byDate;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return AppScreenScaffold(
      title: AppStrings.recitationLog,
      onBack: () => Navigator.of(context).pop(),
      body: _loading
          ? const AppLoading()
          : _error != null
              ? AppErrorState(
                  message: AppStrings.errorOccurred,
                  onRetry: _load,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.all(AppDimensions.p16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RecitationFiltersRow(
                          selectedCourse: _selectedSurah,
                          selectedDate: _selectedDate,
                          courseOptions: _surahOptions,
                          dateOptions: _dateOptions,
                          onCourseSelected: (value) =>
                              setState(() => _selectedSurah = value),
                          onDateSelected: (value) =>
                              setState(() => _selectedDate = value),
                        ),
                        const SizedBox(height: AppDimensions.p16),
                        SummaryCard(
                          summary: _page.summary,
                          onViewSurahsTap: widget.student.hasId
                              ? () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AdminStudentSurahProgressScreen(
                                        student: widget.student,
                                      ),
                                    ),
                                  );
                                }
                              : null,
                        ),
                        const SizedBox(height: AppDimensions.p24),
                        const AppSectionTitle(title: AppStrings.recitationLog),
                        const SizedBox(height: AppDimensions.p12),
                        if (filtered.isEmpty)
                          const AppEmptyState(message: AppStrings.noData)
                        else
                          RecitationRecordList(records: filtered),
                      ],
                    ),
                  ),
                ),
    );
  }
}
