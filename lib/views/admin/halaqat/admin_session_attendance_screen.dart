import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/admin/admin_sessions_repository.dart';
import '../../../models/admin/admin_session_attendance.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_avatar.dart';

class AdminSessionAttendanceScreen extends StatefulWidget {
  final String sessionId;
  final String sessionDate;

  const AdminSessionAttendanceScreen({
    super.key,
    required this.sessionId,
    this.sessionDate = '',
  });

  @override
  State<AdminSessionAttendanceScreen> createState() =>
      _AdminSessionAttendanceScreenState();
}

class _AdminSessionAttendanceScreenState
    extends State<AdminSessionAttendanceScreen> {
  bool _isLoading = true;
  String? _error;
  List<AdminSessionAttendanceRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  Future<void> _loadAttendance() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final records = await getIt<AdminSessionsRepository>()
          .fetchSessionAttendance(widget.sessionId);
      if (!mounted) return;
      setState(() {
        _records = records;
        _isLoading = false;
      });
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error.failure.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = AppStrings.errorOccurred;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScreenScaffold(
      title: AppStrings.adminViewAttendance,
      onBack: () => Navigator.of(context).pop(),
      body: _isLoading
          ? const AppLoading()
          : _error != null
          ? AppErrorState(message: _error!, onRetry: _loadAttendance)
          : _records.isEmpty
          ? const AppEmptyState(
              message: AppStrings.noAttendanceData,
              icon: Icons.checklist_rounded,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppDimensions.p16),
              physics: const BouncingScrollPhysics(),
              itemCount: _records.length,
              itemBuilder: (context, index) {
                final record = _records[index];
                final isPresent = record.isPresent;
                final displayName = record.studentName.trim().isNotEmpty
                    ? record.studentName
                    : AppStrings.unknownStudent;

                return AppCard(
                  margin: const EdgeInsets.only(bottom: AppDimensions.p12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.p16,
                    vertical: AppDimensions.p12,
                  ),
                  borderRadius: AppDimensions.radiusXL,
                  child: Row(
                    children: [
                      AdminAvatar(
                        initials: displayName.isNotEmpty
                            ? displayName.substring(0, 1)
                            : '?',
                        imageUrl: record.imageUrl,
                      ),
                      const SizedBox(width: AppDimensions.p12),
                      Expanded(
                        child: Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p8),
                      _AttendanceStatusBadge(
                        isPresent: isPresent,
                        isDark: isDark,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _AttendanceStatusBadge extends StatelessWidget {
  final bool isPresent;
  final bool isDark;

  const _AttendanceStatusBadge({required this.isPresent, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isPresent
        ? (isDark
              ? AppColors.activeGreenText.withValues(alpha: 0.18)
              : AppColors.activeGreenBg)
        : (isDark
              ? AppColors.errorText.withValues(alpha: 0.18)
              : AppColors.errorBgLight);
    final foregroundColor = isPresent
        ? (isDark ? AppColors.darkSuccessText : AppColors.activeGreenText)
        : (isDark ? AppColors.darkErrorText : AppColors.errorText);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.p12,
        vertical: AppDimensions.p8,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Text(
        isPresent ? AppStrings.present : AppStrings.absent,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: foregroundColor,
        ),
      ),
    );
  }
}
