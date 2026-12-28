import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_list_cubit.dart';
import '../../../data/repositories/admin/admin_courses_repository.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../models/admin/admin_course.dart';
import '../../../models/admin/admin_halaqah.dart';
import '../../../models/admin/admin_student.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_filter_chip.dart';
import '../../shared/widgets/app_filters_row.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../../core/services/admin_cache_service.dart';
import '../shared/widgets/admin_settings_action.dart';
import 'edit_student_screen.dart';
import 'register_student_screen.dart';
import 'student_details_screen.dart';
import 'widgets/admin_student_card.dart';

class AdminStudentsScreen extends StatefulWidget {
  const AdminStudentsScreen({super.key});

  @override
  State<AdminStudentsScreen> createState() => _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends State<AdminStudentsScreen> {
  static const String _all = '__all__';

  String _selectedCourse = _all;
  String _selectedHalaqah = _all;
  List<AdminCourse> _courses = const <AdminCourse>[];
  List<AdminHalaqah> _halaqat = const <AdminHalaqah>[];
  bool _loadingHalaqat = false;
  bool _loadingCourses = true;
  int _halaqatRequest = 0;
  late final AdminCacheService _cache;

  @override
  void initState() {
    super.initState();
    _cache = getIt<AdminCacheService>();
    _restoreCoursesCache();
    _loadCourses();
    _fetchStudents();
  }

  Future<void> _restoreCoursesCache() async {
    final cached = await _cache.readMapList('admin_courses');
    if (!mounted || cached == null || cached.isEmpty) return;
    final options = cached.map(AdminCourse.fromJson).where((c) => c.hasId && c.name.isNotEmpty).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    setState(() {
      _courses = options;
      _loadingCourses = false;
    });
  }

  Future<void> _loadCourses() async {
    try {
      final courses = await getIt<AdminCoursesRepository>().fetchCourses();
      if (!mounted) return;
      final options = courses
          .where((course) => course.hasId && course.name.isNotEmpty)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      setState(() {
        _courses = options;
        _loadingCourses = false;
      });
      await _cache.writeJson('admin_courses', options.map((c) => c.toJson()).toList());
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingCourses = false);
    }
  }

  Future<void> _loadHalaqat(String courseId) async {
    final request = ++_halaqatRequest;
    setState(() => _loadingHalaqat = true);
    final cached = await _cache.readMapList('admin_halaqat_$courseId');
    if (mounted && cached != null && cached.isNotEmpty && request == _halaqatRequest) {
      final options = cached.map(AdminHalaqah.fromJson).where((h) => h.hasId && h.name.isNotEmpty).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      setState(() {
        _halaqat = options;
        _loadingHalaqat = false;
      });
    }
    try {
      final halaqat = await getIt<AdminReadRepository>().fetchHalaqat(courseId);
      if (!mounted || request != _halaqatRequest) return;
      final options = halaqat
          .where((halaqah) => halaqah.hasId && halaqah.name.isNotEmpty)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      setState(() {
        _halaqat = options;
        _loadingHalaqat = false;
      });
      await _cache.writeJson('admin_halaqat_$courseId', options.map((h) => {'id': h.id, 'name': h.name, 'courseId': h.courseId, 'courseName': h.courseName}).toList());
    } catch (_) {
      if (!mounted || request != _halaqatRequest) return;
      setState(() => _loadingHalaqat = false);
    }
  }

  Future<void> _fetchStudents() async {
    await context.read<AdminListCubit<AdminStudent>>().fetchItems(
          courseId: _selectedCourse == _all ? null : _selectedCourse,
          circleId: _selectedHalaqah == _all ? null : _selectedHalaqah,
        );
  }

  void _onCourseSelected(String value) {
    setState(() {
      _selectedCourse = value;
      _selectedHalaqah = _all;
      _halaqat = const <AdminHalaqah>[];
      _loadingHalaqat = value != _all;
    });
    _halaqatRequest++;
    if (value != _all) _loadHalaqat(value);
    _fetchStudents();
  }

  void _onHalaqahSelected(String value) {
    setState(() => _selectedHalaqah = value);
    _fetchStudents();
  }

