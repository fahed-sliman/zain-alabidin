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
import '../../../models/admin/admin_student.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_date_field.dart';
import '../shared/widgets/admin_image_upload_area.dart';
import '../shared/widgets/admin_circle_assignment_section.dart';
import '../shared/widgets/admin_text_field.dart';
import '../../shared/widgets/app_snackbar.dart';

class AdminEditStudentScreen extends StatefulWidget {
  final AdminStudent student;

  const AdminEditStudentScreen({super.key, required this.student});

  @override
  State<AdminEditStudentScreen> createState() => _AdminEditStudentScreenState();
}

class _AdminEditStudentScreenState extends State<AdminEditStudentScreen> {
  late AdminStudent student;
  late final TextEditingController _nameController;
  late final TextEditingController _guardianNameController;
  late final TextEditingController _guardianEmailController;
  DateTime? _birthDate;
  String? _imagePath;
  bool _clearImage = false;
  bool _isSaving = false;
  bool _isActive = true;
  bool _statusTouched = false;

  String _initialName = '';
  DateTime? _initialBirthDate;
  String _initialGuardianName = '';
  String _initialGuardianEmail = '';
  bool _initialActive = true;
  Set<int> _initialQuranIds = <int>{};
  Set<int> _initialScientificIds = <int>{};

  bool _loadingCircles = true;
  bool _loadingInitial = true;
  bool _detailsLoaded = false;
  String? _initialError;
  String? _circlesError;
  bool _circlesTouched = false;
  bool _quranTouched = false;
  bool _scientificTouched = false;
  List<AdminHalaqah> _quranOptions = const [];
  List<AdminHalaqah> _scientificOptions = const [];
  final Set<String> _selectedQuranIds = <String>{};
  final Set<String> _selectedScientificIds = <String>{};
  final Map<String, String> _circleNameById = <String, String>{};
  bool _showQuranCircles = true;

