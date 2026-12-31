import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/grade_label.dart';
import '../../../core/utils/initials.dart';
import '../../../core/utils/surah_names.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/teacher/teacher_recitation_record.dart';
import '../../admin/shared/widgets/admin_avatar.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../shared/widgets/app_snackbar.dart';

class TeacherSessionRecitationScreen extends StatefulWidget {
  final String sessionId;
  final String circleId;

  const TeacherSessionRecitationScreen({super.key, required this.sessionId, required this.circleId});

  @override
  State<TeacherSessionRecitationScreen> createState() =>
      _TeacherSessionRecitationScreenState();
}

class _TeacherSessionRecitationScreenState
    extends State<TeacherSessionRecitationScreen> {
  static final List<String> _surahOptions = SurahNames.arabic;

  int _surahIdFromName(String name) {
    final idx = _surahOptions.indexOf(name.trim());
    return idx >= 0 ? idx + 1 : 1;
  }

  String _surahNameFromId(int id) {
    if (id >= 1 && id <= _surahOptions.length) return _surahOptions[id - 1];
    return _surahOptions.first;
  }

  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  List<TeacherRecitationRecord> _records = [];
  final Set<String> _expandedIds = {};
  final Map<String, TextEditingController> _noteControllers = {};
  final Map<String, TextEditingController> _fromControllers = {};
  final Map<String, TextEditingController> _toControllers = {};
  final Map<String, TextEditingController> _hwFromControllers = {};
  final Map<String, TextEditingController> _hwToControllers = {};
  final Map<String, TextEditingController> _gradeControllers = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _disposeControllers() {
    for (final m in [_noteControllers, _fromControllers, _toControllers, _hwFromControllers, _hwToControllers, _gradeControllers]) {
      for (final c in m.values) {
        c.dispose();
      }
      m.clear();
    }
  }

  void _syncControllers(List<TeacherRecitationRecord> records) {
    _disposeControllers();
    for (final r in records) {
      _noteControllers[r.studentId] = TextEditingController(text: r.notes);
      _fromControllers[r.studentId] = TextEditingController(text: '${r.fromAyah}');
      _toControllers[r.studentId] = TextEditingController(text: '${r.toAyah}');
      _hwFromControllers[r.studentId] = TextEditingController(text: '${r.homeworkFromAyah}');
      _hwToControllers[r.studentId] = TextEditingController(text: '${r.homeworkToAyah}');
      _gradeControllers[r.studentId] = TextEditingController(
        text: displayGradeFromApi(r.grade).toStringAsFixed(1),
      );
    }
  }

  int _clampAyah(int value, int surahId) {
    final max = SurahNames.ayahCountForSurahId(surahId);
    if (value < 1) return 1;
    if (value > max) return max;
    return value;
  }

  int _parseInt(TextEditingController c, int fallback) => int.tryParse(c.text.trim()) ?? fallback;

  double _parseDisplayGrade(TextEditingController c, int fallbackApiGrade) =>
      double.tryParse(c.text.trim()) ?? displayGradeFromApi(fallbackApiGrade);

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final repo = getIt<TeacherRepository>();
      final records = await repo.fetchSessionRecitation(
        circleId: widget.circleId,
        sessionId: widget.sessionId,
      );
      final imageByStudentId = <String, String>{
        for (final r in records)
          if (r.studentId.trim().isNotEmpty && r.imageUrl.trim().isNotEmpty)
            r.studentId: r.imageUrl,
      };
      try {
        final attendance = await repo.fetchSessionAttendance(widget.sessionId);
        for (final a in attendance) {
          final image = a.imageUrl.trim();
          if (a.studentId.trim().isNotEmpty && image.isNotEmpty) {
            imageByStudentId.putIfAbsent(a.studentId, () => image);
          }
        }
      } catch (_) {
        // Attendance is an optional image fallback.
      }
      if (!mounted) return;
      final normalized = records.map((r) {
        final max = SurahNames.ayahCountForSurahId(r.surahId);
        final hwMax = SurahNames.ayahCountForSurahId(r.requiredSurahId);
        final from = _clampAyah(r.fromAyah, r.surahId);
        var to = _clampAyah(r.toAyah, r.surahId);
        if (to < from) to = from;
        final hwFrom = _clampAyah(r.homeworkFromAyah, r.requiredSurahId);
        var hwTo = _clampAyah(r.homeworkToAyah, r.requiredSurahId);
        if (hwTo < hwFrom) hwTo = hwFrom;
        final imageUrl = r.imageUrl.trim().isNotEmpty
            ? r.imageUrl
            : (imageByStudentId[r.studentId] ?? '');
        return r.copyWith(
          imageUrl: imageUrl,
          fromAyah: from,
          toAyah: to > max ? max : to,
          homeworkFromAyah: hwFrom,
          homeworkToAyah: hwTo > hwMax ? hwMax : hwTo,
        );
      }).toList();
      _syncControllers(normalized);
      setState(() {
        _records = normalized;
        _isLoading = false;
        if (_expandedIds.isEmpty && normalized.isNotEmpty) {
          _expandedIds.add(normalized.first.studentId);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is AppException ? e.failure.message : AppStrings.errorOccurred;
        _isLoading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final updated = _records.map((r) {
      final id = r.studentId;
      final from = _clampAyah(_parseInt(_fromControllers[id]!, r.fromAyah), r.surahId);
      var to = _clampAyah(_parseInt(_toControllers[id]!, r.toAyah), r.surahId);
      if (to < from) to = from;
      final hwFrom = _clampAyah(_parseInt(_hwFromControllers[id]!, r.homeworkFromAyah), r.requiredSurahId);
      var hwTo = _clampAyah(_parseInt(_hwToControllers[id]!, r.homeworkToAyah), r.requiredSurahId);
      if (hwTo < hwFrom) hwTo = hwFrom;
      final grade = apiGradeFromDisplay(
        _parseDisplayGrade(_gradeControllers[id]!, r.grade),
      );
      return r.copyWith(
        fromAyah: from,
        toAyah: to,
        homeworkFromAyah: hwFrom,
        homeworkToAyah: hwTo,
        grade: grade,
        notes: _noteControllers[id]?.text.trim() ?? r.notes,
      );
    }).toList();

    var hasFailure = false;
    var savedCount = 0;
    var deletedCount = 0;
    final nextRecords = <TeacherRecitationRecord>[];
    final repo = getIt<TeacherRepository>();
    for (final record in updated) {
      if (record.recited) {
        try {
          await repo.saveSessionRecitation(
            circleId: widget.circleId,
            sessionId: widget.sessionId,
            records: [record],
          );
          savedCount++;
          nextRecords.add(record);
        } catch (_) {
          hasFailure = true;
          nextRecords.add(record);
        }
      } else if (record.recitationId.trim().isNotEmpty) {
        try {
          await repo.deleteRecitation(record.recitationId);
          deletedCount++;
          nextRecords.add(record.copyWith(clearRecitationId: true));
        } catch (_) {
          hasFailure = true;
          nextRecords.add(record);
        }
      } else {
        nextRecords.add(record);
      }
    }

    if (!mounted) return;
    if (!hasFailure) {
      AppSnackbar.showSuccess(context, AppStrings.teacherSavedSuccess);
      Navigator.of(context).pop(true);
      return;
    }
    AppSnackbar.showError(context, AppStrings.teacherRecitationSaveError);
    if (savedCount > 0 || deletedCount > 0) {
      setState(() {
        _records = nextRecords;
      });
    }
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.teacherRecordRecitation,
      onBack: () => Navigator.of(context).pop(),
      body: _isLoading
          ? const AppLoading()
          : _error != null
              ? AppErrorState(message: _error!, onRetry: _load)
          : _records.isEmpty
          ? const AppEmptyState(
              message: AppStrings.adminNoRecitationData,
              icon: Icons.menu_book_rounded,
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.p16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  ...List.generate(_records.length, (index) {
                    final record = _records[index];
                    final isExpanded = _expandedIds.contains(record.studentId);
                    final noteController = _noteControllers[record.studentId]!;
                    final fromController = _fromControllers[record.studentId]!;
                    final toController = _toControllers[record.studentId]!;
                    final hwFromController = _hwFromControllers[record.studentId]!;
                    final hwToController = _hwToControllers[record.studentId]!;
                    final gradeController = _gradeControllers[record.studentId]!;
                    final reciteSurahName = _surahNameFromId(record.surahId);
                    final homeworkSurahName = _surahOptions.contains(record.homeworkSurah)
                        ? record.homeworkSurah
                        : _surahNameFromId(record.requiredSurahId);
                    final reciteMax = SurahNames.ayahCountForSurahId(record.surahId);
                    final hwMax = SurahNames.ayahCountForSurahId(record.requiredSurahId);

                    return AppCard(
                      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
                      padding: const EdgeInsets.all(AppDimensions.p14),
                      borderRadius: AppDimensions.radiusXL,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                if (isExpanded) {
                                  _expandedIds.remove(record.studentId);
                                } else {
                                  _expandedIds.add(record.studentId);
                                }
                              });
                            },
                            child: Row(
                              children: [
                                AdminAvatar(
                                  initials: nameInitials(record.studentName),
                                  imageUrl: record.imageUrl,
                                ),
                                const SizedBox(width: AppDimensions.p12),
                                Expanded(
                                  child: Text(
                                    record.studentName,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.textDark,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.accentGold,
                                  size: 26,
                                ),
                              ],
                            ),
                          ),
                          if (isExpanded) ...[
                            const SizedBox(height: AppDimensions.p12),
                            Divider(
                              height: 1,
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                            ),
                            const SizedBox(height: AppDimensions.p14),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    AppStrings.teacherRecitedLabel,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : AppColors.textDark,
                                    ),
                                  ),
                                ),
                                Switch.adaptive(
                                  value: record.recited,
                                  activeColor: AppColors.primary,
                                  onChanged: (value) {
                                    setState(() {
                                      _records = _records.map((r) => r.studentId == record.studentId
                                          ? r.copyWith(recited: value)
                                          : r).toList();
                                    });
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.p14),
                            if (record.recited) ...[
                            _SurahPickerField(
                              label: AppStrings.adminFromSurah,
                              value: reciteSurahName,
                              options: _surahOptions,
                              onChanged: (v) {
                                final current = _records.firstWhere((e) => e.studentId == record.studentId, orElse: () => record);
                                final newId = _surahIdFromName(v);
                                final max = SurahNames.ayahCountForSurahId(newId);
                                final from = _clampAyah(_parseInt(fromController, current.fromAyah), newId);
                                var to = _clampAyah(_parseInt(toController, current.toAyah), newId);
                                if (to < from) to = from;
                                fromController.text = '$from';
                                toController.text = '$to';
                                setState(() {
                                  _records = _records.map((r) => r.studentId == record.studentId
                                      ? r.copyWith(surahId: newId, fromAyah: from, toAyah: to > max ? max : to)
                                      : r).toList();
                                });
                              },
                            ),
                            const SizedBox(height: AppDimensions.p10),
                            Row(
                              children: [
                                Expanded(
                                  child: _AyahNumberField(
                                    label: AppStrings.adminFromAyah,
                                    controller: fromController,
                                    maxAyah: reciteMax,
                                    onChanged: (val) {
                                      final current = _records.firstWhere((e) => e.studentId == record.studentId, orElse: () => record);
                                      final from = _clampAyah(val, current.surahId);
                                      final to = _parseInt(toController, current.toAyah);
                                      setState(() {
                                        _records = _records.map((r) => r.studentId == record.studentId
                                            ? r.copyWith(fromAyah: from, toAyah: to < from ? from : _clampAyah(to, current.surahId))
                                            : r).toList();
                                        if (to < from) toController.text = '$from';
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppDimensions.p8),
                                Expanded(
                                  child: _AyahNumberField(
                                    label: AppStrings.adminToAyah,
                                    controller: toController,
                                    maxAyah: reciteMax,
                                    onChanged: (val) {
                                      final current = _records.firstWhere((e) => e.studentId == record.studentId, orElse: () => record);
                                      final from = _parseInt(fromController, current.fromAyah);
                                      final to = _clampAyah(val, current.surahId);
                                      setState(() {
                                        _records = _records.map((r) => r.studentId == record.studentId
                                            ? r.copyWith(toAyah: to < from ? from : to)
                                            : r).toList();
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppDimensions.p8),
                                Expanded(
                                  child: _GradeNumberField(
                                    controller: gradeController,
                                    onChanged: (val) {
                                      setState(() {
                                        _records = _records.map((r) => r.studentId == record.studentId
                                            ? r.copyWith(grade: apiGradeFromDisplay(val))
                                            : r).toList();
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.p16),
                            Text(
                              AppStrings.adminHomework,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.accentGold : AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: AppDimensions.p8),
                            _SurahPickerField(
                              label: AppStrings.adminFromSurah,
                              value: homeworkSurahName,
                              options: _surahOptions,
                              onChanged: (v) {
                                final current = _records.firstWhere((e) => e.studentId == record.studentId, orElse: () => record);
                                final newId = _surahIdFromName(v);
                                final max = SurahNames.ayahCountForSurahId(newId);
                                final from = _clampAyah(_parseInt(hwFromController, current.homeworkFromAyah), newId);
                                var to = _clampAyah(_parseInt(hwToController, current.homeworkToAyah), newId);
                                if (to < from) to = from;
                                hwFromController.text = '$from';
                                hwToController.text = '$to';
                                setState(() {
                                  _records = _records.map((r) => r.studentId == record.studentId
                                      ? r.copyWith(homeworkSurah: v, requiredSurahId: newId, homeworkFromAyah: from, homeworkToAyah: to > max ? max : to)
                                      : r).toList();
                                });
                              },
                            ),
                            const SizedBox(height: AppDimensions.p10),
                            Row(
                              children: [
                                Expanded(
                                  child: _AyahNumberField(
                                    label: AppStrings.adminFromAyah,
                                    controller: hwFromController,
                                    maxAyah: hwMax,
                                    onChanged: (val) {
                                      final current = _records.firstWhere((e) => e.studentId == record.studentId, orElse: () => record);
                                      final from = _clampAyah(val, current.requiredSurahId);
                                      final to = _parseInt(hwToController, current.homeworkToAyah);
                                      setState(() {
                                        _records = _records.map((r) => r.studentId == record.studentId
                                            ? r.copyWith(homeworkFromAyah: from, homeworkToAyah: to < from ? from : _clampAyah(to, current.requiredSurahId))
                                            : r).toList();
                                        if (to < from) hwToController.text = '$from';
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppDimensions.p8),
                                Expanded(
                                  child: _AyahNumberField(
                                    label: AppStrings.adminToAyah,
                                    controller: hwToController,
                                    maxAyah: hwMax,
                                    onChanged: (val) {
                                      final current = _records.firstWhere((e) => e.studentId == record.studentId, orElse: () => record);
                                      final from = _parseInt(hwFromController, current.homeworkFromAyah);
                                      final to = _clampAyah(val, current.requiredSurahId);
                                      setState(() {
                                        _records = _records.map((r) => r.studentId == record.studentId
                                            ? r.copyWith(homeworkToAyah: to < from ? from : to)
                                            : r).toList();
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.p14),
                            Row(
                              children: [
                                Icon(
                                  Icons.edit_note_rounded,
                                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  AppStrings.teacherNotesLabel,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.p8),
                            TextField(
                              controller: noteController,
                              maxLines: 3,
                              maxLength: 500,
                              decoration: InputDecoration(
                                hintText: AppStrings.teacherExtraNotesHint,
                                counterText: '${noteController.text.length}/500',
                                filled: true,
                                fillColor: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                                  borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                                  borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                ),
                              ),
                            ),
                            ],
                          ],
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
                        AppStrings.teacherSaveRecitation,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.adminGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p24),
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

class _AyahNumberField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxAyah;
  final ValueChanged<int> onChanged;

  const _AyahNumberField({
    required this.label,
    required this.controller,
    required this.maxAyah,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.format_list_numbered_rounded,
              size: 14,
              color: isDark ? AppColors.primaryLight : AppColors.primary,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '$label (1-$maxAyah)',
                softWrap: true,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.3,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 10,
            ),
            filled: true,
            fillColor: isDark
                ? AppColors.darkInputBackground
                : AppColors.inputBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
          ),
          onChanged: (v) {
            final n = int.tryParse(v.trim());
            if (n != null) onChanged(n);
          },
        ),
      ],
    );
  }
}

class _GradeNumberField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<double> onChanged;

  const _GradeNumberField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.star_rounded,
              size: 14,
              color: isDark ? AppColors.primaryLight : AppColors.primary,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                AppStrings.teacherGradeRangeLabel,
                softWrap: true,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.3,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 10,
            ),
            filled: true,
            fillColor: isDark
                ? AppColors.darkInputBackground
                : AppColors.inputBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
          ),
          onChanged: (v) {
            final n = double.tryParse(v.trim());
            if (n != null) onChanged(n);
          },
        ),
      ],
    );
  }
}

class _SurahPickerField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _SurahPickerField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  Future<void> _openPicker(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _SurahPickerSheet(
        label: label,
        initialValue: value,
        options: options,
      ),
    );
    if (selected != null) onChanged(selected);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final bg = isDark ? AppColors.darkInputBackground : AppColors.inputBackground;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined, size: 14, color: isDark ? AppColors.primaryLight : AppColors.primary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textDark),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _openPicker(context),
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textDark, fontSize: 13),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down_rounded, color: isDark ? AppColors.primaryLight : AppColors.primary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SurahPickerSheet extends StatefulWidget {
  final String label;
  final String initialValue;
  final List<String> options;
  const _SurahPickerSheet({required this.label, required this.initialValue, required this.options});

  @override
  State<_SurahPickerSheet> createState() => _SurahPickerSheetState();
}

class _SurahPickerSheetState extends State<_SurahPickerSheet> {
  late String _query;
  late final TextEditingController _controller;
  late double _sliderIndex;

  @override
  void initState() {
    super.initState();
    _query = '';
    _controller = TextEditingController();
    final idx = widget.options.indexOf(widget.initialValue);
    _sliderIndex = (idx >= 0 ? idx : 0).toDouble();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = widget.options.where((s) => s.contains(_query.trim())).toList();
    final max = (widget.options.length - 1).clamp(0, 100000).toDouble();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.75,
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.p16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textDark)),
                  const SizedBox(height: AppDimensions.p12),
                  TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن سورة...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM)),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: AppDimensions.p12),
                  Text('التنقل السريع', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textMutedDark : AppColors.textMuted)),
                  Slider(
                    value: _sliderIndex.clamp(0, max),
                    min: 0,
                    max: max == 0 ? 1 : max,
                    divisions: max == 0 ? 1 : max.toInt(),
                    label: widget.options[_sliderIndex.round().clamp(0, widget.options.length - 1)],
                    onChanged: (v) {
                      setState(() {
                        _sliderIndex = v;
                        final name = widget.options[v.round().clamp(0, widget.options.length - 1)];
                        _controller.text = name;
                        _query = name;
                      });
                    },
                  ),
                  const SizedBox(height: AppDimensions.p8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final name = filtered[index];
                        final selected = name == widget.initialValue;
                        return ListTile(
                          title: Text(name),
                          trailing: selected ? Icon(Icons.check, color: isDark ? AppColors.primaryLight : AppColors.primary) : null,
                          onTap: () => Navigator.of(context).pop(name),
                        );
                      },
                    ),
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
