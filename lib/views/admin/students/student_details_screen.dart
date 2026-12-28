import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/json_reader.dart';
import '../../../data/repositories/users_repository.dart';
import '../../../models/admin/admin_student.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_avatar.dart';
import 'student_attendance_screen.dart';
import 'student_recitation_screen.dart';

class AdminStudentDetailsScreen extends StatefulWidget {
  final AdminStudent student;

  const AdminStudentDetailsScreen({super.key, required this.student});

  @override
  State<AdminStudentDetailsScreen> createState() =>
      _AdminStudentDetailsScreenState();
}

class _AdminStudentDetailsScreenState extends State<AdminStudentDetailsScreen> {
  late AdminStudent student;
  String email = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    student = widget.student;
    _loadStudentDetails();
  }

  Future<void> _loadStudentDetails() async {
    if (!student.hasId) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await getIt<UsersRepository>().fetchAdminStudent(student.id);
      if (!mounted) return;
      final json = user.toJson();
      final circles = (json['circles'] is List)
          ? (json['circles'] as List)
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList()
          : student.circles;
      setState(() {
        student = AdminStudent.fromUser(
          user,
          level: json['level']?.toString() ?? student.level,
          guardianName: json['parentName']?.toString().isNotEmpty == true
              ? json['parentName'].toString()
              : (json['guardianName']?.toString() ?? student.guardianName),
          phone: student.phone,
          imageUrl: user.imagePath ?? '',
          coursesCount: circles.length,
          joinedAt: user.dateOfJoin.isNotEmpty ? user.dateOfJoin : student.joinedAt,
          circles: circles,
        );
        email = user.email;
        _loading = false;
      });
    } on AppException catch (e) {
      if (!mounted) return;
      // Keep trusted list data when details are temporarily unavailable.
      setState(() {
        _loading = false;
        _error = email.isEmpty && student.guardianName.isEmpty ? e.failure.message : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final resolvedId =
        student.id.trim().isNotEmpty ? student.id : widget.student.id.trim();
    final canOpenLogs = resolvedId.isNotEmpty;
    final studentForLogs = student.id.trim().isNotEmpty
        ? student
        : AdminStudent(
            id: resolvedId,
            name: student.name,
            level: student.level,
            guardianName: student.guardianName,
            phone: student.phone,
            imageUrl: student.imageUrl,
            coursesCount: student.coursesCount,
            isActive: student.isActive,
            joinedAt: student.joinedAt,
            circles: student.circles,
          );

    final studentSubtitle = student.level.isNotEmpty
        ? 'طالب • ${student.level}'
        : 'طالب';

    return AppScreenScaffold(
      title: AppStrings.adminStudentDetails,
      onBack: () => Navigator.of(context).pop(),
      body: AppAsyncGate(
        isLoading: _loading,
        hasData: !_loading,
        errorMessage: _error,
        onRetry: _loadStudentDetails,
        child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.p16,
          AppDimensions.p20,
          AppDimensions.p16,
          AppDimensions.p24,
        ),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Identity card (Figma 509:7645)
            AppCard(
              padding: const EdgeInsets.all(AppDimensions.p16),
              borderRadius: AppDimensions.radiusXL,
              child: Row(
                children: [
                  AdminAvatar(
                    initials: student.initials,
                    imageUrl: student.imageUrl,
                    size: 46,
                  ),
                  const SizedBox(width: AppDimensions.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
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
                          studentSubtitle,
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

            // Guardian info card (Figma 509:7651)
            AppCard(
              padding: const EdgeInsets.all(AppDimensions.p16),
              borderRadius: AppDimensions.radiusXL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.adminGuardianInfo,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.accentGold
                          : AppColors.adminGreen,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p12),
                  _buildInfoRow(
                    context,
                    label: AppStrings.adminGuardianName,
                    value: student.guardianName.isNotEmpty
                        ? student.guardianName
                        : AppStrings.noData,
                  ),
                  _divider(isDark),
                  _buildInfoRow(
                    context,
                    label: AppStrings.emailLabel,
                    value: email.isNotEmpty ? email : AppStrings.noData,
                  ),
                  _divider(isDark),
                  _buildInfoRow(
                    context,
                    label: AppStrings.registrationDate,
                    value: student.joinedAt.isNotEmpty
                        ? student.joinedAt
                        : AppStrings.noData,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p16),

            // Enrolled halaqat & courses (Figma 509:7668 + cards)
            Text(
              AppStrings.adminStudentCoursesAndHalaqat,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppDimensions.p16),
            if (student.circles.isEmpty)
              SizedBox(
                width: double.infinity,
                child: AppCard(
                  padding: const EdgeInsets.all(AppDimensions.p16),
                  borderRadius: AppDimensions.radiusXL,
                  child: Text(
                    AppStrings.noData,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              )
            else
              ...student.circles.map(_buildCircleCard),

            const SizedBox(height: AppDimensions.p8),

            // Navigation cards (Figma 509:7670 / 509:7674)
            _buildNavButton(
              context,
              title: AppStrings.adminStudentAttendanceLog,
              onTap: canOpenLogs
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AdminStudentAttendanceScreen(
                            student: studentForLogs,
                          ),
                        ),
                      );
                    }
                  : null,
            ),
            const SizedBox(height: AppDimensions.p16),
            _buildNavButton(
              context,
              title: AppStrings.adminStudentRecitationLog,
              onTap: canOpenLogs
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AdminStudentRecitationScreen(
                            student: studentForLogs,
                          ),
                        ),
                      );
                    }
                  : null,
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildCircleCard(Map<String, dynamic> circle) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = jsonString(circle, ['name', 'circleName', 'circle_name']);
    final type = jsonString(circle, ['type', 'courseType', 'course_type']);
    final schedule = jsonString(circle, [
      'scheduleTime',
      'schedule_time',
      'schedule',
    ]);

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

  Widget _buildNavButton(
    BuildContext context, {
    required String title,
    required VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.primaryLight : AppColors.primary;

    return Opacity(
      opacity: onTap == null ? 0.55 : 1,
      child: SizedBox(
        width: double.infinity,
        child: AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.p16,
            vertical: AppDimensions.p16,
          ),
          borderRadius: AppDimensions.radiusXL,
          onTap: onTap,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.p8),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 22,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.p10),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
            ),
          ),
          const SizedBox(width: AppDimensions.p12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 1,
      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
    );
  }
}
