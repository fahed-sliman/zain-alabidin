import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/initials.dart';
import '../../../core/utils/json_reader.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/teacher/teacher_halaqah.dart';
import '../../../models/teacher/teacher_student.dart';
import '../../admin/shared/widgets/admin_avatar.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../notes/teacher_student_notes_screen.dart';
import '../sessions/teacher_sessions_screen.dart';

class TeacherHalaqahManageScreen extends StatefulWidget {
  final TeacherHalaqah halaqah;

  const TeacherHalaqahManageScreen({super.key, required this.halaqah});

  @override
  State<TeacherHalaqahManageScreen> createState() =>
      _TeacherHalaqahManageScreenState();
}

class _TeacherHalaqahManageScreenState
    extends State<TeacherHalaqahManageScreen> {
  bool _isLoading = true;
  List<TeacherStudent> _students = const [];
  int _sessionCount = 0;
  int _studentCountFromApi = 0;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);
    try {
      final api = getIt<ApiClient>();
      final data = await api.get(
        '/quran-circles/management/${widget.halaqah.id}',
      );
      if (!mounted) return;
      final json = data is Map<String, dynamic>
          ? data
          : (data is Map ? data.cast<String, dynamic>() : <String, dynamic>{});
      final studentsRaw = json['students'];
      final students = studentsRaw is List
          ? studentsRaw
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .map(
                (m) => TeacherStudent(
                  id: jsonString(m, ['id', 'studentId']),
                  name: jsonString(m, ['name', 'fullName', 'studentName']),
                  imageUrl: jsonString(m, ['image', 'imageUrl', 'image_url', 'avatar', 'photo']),
                ),
              )
              .toList()
          : <TeacherStudent>[];
      setState(() {
        _students = students;
        _sessionCount = jsonInt(json, ['sessionCount']);
        _studentCountFromApi = jsonInt(json, ['studentCount']);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      // Fallback to repo method
      try {
        final students = await getIt<TeacherRepository>().fetchHalaqahStudents(
          widget.halaqah.id,
        );
        if (!mounted) return;
        setState(() {
          _students = students;
          _sessionCount = widget.halaqah.sessionsCount;
          _studentCountFromApi = widget.halaqah.studentsCount;
          _isLoading = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _students = const [];
          _sessionCount = widget.halaqah.sessionsCount;
          _studentCountFromApi = widget.halaqah.studentsCount;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final halaqah = widget.halaqah;

    return AppScreenScaffold(
      title: AppStrings.adminHalaqahManage,
      onBack: () => Navigator.of(context).pop(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.p16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimensions.p16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    halaqah.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.p14),
                  Row(
                    children: [
                      Expanded(
                        child: _StatBox(
                          value: '$_sessionCount',
                          label: AppStrings.adminSessionsCount,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p12),
                      Expanded(
                        child: _StatBox(
                          value:
                              '${_students.isNotEmpty ? _students.length : (_studentCountFromApi > 0 ? _studentCountFromApi : halaqah.studentsCount)}',
                          label: AppStrings.adminHalaqahStudentsCount,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.p14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                TeacherSessionsScreen(halaqah: halaqah),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.accentGold,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusM,
                          ),
                        ),
                      ),
                      child: const Text(
                        AppStrings.adminViewSessions,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentGold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.p24),
            Text(
              AppStrings.adminStudentsLabel,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppDimensions.p12),
            if (_isLoading)
              const AppLoading()
            else if (_students.isEmpty)
              const AppEmptyState(message: 'لا يوجد طلاب في هذه الحلقة')
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _students.length,
                itemBuilder: (context, index) {
                  final student = _students[index];
                  return AppCard(
                    margin: const EdgeInsets.only(bottom: AppDimensions.p10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.p16,
                      vertical: AppDimensions.p12,
                    ),
                    borderRadius: AppDimensions.radiusXL,
                    child: Row(
                      children: [
                        AdminAvatar(
                          initials: nameInitials(student.name),
                          imageUrl: student.imageUrl,
                        ),
                        const SizedBox(width: AppDimensions.p12),
                        Expanded(
                          child: Text(
                            student.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.textDark,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => TeacherStudentNotesScreen(
                                  studentId: student.id,
                                  studentName: student.name,
                                  halaqahId: widget.halaqah.id,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.edit_note_rounded,
                            color: AppColors.primary,
                            size: 26,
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

class _StatBox extends StatelessWidget {
  final String value;
  final String label;

  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.p12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.accentGold,
            ),
          ),
        ],
      ),
    );
  }
}