  String _selectedCourseLabel() {
    if (_selectedCourse == _all) return AppStrings.filterCourses;
    for (final c in _courses) {
      if (c.id == _selectedCourse) return c.name;
    }
    return AppStrings.filterCourses;
  }

  String _selectedHalaqahLabel() {
    if (_selectedHalaqah == _all) return 'الحلقة';
    for (final h in _halaqat) {
      if (h.id == _selectedHalaqah) return h.name;
    }
    return 'الحلقة';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fabAccent = isDark ? AppColors.primaryLight : AppColors.primary;

    final courseOptions = <({String label, String value})>[
      (label: AppStrings.allOption, value: _all),
      ..._courses.map((c) => (label: c.name, value: c.id)),
    ];
    final halaqahOptions = <({String label, String value})>[
      (label: AppStrings.allOption, value: _all),
      ..._halaqat.map((h) => (label: h.name, value: h.id)),
    ];

    return AppScreenScaffold(
      title: AppStrings.adminStudentsTitle,
      actions: const [AdminSettingsAction()],
      resizeToAvoidBottomInset: false,
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? AppColors.darkCardBackground : Colors.white,
        foregroundColor: fabAccent,
        elevation: 3,
        shape: CircleBorder(side: BorderSide(color: fabAccent, width: 2)),
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => const AdminRegisterStudentScreen(),
            ),
          );
          if (created == true && context.mounted) {
            _fetchStudents();
          }
        },
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchStudents,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.p16,
            AppDimensions.p12,
            AppDimensions.p16,
            AppDimensions.p48,
          ),
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Same inline filter chip animation as parent RecitationScreen
              AppFiltersRow(
                label: AppStrings.filterResults,
                chips: [
                  AppFilterDropdown<String>(
                    label: _selectedCourseLabel(),
                    isSelected: _selectedCourse != _all,
                    selectedValue: _selectedCourse,
                    options: courseOptions,
                    onSelected: _onCourseSelected,
                  ),
                  AppFilterDropdown<String>(
                    label: _selectedHalaqahLabel(),
                    isSelected: _selectedHalaqah != _all,
                    selectedValue: _selectedHalaqah,
                    options: halaqahOptions,
                    loading: _loadingHalaqat,
                    emptyLabel: _selectedCourse == _all
                        ? 'اختر دورة أولاً'
                        : AppStrings.adminNoHalaqat,
                    onSelected: _onHalaqahSelected,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.p20),

              // Section header: الطلاب
              Text(
                AppStrings.adminStudentsLabel,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
              ),
              const SizedBox(height: AppDimensions.p12),

              BlocBuilder<
                AdminListCubit<AdminStudent>,
                AdminListState<AdminStudent>
              >(
                builder: (context, state) {
                  final isLoading = (state.status == AdminListStatus.loading ||
                          state.status == AdminListStatus.initial) &&
                      state.items.isEmpty;
                  final hasData = state.items.isNotEmpty || state.status == AdminListStatus.success;
                  return AppAsyncGate(
                    isLoading: isLoading || (_loadingCourses && _courses.isEmpty && state.items.isEmpty),
                    hasData: hasData,
                    errorMessage: state.status == AdminListStatus.failure
                        ? (state.failure?.message ?? AppStrings.errorOccurred)
                        : null,
                    onRetry: _fetchStudents,
                    child: Builder(
                      builder: (context) {
                        final students = state.items;
                        if (students.isEmpty) {
                          return const AppEmptyState(
                            message: AppStrings.adminNoStudents,
                            icon: Icons.groups_outlined,
                          );
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: students.length,
                          itemBuilder: (context, index) {
                            final student = students[index];
                            return AdminStudentCard(
                              student: student,
                              onView: student.hasId
                                  ? () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => AdminStudentDetailsScreen(student: student),
                                        ),
                                      );
                                    }
                                  : null,
                              onEdit: student.hasId
                                  ? () async {
                                      final updated = await Navigator.of(context).push<bool>(
                                        MaterialPageRoute(
                                          builder: (_) => AdminEditStudentScreen(student: student),
                                        ),
                                      );
                                      if (updated == true && context.mounted) {
                                        _fetchStudents();
                                      }
                                    }
                                  : null,
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
