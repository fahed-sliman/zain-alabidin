import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/json_reader.dart';
import '../../../data/repositories/admin/admin_courses_repository.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../data/repositories/admin/admin_write_repository.dart';
import '../../../data/repositories/users_repository.dart';
import '../../../models/admin/admin_halaqah.dart';
import '../../../models/admin/admin_teacher.dart';
import '../../../models/user_summary.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_circle_assignment_section.dart';
import '../shared/widgets/admin_text_field.dart';
import '../../shared/widgets/app_snackbar.dart';

class AdminEditTeacherScreen extends StatefulWidget {
  final AdminTeacher teacher;
  const AdminEditTeacherScreen({super.key, required this.teacher});

  @override
  State<AdminEditTeacherScreen> createState() => _AdminEditTeacherScreenState();
}

class _AdminEditTeacherScreenState extends State<AdminEditTeacherScreen> {
  late AdminTeacher teacher;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _isSaving = false;
  bool _isActive = true;
  bool _statusTouched = false;

  String _initialName = '';
  String _initialEmail = '';
  bool _initialActive = true;
  Set<String> _initialQuranIds = <String>{};
  Set<String> _initialScientificIds = <String>{};

  bool _loadingCircles = true;
  bool _loadingInitial = true;
  String? _initialError;
  String? _circlesError;
  bool _showQuranCircles = true;
  List<AdminHalaqah> _quranOptions = const [];
  List<AdminHalaqah> _scientificOptions = const [];
  final Set<String> _selectedQuranIds = <String>{};
  final Set<String> _selectedScientificIds = <String>{};
  final Map<String, String> _circleNameById = <String, String>{};
  bool _selectionsTouched = false;
  UserSummary? _detailsUser;