  @override
  void initState() {
    super.initState();
    student = widget.student;
    _isActive = widget.student.isActive;
    _nameController = TextEditingController(text: widget.student.name);
    _birthDate = _parseDateText(widget.student.level);
    _guardianNameController = TextEditingController(
      text: widget.student.guardianName,
    );
    _guardianEmailController = TextEditingController();
    _seedSelectionsFromStudent(widget.student);
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loadingInitial = true;
      _detailsLoaded = false;
      _initialError = null;
    });
    try {
      await Future.wait([
        _loadStudentDetails(),
        _loadAvailableCircles(),
      ]);
    } finally {
      if (mounted) {
        if (_detailsLoaded && _initialError == null) {
          _captureInitialValues();
        }
        setState(() => _loadingInitial = false);
      }
    }
  }

  DateTime? _parseDateText(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return DateTime(iso.year, iso.month, iso.day);
    final parts = trimmed.split(RegExp(r'[/-]'));
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  void _captureInitialValues() {
    _initialName = _nameController.text.trim();
    _initialBirthDate = _birthDate;
    _initialGuardianName = _guardianNameController.text.trim();
    _initialGuardianEmail = _guardianEmailController.text.trim();
    _initialActive = _isActive;
    _initialQuranIds = _parseIds(_selectedQuranIds).toSet();
    _initialScientificIds = _parseIds(_selectedScientificIds).toSet();
    _circlesTouched = false;
    _quranTouched = false;
    _scientificTouched = false;
  }

  bool _sameDate(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == b;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _sameIds(Set<int> a, Set<int> b) =>
      a.length == b.length && a.containsAll(b);

  void _seedSelectionsFromStudent(AdminStudent source) {
    _selectedQuranIds
      ..clear()
      ..addAll(source.quranCircleIds.where((e) => e.trim().isNotEmpty));
    _selectedScientificIds
      ..clear()
      ..addAll(source.scientificCircleIds.where((e) => e.trim().isNotEmpty));
    _rememberCircleNames(source.circles);
  }

  void _rememberCircleNames(List<Map<String, dynamic>> circles) {
    for (final circle in circles) {
      final id = jsonString(circle, ['id', 'circleId', 'circle_id']).trim();
      final name = jsonString(circle, [
        'name',
        'circleName',
        'circle_name',
        'title',
      ]).trim();
      if (id.isNotEmpty && name.isNotEmpty) {
        _circleNameById[id] = name;
      }
    }
  }

  Future<void> _loadStudentDetails() async {
    if (!student.hasId) {
      if (mounted) setState(() => _detailsLoaded = true);
      return;
    }
    try {
      final user = await getIt<UsersRepository>().fetchAdminStudent(student.id);
      if (!mounted) return;
      _initialError = null;
      final circles = user.circles.isNotEmpty ? user.circles : student.circles;
      final merged = AdminStudent.fromUser(
        user,
        level: student.level,
        guardianName: student.guardianName,
        phone: student.phone,
        imageUrl: user.imagePath ?? '',
        coursesCount: student.coursesCount,
        joinedAt: student.joinedAt,
        circles: circles,
      );
      setState(() {
        student = merged.hasId
            ? merged
            : AdminStudent(
                id: student.id,
                name: merged.name,
                level: merged.level,
                guardianName: merged.guardianName,
                phone: merged.phone,
                imageUrl: merged.imageUrl,
                coursesCount: merged.coursesCount,
                isActive: merged.isActive,
                joinedAt: merged.joinedAt,
                circles: merged.circles,
              );
        _rememberCircleNames(student.circles);
        if (!_statusTouched) {
          _isActive = student.isActive;
        }
        if (!_circlesTouched) {
          _selectedQuranIds
            ..clear()
            ..addAll(student.quranCircleIds.where((e) => e.trim().isNotEmpty));
          _selectedScientificIds
            ..clear()
            ..addAll(
              student.scientificCircleIds.where((e) => e.trim().isNotEmpty),
            );
        }
        if (_nameController.text.trim().isEmpty &&
            user.displayName.isNotEmpty) {
          _nameController.text = user.displayName;
        }
        if (user.parentName.isNotEmpty) {
          _guardianNameController.text = user.parentName;
        }
        if (user.email.isNotEmpty) {
          _guardianEmailController.text = user.email;
        }
        _detailsLoaded = true;
      });
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _detailsLoaded = false;
          _initialError = e.failure.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _detailsLoaded = false;
          _initialError = AppStrings.errorOccurred;
        });
      }
    }
  }

  Future<void> _loadAvailableCircles() async {
    setState(() {
      _loadingCircles = true;
      _circlesError = null;
    });
    try {
      final courses = await getIt<AdminCoursesRepository>().fetchCourses();
      final results = await Future.wait(
        courses.map((course) async {
          try {
            final circles = await getIt<AdminReadRepository>().fetchHalaqat(
              course.id,
            );
            return (course: course, circles: circles);
          } catch (_) {
            return (course: course, circles: const <AdminHalaqah>[]);
          }
        }),
      );

      final quran = <String, AdminHalaqah>{};
      final scientific = <String, AdminHalaqah>{};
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

      if (!mounted) return;
      setState(() {
        _quranOptions = quran.values.toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        _scientificOptions = scientific.values.toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        _loadingCircles = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingCircles = false;
        _circlesError = AppStrings.adminCirclesLoadError;
      });
    }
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

  @override
  void dispose() {
    _nameController.dispose();
    _guardianNameController.dispose();
    _guardianEmailController.dispose();
    super.dispose();
  }

  List<int> _parseIds(Set<String> ids) {
    return ids.map((e) => int.tryParse(e.trim())).whereType<int>().toList();
  }

  Future<void> _saveStudent() async {
    if (_loadingInitial || !_detailsLoaded || _initialError != null) {
      return;
    }
    if (!student.hasId) {
      AppSnackbar.showError(context, AppStrings.adminMissingId);
      return;
    }
    final fullName = _nameController.text.trim();
    if (fullName.isEmpty) {
      AppSnackbar.showError(context, AppStrings.adminStudentNameRequired);
      return;
    }

    final guardianName = _guardianNameController.text.trim();
    final guardianEmail = _guardianEmailController.text.trim();
    final quranIds = _parseIds(_selectedQuranIds).toSet();
    final scientificIds = _parseIds(_selectedScientificIds).toSet();
    final imageChanged = _imagePath != null || _clearImage;
    final changed = fullName != _initialName ||
        !_sameDate(_birthDate, _initialBirthDate) ||
        guardianName != _initialGuardianName ||
        guardianEmail != _initialGuardianEmail ||
        _isActive != _initialActive ||
        !_sameIds(quranIds, _initialQuranIds) ||
        !_sameIds(scientificIds, _initialScientificIds) ||
        imageChanged;
    if (!changed) {
      AppSnackbar.showInfo(context, AppStrings.adminNoChanges);
      return;
    }

    final parts = fullName.split(RegExp(r'\s+'));
    final firstName = parts.first;
    final lastName = parts.length > 1 ? parts.skip(1).join(' ') : '';

    setState(() => _isSaving = true);
    try {
      await getIt<AdminWriteRepository>().updateStudent(
        student.id,
        firstName: firstName,
        lastName: lastName.isEmpty ? null : lastName,
        dateOfBirth: _birthDate?.toIso8601String(),
        parentName: guardianName.isEmpty ? null : guardianName,
        email: guardianEmail.isEmpty ? null : guardianEmail,
        isActive: _isActive,
        quranCircleIds:
            _quranTouched ? _parseIds(_selectedQuranIds) : null,
        scientificCircleIds:
            _scientificTouched ? _parseIds(_selectedScientificIds) : null,
        imagePath: _imagePath,
        clearImage: _clearImage,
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

  Future<void> _openCirclePicker({
    required String title,
    required List<AdminHalaqah> options,
    required Set<String> selectedIds,
    required bool isQuran,
  }) async {
    if (_isSaving) return;
    await showAdminCirclePicker(
      context: context,
      title: title,
      options: options,
      selectedIds: selectedIds,
      displayName: _displayCircleName,
      onConfirm: (result) {
        setState(() {
          _circlesTouched = true;
          if (isQuran) {
            _quranTouched = true;
          } else {
            _scientificTouched = true;
          }
          selectedIds
            ..clear()
            ..addAll(result);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminEditStudent,
      onBack: () => Navigator.of(context).pop(),
      body: AppAsyncGate(
        isLoading: _loadingInitial,
        hasData: !_loadingInitial && _detailsLoaded && _initialError == null,
        errorMessage: _initialError,
        onRetry: _loadInitial,
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.p16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Info Card
            AppCard(
              padding: const EdgeInsets.all(AppDimensions.p16),
              borderRadius: AppDimensions.radiusXL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.adminStudentInfo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  AdminTextField(
                    label: AppStrings.adminStudentFullName,
                    controller: _nameController,
                  ),
                  AdminDateField(
                    label: AppStrings.adminStudentBirthDate,
                    value: _birthDate,
                    onChanged: (date) => setState(() => _birthDate = date),
                  ),
                  AdminImageUploadArea(
                    label: AppStrings.adminStudentPhoto,
                    selectedPath: _imagePath,
                    existingImageUrl:
                        _clearImage ? '' : student.imageUrl,
                    onChanged: (p) => setState(() {
                      _imagePath = p;
                      _clearImage =
                          p == null && student.imageUrl.trim().isNotEmpty;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p16),

            // Guardian Info Card (with email instead of phone)
            AppCard(
              padding: const EdgeInsets.all(AppDimensions.p16),
              borderRadius: AppDimensions.radiusXL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.adminGuardianInfo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p16),
                  AdminTextField(
                    label: AppStrings.adminGuardianName,
                    controller: _guardianNameController,
                  ),
                  AdminTextField(
                    label: AppStrings.emailLabel,
                    controller: _guardianEmailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p16),
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.p16,
                vertical: AppDimensions.p8,
              ),
              borderRadius: AppDimensions.radiusXL,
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
                onChanged: (value) => setState(() {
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
              onAddQuran: () => _openCirclePicker(
                title: AppStrings.adminSelectQuranCircle,
                options: _quranOptions,
                selectedIds: _selectedQuranIds,
                isQuran: true,
              ),
              onAddScientific: () => _openCirclePicker(
                title: AppStrings.adminSelectScientificCircle,
                options: _scientificOptions,
                selectedIds: _selectedScientificIds,
                isQuran: false,
              ),
              onRemove: (selectedIds, id) => setState(() {
                _circlesTouched = true;
                if (identical(selectedIds, _selectedQuranIds)) {
                  _quranTouched = true;
                } else {
                  _scientificTouched = true;
                }
                selectedIds.remove(id);
              }),
              disabled: _isSaving,
              title: AppStrings.adminCoursesAndHalaqatTitle,
              subtitle: AppStrings.adminCoursesAndHalaqatSubtitle,
            ),
            const SizedBox(height: AppDimensions.p20),

            // Save Button
            Center(
              child: SizedBox(
                width: 200,
                child: AppButton(
                  label: AppStrings.adminActionSave,
                  icon: Icons.save_rounded,
                  onPressed: _isSaving ||
                          _loadingInitial ||
                          !_detailsLoaded ||
                          _initialError != null
                      ? null
                      : _saveStudent,
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
