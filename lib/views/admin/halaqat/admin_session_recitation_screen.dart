import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/surah_names.dart';
import '../../../data/repositories/admin/admin_sessions_repository.dart';
import '../../../models/admin/admin_session_attendance.dart';
import '../../../models/admin/admin_session_recitation.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../shared/widgets/admin_session_recitation_readonly_card.dart';

class AdminSessionRecitationScreen extends StatefulWidget {
  final String sessionId;
  final String sessionDate;
  final String circleId;

  const AdminSessionRecitationScreen({
    super.key,
    required this.sessionId,
    this.sessionDate = '',
    required this.circleId,
  });

  @override
  State<AdminSessionRecitationScreen> createState() =>
      _AdminSessionRecitationScreenState();
}

class _AdminSessionRecitationScreenState
    extends State<AdminSessionRecitationScreen> {
  bool _isLoading = true;
  String? _error;
  List<AdminSessionRecitationRecord> _records = [];
  final Set<String> _expandedIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final repo = getIt<AdminSessionsRepository>();
      final results = await Future.wait([
        repo.fetchSessionAttendance(widget.sessionId),
        repo.fetchSessionRecitation(widget.sessionId),
      ]);
      final attendance = results[0] as List<AdminSessionAttendanceRecord>;
      final recitations = results[1] as List<AdminSessionRecitationRecord>;

      final byId = {for (final r in recitations) r.studentId: r};
      final records = attendance.map((a) {
        return byId[a.studentId] ??
            AdminSessionRecitationRecord(
              studentId: a.studentId,
              studentName: a.studentName,
              imageUrl: a.imageUrl,
              hasRecitation: false,
            );
      }).toList();
      for (final record in recitations) {
        if (!records.any((e) => e.studentId == record.studentId)) {
          records.add(record);
        }
      }

      final normalized = records.map(_normalize).toList();
      if (!mounted) return;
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
        _error = e is AppException ? e.failure.message : AppStrings.errorOccurred;
      });
    }
  }

  AdminSessionRecitationRecord _normalize(AdminSessionRecitationRecord r) {
    if (!r.hasRecitation) return r;
    final surahId = r.surahId > 0 ? r.surahId : 1;
    final requiredSurahId = r.requiredSurahId > 0
        ? r.requiredSurahId
        : _surahIdFromName(r.homeworkSurah);

    final reciteMax = SurahNames.ayahCountForSurahId(surahId);
    final homeworkMax = SurahNames.ayahCountForSurahId(requiredSurahId);
    final from = _clamp(r.fromAyah, reciteMax);
    var to = _clamp(r.toAyah, reciteMax);
    if (to < from) to = from;
    final homeworkFrom = _clamp(r.homeworkFromAyah, homeworkMax);
    var homeworkTo = _clamp(r.homeworkToAyah, homeworkMax);
    if (homeworkTo < homeworkFrom) homeworkTo = homeworkFrom;

    return r.copyWith(
      surahId: surahId,
      fromAyah: from,
      toAyah: to,
      requiredSurahId: requiredSurahId,
      homeworkFromAyah: homeworkFrom,
      homeworkToAyah: homeworkTo,
    );
  }

  int _clamp(int value, int max) {
    if (value < 1) return 1;
    if (value > max) return max;
    return value;
  }

  int _surahIdFromName(String name) {
    final index = SurahNames.arabic.indexOf(name.trim());
    return index >= 0 ? index + 1 : 1;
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

  @override
  Widget build(BuildContext context) {
    return AppScreenScaffold(
      title: AppStrings.adminViewRecitation,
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
                  ..._records.map(
                    (record) => AdminSessionRecitationReadOnlyCard(
                      record: record,
                      expanded: _expandedIds.contains(record.studentId),
                      onToggle: () => _toggleExpanded(record.studentId),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
