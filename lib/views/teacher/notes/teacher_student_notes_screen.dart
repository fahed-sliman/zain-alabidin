import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../data/repositories/users_repository.dart';
import '../../../models/teacher/teacher_session.dart';
import '../../../models/teacher/teacher_student_note.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_date_badge.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';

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
        _error = e.toString().replaceFirst('Exception: ', '');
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
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _saveNote() async {
    final content = _noteController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى كتابة نص الملاحظة')));
      return;
    }
    final sessionId = _selectedSessionId;
    if (sessionId == null || sessionId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد جلسة لإضافة الملاحظة')),
      );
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.p16,
                        vertical: 4,
                      ),
                      borderRadius: AppDimensions.radiusXL,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedSessionId,
                          isExpanded: true,
                          items: _sessions
                              .map(
                                (s) => DropdownMenuItem<String>(
                                  value: s.id,
                                  child: Text(
                                    '${AppStrings.adminSessionDate} ${s.date}',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            _loadNotes(value);
                          },
                        ),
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
