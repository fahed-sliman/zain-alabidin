import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/repositories/admin/admin_read_repository.dart';
import '../../../models/admin/admin_student.dart';
import '../../../models/surah_progress.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import '../../surah_saved/widgets/surah_progress_tile.dart';

class AdminStudentSurahProgressScreen extends StatefulWidget {
  final AdminStudent student;

  const AdminStudentSurahProgressScreen({super.key, required this.student});

  @override
  State<AdminStudentSurahProgressScreen> createState() =>
      _AdminStudentSurahProgressScreenState();
}

class _AdminStudentSurahProgressScreenState
    extends State<AdminStudentSurahProgressScreen> {
  bool _loading = true;
  String? _error;
  List<SurahProgress> _surahs = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final surahs = await getIt<AdminReadRepository>().fetchStudentSurahProgress(
        widget.student.id,
      );
      if (!mounted) return;
      setState(() {
        _surahs = surahs;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScreenScaffold(
      title: AppStrings.savedSurahsTitle,
      onBack: () => Navigator.of(context).pop(),
      body: _loading
          ? const AppLoading()
          : _error != null
              ? AppErrorState(
                  message: AppStrings.errorOccurred,
                  onRetry: _load,
                )
              : _surahs.isEmpty
                  ? const AppEmptyState(
                      message: AppStrings.noSurahProgress,
                      icon: Icons.menu_book_outlined,
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.p8,
                          horizontal: AppDimensions.p16,
                        ),
                        itemCount: _surahs.length,
                        itemBuilder: (context, index) {
                          return SurahProgressTile(
                            index: index,
                            surah: _surahs[index],
                          );
                        },
                      ),
                    ),
    );
  }
}
