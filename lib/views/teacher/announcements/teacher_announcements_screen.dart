import 'package:flutter/material.dart';

import '../../../app/injection.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/announcement_model.dart';
import '../../announcements/announcement_detail_screen.dart';
import '../../announcements/widgets/announcement_item_card.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_screen_scaffold.dart';

class TeacherAnnouncementsScreen extends StatefulWidget {
  const TeacherAnnouncementsScreen({super.key});

  @override
  State<TeacherAnnouncementsScreen> createState() =>
      _TeacherAnnouncementsScreenState();
}

class _TeacherAnnouncementsScreenState
    extends State<TeacherAnnouncementsScreen> {
  bool _isLoading = true;
  String? _error;
  List<AnnouncementModel> _announcements = [];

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
      final items = await getIt<TeacherRepository>().fetchAnnouncements();
      if (!mounted) return;
      setState(() {
        _announcements = items;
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
    final pinned = _announcements.where((a) => a.isPinned).toList();
    final rest = _announcements.where((a) => !a.isPinned).toList();

    return AppScreenScaffold(
      title: AppStrings.announcementsScreenTitle,
      body: _isLoading
          ? const AppLoading()
          : _error != null
          ? AppErrorState(message: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: _announcements.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      children: const [
                        SizedBox(height: 320),
                        AppEmptyState(
                          message: AppStrings.noAnnouncements,
                          icon: Icons.campaign_outlined,
                        ),
                      ],
                    )
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.all(AppDimensions.p16),
                      children: [
                        ...pinned.map((a) => _buildCard(context, a)),
                        if (pinned.isNotEmpty)
                          const SizedBox(height: AppDimensions.p12),
                        ...rest.map((a) => _buildCard(context, a)),
                      ],
                    ),
            ),
    );
  }

  Widget _buildCard(BuildContext context, AnnouncementModel announcement) {
    return AnnouncementItemCard(
      announcement: announcement,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AnnouncementDetailScreen(announcement: announcement),
        ),
      ),
    );
  }
}
