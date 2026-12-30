import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../cubits/teacher/teacher_sessions_cubit.dart';
import '../../../models/teacher/teacher_session.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../shared/widgets/app_snackbar.dart';

class TeacherSessionFormScreen extends StatefulWidget {
  final String halaqahId;
  final bool hasRecitation;
  final TeacherSession? existingSession;

  const TeacherSessionFormScreen({
    super.key,
    required this.halaqahId,
    required this.hasRecitation,
    this.existingSession,
  });

  @override
  State<TeacherSessionFormScreen> createState() =>
      _TeacherSessionFormScreenState();
}

class _TeacherSessionFormScreenState extends State<TeacherSessionFormScreen> {
  String _normalizeTime(String value) {
    final v = value.trim();
    if (v.isEmpty) return v;
    final parts = v.split(':');
    if (parts.length >= 2) {
      final h = parts[0].padLeft(2, '0');
      final m = parts[1].padLeft(2, '0');
      return '$h:$m';
    }
    return v;
  }

  String _toApiTime(String value) {
    final v = _normalizeTime(value);
    if (v.isEmpty) return v;
    final parts = v.split(':');
    if (parts.length == 2) return '${parts[0]}:${parts[1]}:00';
    if (parts.length >= 3) return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}:${parts[2].padLeft(2, '0')}';
    return v;
  }

  TimeOfDay? _parseTimeOfDay(String value) {
    final parts = _normalizeTime(value).split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay value) {
    return '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  int? _minutesOf(String value) {
    final time = _parseTimeOfDay(value);
    if (time == null) return null;
    return time.hour * 60 + time.minute;
  }

  bool get _isTimeRangeValid {
    final start = _minutesOf(_startTime);
    final end = _minutesOf(_endTime);
    return start != null && end != null && end > start;
  }

  late String _startTime;
  late String _endTime;
  late final String _initialStartTime;
  late final String _initialEndTime;
  late final String _initialNotes;
  late final TextEditingController _notesController;
  bool _isSaving = false;

  bool get _isEdit => widget.existingSession != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingSession;
    final start = _normalizeTime(existing?.startTime ?? '');
    final end = _normalizeTime(existing?.endTime ?? '');
    // Keep any valid time stored by the backend instead of snapping it to a
    // fixed list of preset values.
    _startTime = start.isEmpty ? '10:00' : start;
    _endTime = end.isEmpty ? '12:00' : end;
    _initialStartTime = _startTime;
    _initialEndTime = _endTime;
    _initialNotes = (existing?.notes ?? '').trim();
    _notesController = TextEditingController(text: existing?.notes ?? '');
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool start}) async {
    final current =
        _parseTimeOfDay(start ? _startTime : _endTime) ??
        const TimeOfDay(hour: 10, minute: 0);
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (!mounted || picked == null) return;
    setState(() {
      if (start) {
        _startTime = _formatTime(picked);
      } else {
        _endTime = _formatTime(picked);
      }
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;

    if (!_isTimeRangeValid) {
      AppSnackbar.showError(context, AppStrings.teacherInvalidTimeRange);
      return;
    }

    final cubit = context.read<TeacherSessionsCubit>();
    final notes = _notesController.text.trim();
    if (_isEdit &&
        _startTime == _initialStartTime &&
        _endTime == _initialEndTime &&
        notes == _initialNotes) {
      AppSnackbar.showInfo(context, AppStrings.adminNoChanges);
      return;
    }

    setState(() => _isSaving = true);
    final startTime = _toApiTime(_startTime);
    final endTime = _toApiTime(_endTime);

    try {
      if (_isEdit) {
        await cubit.updateSession(
          widget.existingSession!.copyWith(
            startTime: startTime,
            endTime: endTime,
            notes: notes,
          ),
        );
      } else {
        await cubit.createSession(
          startTime: startTime,
          endTime: endTime,
          notes: notes,
          hasRecitation: widget.hasRecitation,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      final message = e is AppException ? e.failure.message : e.toString().replaceFirst('Exception: ', '');
      AppSnackbar.showError(context, message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: _isEdit
          ? AppStrings.teacherEditSession
          : AppStrings.teacherCreateSession,
      onBack: () => Navigator.of(context).pop(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.p16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            AppCard(
              padding: const EdgeInsets.all(AppDimensions.p16),
              borderRadius: AppDimensions.radiusXL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _TimePickerField(
                          key: const ValueKey('session-start-time'),
                          label: AppStrings.adminSessionStartTime,
                          value: _startTime,
                          onTap: () => _pickTime(start: true),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p12),
                      Expanded(
                        child: _TimePickerField(
                          key: const ValueKey('session-end-time'),
                          label: AppStrings.adminSessionEndTime,
                          value: _endTime,
                          onTap: () => _pickTime(start: false),
                        ),
                      ),
                    ],
                  ),
                  if (!_isTimeRangeValid) ...[
                    const SizedBox(height: AppDimensions.p8),
                    Text(
                      AppStrings.teacherInvalidTimeRange,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.adminRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppDimensions.p16),
                  Row(
                    children: [
                      const Icon(
                        Icons.edit_note_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        AppStrings.teacherNotesLabel,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.p8),
                  TextField(
                    controller: _notesController,
                    maxLines: 5,
                    maxLength: 500,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: AppStrings.teacherExtraNotesHint,
                      counterText: '${_notesController.text.length}/500',
                      filled: true,
                      fillColor: isDark
                          ? AppColors.darkInputBackground
                          : AppColors.inputBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusM,
                        ),
                        borderSide: BorderSide(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusM,
                        ),
                        borderSide: BorderSide(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p20),
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.save_outlined, size: 20),
                label: Text(
                  _isEdit
                      ? AppStrings.teacherSaveEdits
                      : AppStrings.teacherSaveSession,
                  style: const TextStyle(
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
                    borderRadius: BorderRadius.circular(AppDimensions.radiusL),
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

class _TimePickerField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.access_time_rounded,
              color: AppColors.primary,
              size: 16,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.p8),
        Material(
          color: isDark
              ? AppColors.darkInputBackground
              : AppColors.inputBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.p12,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.schedule_rounded,
                    size: 18,
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
