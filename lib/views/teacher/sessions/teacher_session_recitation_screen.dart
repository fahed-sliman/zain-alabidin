import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/grade_label.dart';
import '../../../core/utils/surah_names.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/teacher/teacher_recitation_record.dart';
import '../../admin/shared/widgets/admin_avatar.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';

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
  static const List<String> _surahOptions = SurahNames.arabic;
  static final List<DropdownMenuItem<String>> _surahMenuItems = _surahOptions
      .map(
        (name) => DropdownMenuItem<String>(
          value: name,
          child: Text(name, overflow: TextOverflow.ellipsis),
        ),
      )
      .toList(growable: false);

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
      final records = await repo.fetchSessionRecitation(widget.sessionId);
      List<TeacherRecitationRecord> merged = records;
      try {
        final students = await repo.fetchHalaqahStudents(widget.circleId);
        if (students.isNotEmpty) {
          final byId = <String, TeacherRecitationRecord>{
            for (final r in records) r.studentId: r,
          };
          merged = students.map((s) {
            return byId[s.id] ??
                TeacherRecitationRecord(
                  studentId: s.id,
                  studentName: s.name,
                  surahId: 1,
                  fromAyah: 1,
                  toAyah: 1,
                  grade: 0,
                  maxGrade: 100,
                  requiredSurahId: 1,
                  homeworkFromAyah: 1,
                  homeworkToAyah: 1,
                  homeworkSurah: _surahNameFromId(1),
                );
          }).toList();
          // include any recitation records not in student list
          for (final r in records) {
            if (!merged.any((m) => m.studentId == r.studentId)) {
              merged.add(r);
            }
          }
        }
      } catch (_) {
        // If students can't be loaded, still show existing recitation records.
      }
      if (!mounted) return;
      final normalized = merged.map((r) {
        final max = SurahNames.ayahCountForSurahId(r.surahId);
        final hwMax = SurahNames.ayahCountForSurahId(r.requiredSurahId);
        final from = _clampAyah(r.fromAyah, r.surahId);
        var to = _clampAyah(r.toAyah, r.surahId);
        if (to < from) to = from;
        final hwFrom = _clampAyah(r.homeworkFromAyah, r.requiredSurahId);
        var hwTo = _clampAyah(r.homeworkToAyah, r.requiredSurahId);
        if (hwTo < hwFrom) hwTo = hwFrom;
        return r.copyWith(
          fromAyah: from,
          toAyah: to > max ? max : to,
          homeworkFromAyah: hwFrom,
          homeworkToAyah: hwTo > hwMax ? hwMax : hwTo,
          grade: r.grade.clamp(0, 100),
        );
      }).toList();
      _syncControllers(normalized);
      setState(() {
        _records = normalized;
        _expandedIds.clear();
        if (normalized.isNotEmpty) {
          _expandedIds.add(normalized.first.studentId);
        }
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

  void _toggleExpanded(String studentId) {
    setState(() {
      if (_expandedIds.contains(studentId)) {
        _expandedIds.remove(studentId);
      } else {
        _expandedIds.add(studentId);
      }
    });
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
    try {
      await getIt<TeacherRepository>().saveSessionRecitation(
        circleId: widget.circleId,
        sessionId: widget.sessionId,
        records: updated,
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
                            onTap: () => _toggleExpanded(record.studentId),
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
                            _DropdownField<String>(
                              label: AppStrings.adminFromSurah,
                              icon: Icons.menu_book_outlined,
                              value: reciteSurahName,
                              items: _surahOptions,
                              menuItems: _surahMenuItems,
                              itemLabel: (v) => v,
                              onChanged: (v) {
                                if (v != null) {
                                  final newId = _surahIdFromName(v);
                                  final max = SurahNames.ayahCountForSurahId(newId);
                                  final from = _clampAyah(_parseInt(fromController, record.fromAyah), newId);
                                  var to = _clampAyah(_parseInt(toController, record.toAyah), newId);
                                  if (to < from) to = from;
                                  fromController.text = '$from';
                                  toController.text = '$to';
                                  setState(() {
                                    _records[index] = record.copyWith(
                                      surahId: newId,
                                      fromAyah: from,
                                      toAyah: to > max ? max : to,
                                    );
                                  });
                                }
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
                                      final from = _clampAyah(val, record.surahId);
                                      final to = _parseInt(toController, record.toAyah);
                                      setState(() {
                                        _records[index] = record.copyWith(
                                          fromAyah: from,
                                          toAyah: to < from ? from : _clampAyah(to, record.surahId),
                                        );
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
                                      final from = _parseInt(fromController, record.fromAyah);
                                      final to = _clampAyah(val, record.surahId);
                                      setState(() {
                                        _records[index] = record.copyWith(
                                          toAyah: to < from ? from : to,
                                        );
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
                                        _records[index] = record.copyWith(
                                          grade: apiGradeFromDisplay(val),
                                        );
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
                            _DropdownField<String>(
                              label: AppStrings.adminFromSurah,
                              icon: Icons.bookmark_border_rounded,
                              value: homeworkSurahName,
                              items: _surahOptions,
                              menuItems: _surahMenuItems,
                              itemLabel: (v) => v,
                              onChanged: (v) {
                                if (v != null) {
                                  final newId = _surahIdFromName(v);
                                  final max = SurahNames.ayahCountForSurahId(newId);
                                  final from = _clampAyah(_parseInt(hwFromController, record.homeworkFromAyah), newId);
                                  var to = _clampAyah(_parseInt(hwToController, record.homeworkToAyah), newId);
                                  if (to < from) to = from;
                                  hwFromController.text = '$from';
                                  hwToController.text = '$to';
                                  setState(() {
                                    _records[index] = record.copyWith(
                                      homeworkSurah: v,
                                      requiredSurahId: newId,
                                      homeworkFromAyah: from,
                                      homeworkToAyah: to > max ? max : to,
                                    );
                                  });
                                }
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
                                      final from = _clampAyah(val, record.requiredSurahId);
                                      final to = _parseInt(hwToController, record.homeworkToAyah);
                                      setState(() {
                                        _records[index] = record.copyWith(
                                          homeworkFromAyah: from,
                                          homeworkToAyah: to < from ? from : _clampAyah(to, record.requiredSurahId),
                                        );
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
                                      final from = _parseInt(hwFromController, record.homeworkFromAyah);
                                      final to = _clampAyah(val, record.requiredSurahId);
                                      setState(() {
                                        _records[index] = record.copyWith(
                                          homeworkToAyah: to < from ? from : to,
                                        );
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

  void _step(int delta) {
    final current = int.tryParse(controller.text.trim()) ?? 1;
    final next = current + delta;
    if (next < 1 || next > maxAyah) return;
    controller.text = '$next';
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.format_list_numbered_rounded, size: 14, color: isDark ? AppColors.primaryLight : AppColors.primary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '$label (1-$maxAyah)',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textDark),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _NumberStepButton(
              icon: Icons.remove_rounded,
              semanticLabel: '${AppStrings.stepDecreaseLabel} $label',
              isDark: isDark,
              onPressed: () => _step(-1),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                  filled: true,
                  fillColor: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM), borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM), borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                ),
                onChanged: (v) {
                  final n = int.tryParse(v.trim());
                  if (n != null) onChanged(n);
                },
              ),
            ),
            _NumberStepButton(
              icon: Icons.add_rounded,
              semanticLabel: '${AppStrings.stepIncreaseLabel} $label',
              isDark: isDark,
              onPressed: () => _step(1),
            ),
          ],
        ),
      ],
    );
  }
}

class _NumberStepButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final bool isDark;
  final VoidCallback onPressed;

  const _NumberStepButton({
    required this.icon,
    required this.semanticLabel,
    required this.isDark,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: SizedBox(
            width: 32,
            height: 38,
            child: Icon(
              icon,
              size: 18,
              color: isDark ? AppColors.primaryLight : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _GradeNumberField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<double> onChanged;

  const _GradeNumberField({required this.controller, required this.onChanged});

  void _step(double delta) {
    final current = double.tryParse(controller.text.trim()) ?? 0;
    final next = (current + delta).clamp(0.0, 10.0).toDouble();
    controller.text = next.toStringAsFixed(1);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_rounded, size: 14, color: isDark ? AppColors.primaryLight : AppColors.primary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                AppStrings.teacherGradeRangeLabel,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textDark),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _NumberStepButton(
              icon: Icons.remove_rounded,
              semanticLabel: '${AppStrings.stepDecreaseLabel} ${AppStrings.adminGrade}',
              isDark: isDark,
              onPressed: () => _step(-0.5),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                  filled: true,
                  fillColor: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM), borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM), borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                ),
                onChanged: (v) {
                  final n = double.tryParse(v.trim());
                  if (n != null) onChanged(n);
                },
              ),
            ),
            _NumberStepButton(
              icon: Icons.add_rounded,
              semanticLabel: '${AppStrings.stepIncreaseLabel} ${AppStrings.adminGrade}',
              isDark: isDark,
              onPressed: () => _step(0.5),
            ),
          ],
        ),
      ],
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final String label;
  final IconData icon;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final List<DropdownMenuItem<T>>? menuItems;

  const _DropdownField({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.menuItems,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveValue = items.contains(value) ? value : (items.isNotEmpty ? items.first : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isDark ? AppColors.primaryLight : AppColors.primary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: effectiveValue,
              isExpanded: true,
              isDense: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white : AppColors.textDark,
                fontFamily: 'Alexandria',
              ),
              items: menuItems ??
                  items
                      .map((item) => DropdownMenuItem<T>(
                            value: item,
                            child: Text(itemLabel(item), overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
