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
  static const List<String> _timeOptions = [
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '16:00',
    '17:00',
    '18:00',
    '19:00',
  ];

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

  late String _startTime;
  late String _endTime;
  late final TextEditingController _notesController;
  bool _isSaving = false;

  bool get _isEdit => widget.existingSession != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingSession;
    final start = _normalizeTime(existing?.startTime ?? '');
    final end = _normalizeTime(existing?.endTime ?? '');
    _startTime = _timeOptions.contains(start) ? start : '10:00';
    _endTime = _timeOptions.contains(end) ? end : '12:00';
    _notesController = TextEditingController(text: existing?.notes ?? '');
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final cubit = context.read<TeacherSessionsCubit>();
    final notes = _notesController.text.trim();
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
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
                        child: _TimeDropdownField(
                          label: AppStrings.adminSessionStartTime,
                          value: _startTime,
                          options: _timeOptions,
                          onChanged: (v) {
                            if (v != null) setState(() => _startTime = v);
                          },
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p12),
                      Expanded(
                        child: _TimeDropdownField(
                          label: AppStrings.adminSessionEndTime,
                          value: _endTime,
                          options: _timeOptions,
                          onChanged: (v) {
                            if (v != null) setState(() => _endTime = v);
                          },
                        ),
                      ),
                    ],
                  ),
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

class _TimeDropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const _TimeDropdownField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p12),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkInputBackground
                : AppColors.inputBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: options
                  .map(
                    (t) => DropdownMenuItem<String>(
                      value: t,
                      child: Text(
                        t,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
