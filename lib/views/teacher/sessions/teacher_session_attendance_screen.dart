import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/teacher/teacher_attendance_record.dart';
import '../../admin/shared/widgets/admin_avatar.dart';
import '../../admin/shared/widgets/admin_status_filter_switch.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';

class TeacherSessionAttendanceScreen extends StatefulWidget {
  final String sessionId;
  final String circleId;

  const TeacherSessionAttendanceScreen({
    super.key,
    required this.sessionId,
    required this.circleId,
  });

  @override
  State<TeacherSessionAttendanceScreen> createState() =>
      _TeacherSessionAttendanceScreenState();
}

class _TeacherSessionAttendanceScreenState
    extends State<TeacherSessionAttendanceScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  List<TeacherAttendanceRecord> _records = [];
  AdminStatusFilter _filter = AdminStatusFilter.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final repo = getIt<TeacherRepository>();
      final members = await repo.fetchHalaqahStudents(widget.circleId);
      final attendanceRecords = await repo.fetchSessionAttendance(
        widget.sessionId,
      );
      if (!mounted) return;
      final byId = <String, TeacherAttendanceRecord>{
        for (final r in attendanceRecords) r.studentId: r,
      };
      final merged = members
          .map((m) {
            final existing = byId[m.id];
            return TeacherAttendanceRecord(
              studentId: m.id,
              studentName: m.name,
              imageUrl: existing?.imageUrl.isNotEmpty == true ? existing!.imageUrl : m.imageUrl,
              isPresent: existing?.isPresent ?? false,
            );
          })
          .toList();
      setState(() {
        _records = merged;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorOccurred)),
      );
    }
  }

  void _setStatus(int index, bool isPresent) {
    setState(() {
      _records[index] = _records[index].copyWith(isPresent: isPresent);
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await getIt<TeacherRepository>().saveSessionAttendance(
        widget.sessionId,
        _records,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.teacherSavedSuccess)),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visibleIndexes = <int>[
      for (var i = 0; i < _records.length; i++)
        if (_filter == AdminStatusFilter.all ||
            (_filter == AdminStatusFilter.active && _records[i].isPresent) ||
            (_filter == AdminStatusFilter.inactive && !_records[i].isPresent))
          i,
    ];

    return AppScreenScaffold(
      title: AppStrings.teacherRecordAttendance,
      onBack: () => Navigator.of(context).pop(),
      body: _isLoading
          ? const AppLoading()
          : _records.isEmpty
          ? const AppEmptyState(
              message: AppStrings.noAttendanceData,
              icon: Icons.checklist_rounded,
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.p16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  AdminStatusFilterSwitch(
                    selected: _filter,
                    onChanged: (v) => setState(() => _filter = v),
                  ),
                  const SizedBox(height: AppDimensions.p8),
                  if (visibleIndexes.isEmpty)
                    const AppEmptyState(
                      message: AppStrings.noAttendanceData,
                      icon: Icons.filter_list_off_rounded,
                    )
                  else
                    ...visibleIndexes.map((index) {
                    final record = _records[index];
                    return AppCard(
                      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.p16,
                        vertical: AppDimensions.p12,
                      ),
                      borderRadius: AppDimensions.radiusXL,
                      child: Row(
                        children: [
                          AdminAvatar(
                            initials: record.studentName.isNotEmpty
                                ? record.studentName.substring(0, 1)
                                : '?',
                            imageUrl: record.imageUrl,
                          ),
                          const SizedBox(width: AppDimensions.p12),
                          Expanded(
                            child: Text(
                              record.studentName,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textDark,
                              ),
                            ),
                          ),
                          _AttendanceToggleChip(
                            label: AppStrings.teacherPresent,
                            selected: record.isPresent,
                            activeColor: AppColors.adminGreen,
                            onTap: () => _setStatus(index, true),
                          ),
                          const SizedBox(width: AppDimensions.p8),
                          _AttendanceToggleChip(
                            label: AppStrings.teacherAbsent,
                            selected: !record.isPresent,
                            activeColor: AppColors.adminRed,
                            onTap: () => _setStatus(index, false),
                          ),
                        ],
                      ),
                    );
                    }),
                  const SizedBox(height: AppDimensions.p16),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: const Icon(Icons.save_outlined, size: 20),
                      label: const Text(
                        AppStrings.teacherSaveAttendance,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.adminGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.p24,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusL,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _AttendanceToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _AttendanceToggleChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.p12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          border: Border.all(color: activeColor, width: 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : activeColor,
          ),
        ),
      ),
    );
  }
}
