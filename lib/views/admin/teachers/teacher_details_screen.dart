import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/date_time_ext.dart' as dt;
import '../../../core/utils/json_reader.dart';
import '../../../data/repositories/admin/admin_courses_repository.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../data/repositories/users_repository.dart';
import '../../../models/admin/admin_halaqah.dart';
import '../../../models/admin/admin_teacher.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_avatar.dart';

class AdminTeacherDetailsScreen extends StatefulWidget {
  final AdminTeacher teacher;
  const AdminTeacherDetailsScreen({super.key, required this.teacher});

  @override
  State<AdminTeacherDetailsScreen> createState() => _AdminTeacherDetailsScreenState();
}

class _AdminTeacherDetailsScreenState extends State<AdminTeacherDetailsScreen> {
  late AdminTeacher teacher;
  String registrationDate = '';
  bool _loadingCircles = true;
  String? _circlesError;
  List<AdminHalaqah> _assignedCircles = const [];

  @override
  void initState() {
    super.initState();
    teacher = widget.teacher;
    _loadTeacherDetails();
  }

  Future<void> _loadTeacherDetails() async {
    if (!teacher.hasId) {
      setState(() => _loadingCircles = false);
      return;
    }
    setState(() {
      _loadingCircles = true;
      _circlesError = null;
    });
    try {
      final user = await getIt<UsersRepository>().fetchAdminTeacher(teacher.id);
      final json = user.toJson();
      final merged = AdminTeacher.fromUser(
        user,
        phone: jsonString(json, ['phone']),
        specialty: jsonString(json, ['specialty', 'subject', 'specialization']),
        circles: user.circles,
      );
      final resolvedDate = user.dateOfJoin.isNotEmpty ? user.dateOfJoin : jsonString(json, ['createdAt', 'created_at']);
      final assigned = _circlesFromTeacher(merged);
      if (!mounted) return;
      setState(() {
        teacher = merged;
        registrationDate = resolvedDate;
        _assignedCircles = assigned;
        _loadingCircles = false;
      });
    } on AppException catch (_) {
      if (!mounted) return;
      // Keep trusted route-arg data; still try to resolve circles from it.
      try {
        final assigned = await _resolveAssignedCircles(teacher.circleIds);
        if (!mounted) return;
        setState(() {
          _assignedCircles = assigned;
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
  }

  /// The teacher details endpoint already returns assigned circles with course
  /// and schedule data, so avoid per-circle lookup requests on the normal path.
  List<AdminHalaqah> _circlesFromTeacher(AdminTeacher source) {
    return source.circles.map((circle) {
      final id = jsonString(circle, ['id', 'circleId', 'circle_id']).trim();
      final name = jsonString(circle, ['name', 'circleName', 'circle_name', 'title']).trim();
      final courseName = jsonString(circle, ['courseName', 'course_name']).trim();
      final schedule = jsonString(circle, ['scheduleTime', 'schedule_time', 'schedule']).trim();
      return AdminHalaqah(
        id: id,
        name: name,
        courseName: courseName,
        schedule: schedule,
      );
    }).where((circle) => circle.id.isNotEmpty).toList();
  }

  Future<List<AdminHalaqah>> _resolveAssignedCircles(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final idSet = ids.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
    if (idSet.isEmpty) return const [];

    // Try direct halaqah management fetches in parallel (works even if course list is partial).
    final direct = await Future.wait(idSet.map((id) async {
      try {
        return await getIt<AdminReadRepository>().fetchHalaqahManagement(id);
      } catch (_) {
        return null;
      }
    }));
    final found = <String, AdminHalaqah>{};
    for (final h in direct) {
      if (h != null && h.hasId) found[h.id] = h;
    }

    // Fallback: scan courses -> circles for any missing IDs.
    final missing = idSet.where((id) => !found.containsKey(id)).toSet();
    if (missing.isNotEmpty) {
      try {
        final courses = await getIt<AdminCoursesRepository>().fetchCourses();
        final lists = await Future.wait(courses.map((course) async {
          try {
            final circles = await getIt<AdminReadRepository>().fetchHalaqat(course.id);
            return (courseName: course.name, isQuran: course.isQuranCourse, circles: circles);
          } catch (_) {
            return (courseName: course.name, isQuran: course.isQuranCourse, circles: const <AdminHalaqah>[]);
          }
        }));
        for (final entry in lists) {
          for (final c in entry.circles) {
            if (!missing.contains(c.id)) continue;
            found[c.id] = AdminHalaqah(
              id: c.id,
              name: c.name,
              courseId: c.courseId,
              courseName: c.courseName.isNotEmpty ? c.courseName : entry.courseName,
              teacherName: c.teacherName,
              studentsCount: c.studentsCount,
              schedule: c.schedule,
              isActive: c.isActive,
            );
          }
        }
      } catch (_) {
        // Ignore fallback failure; show what we have.
      }
    }

    // Preserve original order.
    final result = <AdminHalaqah>[];
    for (final id in ids) {
      final item = found[id];
      if (item != null) result.add(item);
    }
    return result;
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminTeacherDetails,
      onBack: () => Navigator.of(context).pop(),
      body: RefreshIndicator(
        onRefresh: _loadTeacherDetails,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.p16,
            AppDimensions.p20,
            AppDimensions.p16,
            AppDimensions.p24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                padding: const EdgeInsets.all(AppDimensions.p16),
                borderRadius: AppDimensions.radiusXL,
                child: Row(
                  children: [
                    const AdminAvatar(icon: Icons.person_outline_rounded, size: 46),
                    const SizedBox(width: AppDimensions.p12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            teacher.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.adminTeacherRoleSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.p16),
              AppCard(
                padding: const EdgeInsets.all(AppDimensions.p16),
                borderRadius: AppDimensions.radiusXL,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.adminTeacherAccountInfo,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.accentGold : AppColors.adminGreen,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.p12),
                    _infoRow(context, label: AppStrings.emailLabel, value: teacher.email.isNotEmpty ? teacher.email : AppStrings.noData),
                    _divider(isDark),
                    _infoRow(context, label: AppStrings.adminRegistrationDate, value: dt.displayDate(registrationDate).isNotEmpty ? dt.displayDate(registrationDate) : AppStrings.noData),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.p20),
              Text(AppStrings.adminAssignedHalaqat, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textDark)),
              const SizedBox(height: AppDimensions.p16),
              if (_loadingCircles)
                const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: AppLoading())
              else if (_circlesError != null)
                AppErrorState(message: _circlesError!, onRetry: _loadTeacherDetails)
              else if (_assignedCircles.isEmpty)
                SizedBox(
                  width: double.infinity,
                  child: AppCard(
                    padding: const EdgeInsets.all(AppDimensions.p16),
                    borderRadius: AppDimensions.radiusXL,
                    child: Text(
                      AppStrings.adminNoAssignedHalaqat,
                      style: TextStyle(fontSize: 13, color: isDark ? AppColors.textMutedDark : AppColors.textMuted),
                    ),
                  ),
                )
              else
                ..._assignedCircles.map(_buildCircleCard),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, {required String label, required String value}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.textMutedDark : AppColors.textMuted),
          ),
        ),
        const SizedBox(width: AppDimensions.p12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.left,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textDark),
          ),
        ),
      ],
    );
  }

  Widget _buildCircleCard(AdminHalaqah circle) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = circle.name.trim();
    final courseName = circle.courseName.trim();
    final schedule = circle.schedule.trim();
    final type = courseName; // same card shape as student details: name / type / schedule

    return SizedBox(
      width: double.infinity,
      child: AppCard(
        margin: const EdgeInsets.only(bottom: AppDimensions.p16),
        padding: const EdgeInsets.all(AppDimensions.p16),
        borderRadius: AppDimensions.radiusXL,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name.isNotEmpty ? name : AppStrings.noData,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            if (type.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                type,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
                ),
              ),
            ],
            if (schedule.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                schedule,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.primaryLight : AppColors.adminGreen,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _divider(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Container(height: 1, color: isDark ? AppColors.darkBorder : const Color(0xFFE9EFEF)),
    );
  }
}
