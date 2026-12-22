import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../models/admin/admin_student.dart';
import '../../../models/attendance_model.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_filter_chip.dart';
import '../../shared/widgets/app_filters_row.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../shared/widgets/app_section_title.dart';
import '../../attendance/widgets/attendance_record_card.dart';
import '../../attendance/widgets/attendance_summary_card.dart';

class AdminStudentAttendanceScreen extends StatefulWidget {
  final AdminStudent student;

  const AdminStudentAttendanceScreen({super.key, required this.student});

  @override
  State<AdminStudentAttendanceScreen> createState() =>
      _AdminStudentAttendanceScreenState();
}

class _AdminStudentAttendanceScreenState
    extends State<AdminStudentAttendanceScreen> {
  bool _loading = true;
  String? _error;
  AttendancePageData _page = const AttendancePageData.empty();
  String? _selectedCourse;
  AttendanceKind? _selectedStatus;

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
      final page = await getIt<AdminReadRepository>().fetchStudentAttendancePage(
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

  List<AttendanceRecord> get _filteredRecords {
    return _page.records.where((r) {
      final byCourse =
          _selectedCourse == null || _selectedCourse == r.courseName;
      final byStatus = _selectedStatus == null || _selectedStatus == r.kind;
      return byCourse && byStatus;
    }).toList();
  }

  List<({String label, String? value})> get _courseOptions {
    final names = _page.records
        .map((r) => r.courseName)
        .where((name) => name.trim().isNotEmpty)
        .toSet()
        .toList();
    return [
      (label: AppStrings.allOption, value: null),
      ...names.map((name) => (label: name, value: name)),
    ];
  }

  String _statusLabel(AttendanceKind? kind) {
    return switch (kind) {
      AttendanceKind.present => AppStrings.presentStatus,
      AttendanceKind.absent => AppStrings.absentStatus,
      AttendanceKind.late => AppStrings.lateStatus,
      null => AppStrings.allOption,
    };
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredRecords;

    return AppScreenScaffold(
      title: AppStrings.attendanceLog,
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
                        AppFiltersRow(
                          label: AppStrings.filterResults,
                          chips: [
                            AppFilterDropdown<String?>(
                              label: _selectedCourse ?? AppStrings.allCourses,
                              isSelected: _selectedCourse != null,
                              options: _courseOptions,
                              onSelected: (value) =>
                                  setState(() => _selectedCourse = value),
                            ),
                            AppFilterDropdown<AttendanceKind?>(
                              label: _selectedStatus == null
                                  ? AppStrings.allStatuses
                                  : _statusLabel(_selectedStatus),
                              isSelected: _selectedStatus != null,
                              options: [
                                (label: AppStrings.allOption, value: null),
                                (
                                  label: AppStrings.presentStatus,
                                  value: AttendanceKind.present,
                                ),
                                (
                                  label: AppStrings.absentStatus,
                                  value: AttendanceKind.absent,
                                ),
                                (
                                  label: AppStrings.lateStatus,
                                  value: AttendanceKind.late,
                                ),
                              ],
                              onSelected: (value) =>
                                  setState(() => _selectedStatus = value),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.p16),
                        AttendanceSummaryCard(summary: _page.summary),
                        const SizedBox(height: AppDimensions.p24),
                        const AppSectionTitle(title: AppStrings.attendanceLog),
                        const SizedBox(height: AppDimensions.p12),
                        if (filtered.isEmpty)
                          const AppEmptyState(
                            message: AppStrings.noAttendanceData,
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              return AttendanceRecordCard(
                                record: filtered[index],
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
