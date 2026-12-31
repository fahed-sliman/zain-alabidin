import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../data/repositories/users_repository.dart';
import '../../../models/teacher/teacher_session.dart';
import '../../../models/teacher/teacher_student_note.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_date_badge.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_filter_chip.dart';
import '../../shared/widgets/app_filters_row.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../shared/widgets/app_snackbar.dart';

class TeacherStudentNotesScreen extends StatefulWidget {
  final String studentId;
  final String studentName;
  final String halaqahId;

  const TeacherStudentNotesScreen({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.halaqahId,
  });

  @override
  State<TeacherStudentNotesScreen> createState() =>
      _TeacherStudentNotesScreenState();
}

class _TeacherStudentNotesScreenState extends State<TeacherStudentNotesScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;
  List<TeacherStudentNote> _notes = [];
  List<TeacherSession> _sessions = [];
  String? _selectedSessionId;
  String? _error;
  String _authorName = '';

  @override
  void initState() {
    super.initState();
    _load();
    _loadAuthorName();
  }

  Future<void> _loadAuthorName() async {
    try {
      final user = await getIt<UsersRepository>().fetchCurrentUser();
      final name = user.displayName.trim();
      if (!mounted || name.isEmpty) return;
      setState(() => _authorName = name);
    } catch (_) {
      // Keep the fallback label when the current user is unavailable.
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final sessions = await getIt<TeacherRepository>().fetchSessions(
        widget.halaqahId,
      );
      if (!mounted) return;
      sessions.sort((a, b) => b.date.compareTo(a.date));
      final selectedSessionId = sessions.isNotEmpty ? sessions.first.id : null;
      List<TeacherStudentNote> notes = const [];
      if (selectedSessionId != null && selectedSessionId.isNotEmpty) {
        notes = await getIt<TeacherRepository>().fetchStudentNotes(
          studentId: widget.studentId,
          sessionId: selectedSessionId,
        );
      }
      if (!mounted) return;
      setState(() {
        _sessions = sessions;
        _selectedSessionId = selectedSessionId;
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e is AppException ? e.failure.message : AppStrings.errorOccurred;
      });
    }
  }

  Future<void> _loadNotes(String sessionId) async {
    setState(() {
      _isLoading = true;
      _error = null;
      _selectedSessionId = sessionId;
    });
    try {
      final notes = await getIt<TeacherRepository>().fetchStudentNotes(
        studentId: widget.studentId,
        sessionId: sessionId,
      );
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e is AppException ? e.failure.message : AppStrings.errorOccurred;
      });
    }
  }

  Future<void> _saveNote() async {
    final content = _noteController.text.trim();
    if (content.isEmpty) {
      AppSnackbar.showError(context, 'يرجى كتابة نص الملاحظة');
      return;
    }
    final sessionId = _selectedSessionId;
    if (sessionId == null || sessionId.isEmpty) {
      AppSnackbar.showError(context, 'لا توجد جلسة لإضافة الملاحظة');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final created = await getIt<TeacherRepository>().addStudentNote(
        studentId: widget.studentId,
        sessionId: sessionId,
        content: content,
      );
      if (!mounted) return;
      _noteController.clear();
      setState(() {
        _notes = [created, ..._notes];
        _isSaving = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.showError(
        context,
        e is AppException ? e.failure.message : AppStrings.errorOccurred,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminRecordNote,
      onBack: () => Navigator.of(context).pop(),
      body: _isLoading
          ? const AppLoading()
          : _error != null
          ? AppEmptyState(message: _error!, icon: Icons.error_outline_rounded)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.p16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_sessions.isNotEmpty)
                    AppCard(
                      margin: const EdgeInsets.only(bottom: AppDimensions.p16),
                      padding: const EdgeInsets.all(AppDimensions.p12),
                      borderRadius: AppDimensions.radiusXL,
                      child: AppFiltersRow(
                        label: AppStrings.adminSessionDate,
                        chips: [
                          AppFilterDropdown<String>(
                            label: _sessions
                                .where((s) => s.id == _selectedSessionId)
                                .map((s) => s.date)
                                .cast<String?>()
                                .firstWhere((_) => true, orElse: () => null) ??
                                AppStrings.adminSessionDate,
                            isSelected: _selectedSessionId != null,
                            selectedValue: _selectedSessionId,
                            options: [
                              for (final s in _sessions)
                                (
                                  label:
                                      '${AppStrings.adminSessionDate} ${s.date}',
                                  value: s.id,
                                ),
                            ],
                            onSelected: _loadNotes,
                          ),
                        ],
                      ),
                    ),
                  AppCard(
                    padding: const EdgeInsets.all(AppDimensions.p16),
                    borderRadius: AppDimensions.radiusXL,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.edit_note_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${AppStrings.adminNoteAuthorLabel} ${_authorName.trim().isEmpty ? AppStrings.adminNoteUnknownAuthor : _authorName}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.p12),
                        TextField(
                          controller: _noteController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: AppStrings.adminNotePlaceholder,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusM,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppDimensions.p12),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _saveNote,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.adminGreen,
                            ),
                            child: Text(
                              _isSaving
                                  ? AppStrings.loading
                                  : AppStrings.adminActionSave,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  if (_notes.isEmpty)
                    const AppEmptyState(
                      message: AppStrings.adminNoNotes,
                      icon: Icons.note_alt_outlined,
                    )
                  else
                    ..._notes.map(
                      (note) => AppCard(
                        margin: const EdgeInsets.only(
                          bottom: AppDimensions.p12,
                        ),
                        padding: const EdgeInsets.all(AppDimensions.p16),
                        borderRadius: AppDimensions.radiusXL,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${AppStrings.adminNoteAuthorLabel} ${note.teacherName.trim().isEmpty ? AppStrings.adminNoteUnknownAuthor : note.teacherName}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.textDark,
                                    ),
                                  ),
                                ),
                                AppDateBadge(date: note.date),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              note.content,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