  @override
  void initState() {
    super.initState();
    teacher = widget.teacher;
    _isActive = widget.teacher.isActive;
    _nameController = TextEditingController(text: widget.teacher.name);
    _emailController = TextEditingController(text: widget.teacher.email);
    _seedSelectionsFromTeacher(widget.teacher);
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loadingInitial = true;
      _initialError = null;
    });
    try {
      await Future.wait([_loadTeacherDetails(), _loadAvailableCircles()]);
    } finally {
      if (mounted) {
        _captureInitialValues();
        setState(() => _loadingInitial = false);
      }
    }
  }

  void _captureInitialValues() {
    _initialName = _nameController.text.trim();
    _initialEmail = _emailController.text.trim();
    _initialActive = _isActive;
    _initialQuranIds = {..._selectedQuranIds};
    _initialScientificIds = {..._selectedScientificIds};
  }

  bool _sameIds(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  bool _isScientificType(String raw) {
    final type = raw.toLowerCase();
    return type.contains('scientific') || type.contains('علم');
  }

  void _seedSelectionsFromTeacher(AdminTeacher source) {
    _selectedQuranIds.clear();
    _selectedScientificIds.clear();
    for (final circle in source.circles) {
      final id = jsonString(circle, ['id', 'circleId', 'circle_id']).trim();
      final name = jsonString(circle, [
        'name',
        'circleName',
        'circle_name',
        'title',
      ]).trim();
      final courseName =
          jsonString(circle, ['courseName', 'course_name']).trim();
      if (id.isNotEmpty) {
        if (name.isNotEmpty && courseName.isNotEmpty && name != courseName) {
          _circleNameById[id] = '$name — $courseName';
        } else if (name.isNotEmpty) {
          _circleNameById[id] = name;
        } else if (courseName.isNotEmpty) {
          _circleNameById[id] = courseName;
        }
      }
      if (id.isEmpty) continue;
      final type = jsonString(circle, [
        'type',
        'courseType',
        'course_type',
        'category',
      ]);
      if (_isScientificType(type)) {
        _selectedScientificIds.add(id);
        _selectedQuranIds.remove(id);
      } else {
        _selectedQuranIds.add(id);
        _selectedScientificIds.remove(id);
      }
    }
    // fallback: if circles maps had no ids but circleIds exist
    if (_selectedQuranIds.isEmpty && _selectedScientificIds.isEmpty) {
      _selectedQuranIds.addAll(
        source.circleIds.where((e) => e.trim().isNotEmpty),
      );
    }
  }

  Future<void> _loadTeacherDetails() async {
    if (!teacher.hasId) return;
    try {
      final user = await getIt<UsersRepository>().fetchAdminTeacher(teacher.id);
      if (!mounted) return;
      _detailsUser = user;
      final json = user.toJson();
      final merged = AdminTeacher.fromUser(
        user,
        phone: jsonString(json, ['phone']),
        specialty: jsonString(json, ['specialty', 'subject', 'specialization']),
        circles: user.circles,
      );
      if (!_selectionsTouched) _seedSelectionsFromTeacher(merged);
      setState(() {
        teacher = merged;
        if (!_statusTouched) {
          _isActive = merged.isActive;
        }
        if (_nameController.text.trim().isEmpty && merged.name.isNotEmpty) {
          _nameController.text = merged.name;
        }
        if (_emailController.text.trim().isEmpty && merged.email.isNotEmpty) {
          _emailController.text = merged.email;
        }
      });
      _reconcileSelections();
    } on AppException catch (e) {
      _initialError ??= e.failure.message;
    } catch (_) {
      _initialError ??= AppStrings.errorOccurred;
    }
  }

  Future<void> _loadAvailableCircles() async {
    setState(() {
      _loadingCircles = true;
      _circlesError = null;
    });
    try {
      final quran = <String, AdminHalaqah>{};
      final scientific = <String, AdminHalaqah>{};
      UserSummary? details;
      if (teacher.hasId) {
        try {
          details = _detailsUser ??
              await getIt<UsersRepository>().fetchAdminTeacher(teacher.id);
          if (!mounted) return;
          _detailsUser = details;
        } catch (_) {
          details = null;
        }
      }
      final available = details?.availableCircles ?? const <Map<String, dynamic>>[];
      if (available.isNotEmpty) {
        // Teacher details already carry every circle with its course name/type;
        // avoids N+1 course -> circle requests when opening the edit picker.
        for (final circle in available) {
          final id = jsonString(circle, ['id', 'circleId', 'circle_id']).trim();
          if (id.isEmpty) continue;
          final name = jsonString(circle, [
            'name',
            'circleName',
            'circle_name',
            'title',
          ]).trim();
          final courseName =
              jsonString(circle, ['courseName', 'course_name']).trim();
          final normalized = AdminHalaqah(
            id: id,
            name: name,
            courseName: courseName,
            schedule: jsonString(circle, ['scheduleTime', 'schedule_time', 'schedule']),
          );
          _circleNameById[id] = _displayCircleName(normalized);
          final type = jsonString(circle, [
            'type',
            'courseType',
            'course_type',
            'category',
          ]);
          if (_isScientificType(type)) {
            scientific[id] = normalized;
          } else {
            quran[id] = normalized;
          }
        }
      } else {
        final courses = await getIt<AdminCoursesRepository>().fetchCourses();
        final results = await Future.wait(
          courses.map((course) async {
            final circles = await getIt<AdminReadRepository>().fetchHalaqat(
              course.id,
            );
            return (course: course, circles: circles);
          }),
        );

        for (final result in results) {
          for (final circle in result.circles) {
            if (!circle.hasId) continue;
            final normalized = AdminHalaqah(
              id: circle.id,
              name: circle.name,
              courseId: circle.courseId.isNotEmpty
                  ? circle.courseId
                  : result.course.id,
              courseName: circle.courseName.isNotEmpty
                  ? circle.courseName
                  : result.course.name,
              teacherName: circle.teacherName,
              studentsCount: circle.studentsCount,
              schedule: circle.schedule,
              isActive: circle.isActive,
            );
            _circleNameById[normalized.id] = _displayCircleName(normalized);
            if (result.course.isQuranCourse) {
              quran[normalized.id] = normalized;
            } else {
              scientific[normalized.id] = normalized;
            }
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _quranOptions = quran.values.toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        _scientificOptions = scientific.values.toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        _loadingCircles = false;
      });
      _reconcileSelections();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingCircles = false;
        _circlesError = AppStrings.adminCirclesLoadError;
      });
    }
  }

  void _reconcileSelections() {
    if (!mounted || (_quranOptions.isEmpty && _scientificOptions.isEmpty)) {
      return;
    }
    final quranIds = _quranOptions.map((e) => e.id).toSet();
    final scientificIds = _scientificOptions.map((e) => e.id).toSet();
    final allSelected = {..._selectedQuranIds, ..._selectedScientificIds};
    final nextQuran = <String>{};
    final nextScientific = <String>{};
    for (final id in allSelected) {
      if (scientificIds.contains(id) && !quranIds.contains(id)) {
        nextScientific.add(id);
      } else if (quranIds.contains(id)) {
        nextQuran.add(id);
      } else {
        // unknown: keep where it was if possible, else default to quran
        if (_selectedScientificIds.contains(id) &&
            !_selectedQuranIds.contains(id)) {
          nextScientific.add(id);
        } else {
          nextQuran.add(id);
        }
      }
    }
    setState(() {
      _selectedQuranIds
        ..clear()
        ..addAll(nextQuran);
      _selectedScientificIds
        ..clear()
        ..addAll(nextScientific);
    });
  }

  String _displayCircleName(AdminHalaqah circle) {
    final name = circle.name.trim();
    final course = circle.courseName.trim();
    if (name.isEmpty) return course.isEmpty ? AppStrings.noData : course;
    if (course.isEmpty || course == name) return name;
    return '$name — $course';
  }

  String _nameForSelected(String id, List<AdminHalaqah> options) {
    for (final c in options) {
      if (c.id == id) return _displayCircleName(c);
    }
    return _circleNameById[id] ?? '${AppStrings.adminHalaqatTitle} #$id';
  }

  List<int> _parseIds(Set<String> ids) {
    return ids.map((e) => int.tryParse(e.trim())).whereType<int>().toList();
  }

  bool _isInitiallyAssigned(String id) =>
      _initialQuranIds.contains(id) || _initialScientificIds.contains(id);

  void _removeCircle(Set<String> selectedIds, String id) {
    if (_isInitiallyAssigned(id)) {
      AppSnackbar.showError(
        context,
        AppStrings.adminTeacherCircleRemovalBlocked,
      );
      return;
    }
    setState(() {
      _selectionsTouched = true;
      selectedIds.remove(id);
    });
  }

  Future<void> _pickCircles({
    required String title,
    required List<AdminHalaqah> options,
    required Set<String> selectedIds,
  }) async {
    if (_isSaving) return;
    await showAdminCirclePicker(
      context: context,
      title: title,
      options: options,
      selectedIds: selectedIds,
      displayName: _displayCircleName,
      onConfirm: (result) {
        final removedAssigned = selectedIds
            .where((id) => _isInitiallyAssigned(id) && !result.contains(id))
            .toList();
        if (removedAssigned.isNotEmpty) {
          AppSnackbar.showError(
            context,
            AppStrings.adminTeacherCircleRemovalBlocked,
          );
          return;
        }
        _selectionsTouched = true;
        setState(() {
          selectedIds
            ..clear()
            ..addAll(result);
        });
      },
    );
  }

  Future<void> _save() async {
    if (!teacher.hasId) {
      AppSnackbar.showError(context, AppStrings.adminMissingId);
      return;
    }
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (name.isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminTeacherNameRequired);
      return;
    }
    if (email.isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminTeacherEmailRequired);
      return;
    }

    final combinedIds = {..._selectedQuranIds, ..._selectedScientificIds};
    final changed = name != _initialName ||
        email != _initialEmail ||
        _isActive != _initialActive ||
        !_sameIds(_selectedQuranIds, _initialQuranIds) ||
        !_sameIds(_selectedScientificIds, _initialScientificIds);
    if (!changed) {
      AppSnackbar.showInfo(context, AppStrings.adminNoChanges);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await getIt<AdminWriteRepository>().updateTeacher(
        teacher.id,
        name: name,
        email: email,
        isActive: _isActive,
        circleIds: _parseIds(combinedIds),
      );
      if (!mounted) return;
      AppSnackbar.showSuccess(context, AppStrings.adminSavedSuccess);
      Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (!mounted) return;
      AppSnackbar.showError(context, error.failure.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminEditTeacher,
      onBack: () => Navigator.of(context).pop(),
      body: AppAsyncGate(
        isLoading: _loadingInitial,
        hasData: !_loadingInitial,
        errorMessage: _initialError,
        onRetry: _loadInitial,
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.p16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: AppCard(
                padding: const EdgeInsets.all(AppDimensions.p16),
                borderRadius: AppDimensions.radius2XL,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.adminTeacherInfo,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.p16),
                    AdminTextField(
                      label: AppStrings.adminTeacherNameLabel,
                      controller: _nameController,
                    ),
                    AdminTextField(
                      label: AppStrings.emailLabel,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.p16),
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.p16,
                vertical: AppDimensions.p8,
              ),
              borderRadius: AppDimensions.radius2XL,
              child: SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  AppStrings.teacherActiveStatus,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.textDark,
                  ),
                ),
                value: _isActive,
                activeColor: AppColors.primary,
                onChanged: _isSaving
                    ? null
                    : (value) => setState(() {
                        _statusTouched = true;
                        _isActive = value;
                      }),
              ),
            ),
            const SizedBox(height: AppDimensions.p16),
            AdminCircleAssignmentSection(
              isDark: isDark,
              loading: _loadingCircles,
              error: _circlesError,
              onRetry: _loadAvailableCircles,
              showQuran: _showQuranCircles,
              onTabChanged: (value) =>
                  setState(() => _showQuranCircles = value),
              quranOptions: _quranOptions,
              scientificOptions: _scientificOptions,
              selectedQuranIds: _selectedQuranIds,
              selectedScientificIds: _selectedScientificIds,
              nameForSelected: _nameForSelected,
              onAddQuran: () => _pickCircles(
                title: AppStrings.adminSelectQuranCircle,
                options: _quranOptions,
                selectedIds: _selectedQuranIds,
              ),
              onAddScientific: () => _pickCircles(
                title: AppStrings.adminSelectScientificCircle,
                options: _scientificOptions,
                selectedIds: _selectedScientificIds,
              ),
              onRemove: _removeCircle,
              disabled: _isSaving,
            ),
            const SizedBox(height: AppDimensions.p24),
            Center(
              child: SizedBox(
                width: 220,
                child: AppButton(
                  label: AppStrings.adminSaveEdits,
                  icon: Icons.save_outlined,
                  onPressed: _isSaving ? null : _save,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.p16),
          ],
        ),
      ),
      ),
    );
  }
}
