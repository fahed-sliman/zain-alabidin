import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/repositories/admin/admin_sessions_repository.dart';
import '../../../data/repositories/users_repository.dart';
import '../../../models/admin/admin_session.dart';
import '../../../models/admin/admin_student_note.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_date_badge.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';

class AdminStudentNotesScreen extends StatefulWidget {
  final String studentId;
  final String studentName;
  final String halaqahName;

  /// Circle id used to resolve the latest session when no session was
  /// selected by the caller. No selector is shown for this.
  final String? circleId;

  /// An already-known session id (e.g. opened from a sessions screen).
  final String? sessionId;

  const AdminStudentNotesScreen({
    super.key,
    required this.studentId,
    required this.studentName,
    this.halaqahName = '',
    this.circleId,
    this.sessionId,
  });

  @override
  State<AdminStudentNotesScreen> createState() =>
      _AdminStudentNotesScreenState();
}

class _AdminStudentNotesScreenState extends State<AdminStudentNotesScreen> {
  late final TextEditingController _noteController;
  bool _isLoading = true;
  bool _isSaving = false;
  List<AdminStudentNote> _notes = [];
  String? _sessionId;
  String _authorName = '';

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
    _loadNotes();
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

  /// Resolves the session internally: an explicit id wins, otherwise the
  /// latest session of the current circle is used.
  Future<String?> _resolveSessionId() async {
    final explicitId = widget.sessionId;
    if (explicitId != null && explicitId.isNotEmpty) return explicitId;

    final circleId = widget.circleId;
    if (circleId == null || circleId.isEmpty) return null;

    final sessions = await getIt<AdminSessionsRepository>().fetchSessions(
      circleId,
    );
    return AdminSession.latest(sessions)?.id;
  }

  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);
    try {
      final sessionId = await _resolveSessionId();
      final notes = sessionId == null
          ? <AdminStudentNote>[]
          : await getIt<AdminSessionsRepository>().fetchStudentNotes(
              widget.studentId,
              sessionId,
            );
      if (mounted) {
        setState(() {
          _sessionId = sessionId;
          _notes = notes;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _notes = const [];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveNote() async {
    final text = _noteController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى كتابة نص الملاحظة')));
      return;
    }

    final sessionId = _sessionId;
    if (sessionId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppStrings.errorOccurred)));
      return;
    }

    setState(() => _isSaving = true);
    try {
      await getIt<AdminSessionsRepository>().addStudentNote(
        studentId: widget.studentId,
        sessionId: sessionId,
        content: text,
      );
      _noteController.clear();
      await _loadNotes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.adminSavedSuccess)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppStrings.errorOccurred)));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminRecordNote,
      onBack: () => Navigator.of(context).pop(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.p16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top note card
            AppCard(
              padding: const EdgeInsets.all(AppDimensions.p16),
              borderRadius: AppDimensions.radiusXL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppDimensions.p8),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : AppColors.avatarBg,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusS,
                          ),
                        ),
                        child: Icon(
                          Icons.edit_note_rounded,
                          color: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p10),
                      Expanded(
                        child: Text(
                          '${AppStrings.adminNoteAuthorLabel} ${_authorName.trim().isEmpty ? AppStrings.adminNoteUnknownAuthor : _authorName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.p14),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkInputBackground
                          : AppColors.inputBackground,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusM,
                      ),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    padding: const EdgeInsets.all(AppDimensions.p12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _noteController,
                          maxLines: 4,
                          maxLength: 500,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.white : AppColors.textDark,
                          ),
                          decoration: InputDecoration(
                            filled: false,
                            hintText: AppStrings.adminNoteHint,
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textMuted,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isDense: true,
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: AppDimensions.p8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textMuted,
                            ),
                            Text(
                              '${_noteController.text.length}${AppStrings.adminNoteCharCount}',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.textMutedDark
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p16),

            // Save button
            Center(
              child: SizedBox(
                width: 220,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusL,
                      ),
                    ),
                    elevation: 0,
                  ),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded, size: 20),
                  label: Text(
                    AppStrings.adminSaveNote,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.p24),

            // Section title: Previous notes
            Text(
              AppStrings.adminPreviousNotes,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppDimensions.p12),

            // Notes list
            if (_isLoading)
              const AppLoading()
            else if (_notes.isEmpty)
              const AppEmptyState(
                message: AppStrings.adminNoNotes,
                icon: Icons.note_alt_outlined,
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _notes.length,
                itemBuilder: (context, index) {
                  final note = _notes[index];
                  return AppCard(
                    margin: const EdgeInsets.only(bottom: AppDimensions.p10),
                    padding: const EdgeInsets.all(AppDimensions.p14),
                    borderRadius: AppDimensions.radiusL,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_note_rounded,
                                    size: 16,
                                    color: isDark
                                        ? AppColors.primaryLight
                                        : AppColors.primary,
                                  ),
                                  const SizedBox(width: AppDimensions.p8),
                                  Expanded(
                                    child: Text(
                                      '${AppStrings.adminNoteAuthorLabel} ${note.authorName.trim().isEmpty ? AppStrings.adminNoteUnknownAuthor : note.authorName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : AppColors.textDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppDimensions.p8),
                            AppDateBadge(date: note.date),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.p8),
                        Text(
                          note.content,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.textMutedDark
                                : AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
