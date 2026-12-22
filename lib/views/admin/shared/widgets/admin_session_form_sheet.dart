import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/admin/admin_halaqah.dart';
import '../../../../models/admin/admin_session.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

class AdminSessionFormResult {
  final String startTime;
  final String endTime;
  final String notes;

  const AdminSessionFormResult({
    required this.startTime,
    required this.endTime,
    required this.notes,
  });
}

int? _timeToMinutes(String value) {
  final parts = value.trim().split(':');
  if (parts.length < 2) return null;
  final hours = int.tryParse(parts[0]);
  final minutes = int.tryParse(parts[1]);
  if (hours == null || minutes == null) return null;
  if (hours < 0 || hours > 23 || minutes < 0 || minutes > 59) return null;
  return hours * 60 + minutes;
}

Future<AdminSessionFormResult?> showAdminSessionFormSheet({
  required BuildContext context,
  required String title,
  required AdminHalaqah halaqah,
  AdminSession? session,
}) {
  return showModalBottomSheet<AdminSessionFormResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AdminSessionFormSheet(
      title: title,
      halaqah: halaqah,
      session: session,
    ),
  );
}

class _AdminSessionFormSheet extends StatefulWidget {
  final String title;
  final AdminHalaqah halaqah;
  final AdminSession? session;

  const _AdminSessionFormSheet({
    required this.title,
    required this.halaqah,
    this.session,
  });

  @override
  State<_AdminSessionFormSheet> createState() => _AdminSessionFormSheetState();
}

class _AdminSessionFormSheetState extends State<_AdminSessionFormSheet> {
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  late final TextEditingController _notesController;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _startController = TextEditingController(
      text:
          widget.session?.startTime ?? AppStrings.adminSessionDefaultStartTime,
    );
    _endController = TextEditingController(
      text: widget.session?.endTime ?? AppStrings.adminSessionDefaultEndTime,
    );
    _notesController = TextEditingController(text: widget.session?.notes ?? '');
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _clearValidationError(String _) {
    if (_validationError != null) {
      setState(() => _validationError = null);
    }
  }

  void _submit() {
    final start = _startController.text.trim();
    final end = _endController.text.trim();

    if (start.isEmpty) {
      setState(
        () => _validationError = AppStrings.adminSessionStartTimeRequired,
      );
      return;
    }
    if (end.isEmpty) {
      setState(() => _validationError = AppStrings.adminSessionEndTimeRequired);
      return;
    }

    final startMinutes = _timeToMinutes(start);
    final endMinutes = _timeToMinutes(end);
    if (startMinutes != null &&
        endMinutes != null &&
        endMinutes <= startMinutes) {
      setState(
        () => _validationError = AppStrings.adminSessionInvalidTimeOrder,
      );
      return;
    }

    Navigator.of(context).pop(
      AdminSessionFormResult(
        startTime: start,
        endTime: end,
        notes: _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.primaryLight : AppColors.adminGreen;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark ? Colors.white : AppColors.textDark;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.86,
            ),
            margin: const EdgeInsets.all(AppDimensions.p16),
            padding: const EdgeInsets.all(AppDimensions.p16),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkCardBackground
                  : AppColors.lightCardBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radius2XL),
              border: Border.all(color: borderColor),
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusRound,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusM,
                          ),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(
                          Icons.event_note_rounded,
                          color: accent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.primaryLight
                                    : AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: AppDimensions.p4),
                            Text(
                              widget.halaqah.name.trim().isEmpty
                                  ? AppStrings.noData
                                  : widget.halaqah.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: mutedColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  AppCard(
                    padding: const EdgeInsets.all(AppDimensions.p14),
                    borderRadius: AppDimensions.radiusXL,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.groups_2_outlined,
                              color: accent,
                              size: 18,
                            ),
                            const SizedBox(width: AppDimensions.p8),
                            Text(
                              AppStrings.adminSessionCircleInfo,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.p12),
                        Text(
                          widget.halaqah.name.trim().isEmpty
                              ? AppStrings.noData
                              : widget.halaqah.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        if (widget.halaqah.courseName.trim().isNotEmpty) ...[
                          const SizedBox(height: AppDimensions.p8),
                          Text(
                            '${AppStrings.adminCourseName} : ${widget.halaqah.courseName}',
                            style: TextStyle(fontSize: 12, color: mutedColor),
                          ),
                        ],
                        if (widget.halaqah.schedule.trim().isNotEmpty) ...[
                          const SizedBox(height: AppDimensions.p8),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_outlined,
                                size: 15,
                                color: AppColors.accentGold,
                              ),
                              const SizedBox(width: AppDimensions.p8),
                              Expanded(
                                child: Text(
                                  '${AppStrings.teacherTimingLabel} ${widget.halaqah.schedule}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: mutedColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p12),
                  AppCard(
                    padding: const EdgeInsets.all(AppDimensions.p14),
                    borderRadius: AppDimensions.radiusXL,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.edit_note_rounded,
                              color: accent,
                              size: 18,
                            ),
                            const SizedBox(width: AppDimensions.p8),
                            Text(
                              AppStrings.adminSessionDetails,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.p16),
                        Row(
                          children: [
                            Expanded(
                              child: _TimeField(
                                controller: _startController,
                                label: AppStrings.adminSessionStartTime,
                                isDark: isDark,
                                onChanged: _clearValidationError,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.p12),
                            Expanded(
                              child: _TimeField(
                                controller: _endController,
                                label: AppStrings.adminSessionEndTime,
                                isDark: isDark,
                                onChanged: _clearValidationError,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.p16),
                        Text(
                          AppStrings.teacherNotesLabel,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.p8),
                        TextField(
                          controller: _notesController,
                          maxLines: 4,
                          maxLength: 500,
                          onChanged: (_) {
                            _clearValidationError('');
                            setState(() {});
                          },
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
                              borderSide: BorderSide(color: borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusM,
                              ),
                              borderSide: BorderSide(color: borderColor),
                            ),
                          ),
                        ),
                        if (_validationError != null) ...[
                          const SizedBox(height: AppDimensions.p8),
                          Text(
                            _validationError!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.errorText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: AppStrings.cancel,
                          isOutlined: true,
                          backgroundColor: accent,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p12),
                      Expanded(
                        child: AppButton(
                          label: widget.session == null
                              ? AppStrings.adminActionSave
                              : AppStrings.teacherSaveEdits,
                          icon: Icons.save_rounded,
                          backgroundColor: accent,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool isDark;
  final ValueChanged<String> onChanged;

  const _TimeField({
    required this.controller,
    required this.label,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return TextField(
      controller: controller,
      keyboardType: TextInputType.datetime,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLength: 5,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:]'))],
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        prefixIcon: Icon(
          Icons.access_time_rounded,
          color: AppColors.accentGold,
          size: 18,
        ),
        filled: true,
        fillColor: isDark
            ? AppColors.darkInputBackground
            : AppColors.inputBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(color: borderColor),
        ),
      ),
    );
  }
}
