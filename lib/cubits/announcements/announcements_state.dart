import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/announcement_model.dart';

enum AnnouncementsStatus { initial, loading, success, failure }

class AnnouncementsState extends Equatable {
  final AnnouncementsStatus status;
  final List<AnnouncementModel> announcements;
  final String? selectedCategory;
  final Failure? failure;

  const AnnouncementsState({
    this.status = AnnouncementsStatus.initial,
    this.announcements = const [],
    this.selectedCategory,
    this.failure,
  });

  /// Pinned announcements first, newest to oldest.
  List<AnnouncementModel> get pinnedAnnouncements =>
      announcements.where((announcement) => announcement.isPinned).toList();

  List<AnnouncementModel> get restAnnouncements =>
      announcements.where((announcement) => !announcement.isPinned).toList();

  List<String> get categories {
    final names = <String>[];
    for (final announcement in announcements) {
      if (announcement.category.isNotEmpty &&
          !names.contains(announcement.category)) {
        names.add(announcement.category);
      }
    }
    return names;
  }

  List<AnnouncementModel> get filteredAnnouncements {
    if (selectedCategory == null) return announcements;
    return announcements
        .where((announcement) => announcement.category == selectedCategory)
        .toList();
  }

  AnnouncementsState copyWith({
    AnnouncementsStatus? status,
    List<AnnouncementModel>? announcements,
    String? selectedCategory,
    Failure? failure,
    bool clearCategory = false,
  }) {
    return AnnouncementsState(
      status: status ?? this.status,
      announcements: announcements ?? this.announcements,
      selectedCategory: clearCategory
          ? null
          : selectedCategory ?? this.selectedCategory,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, announcements, selectedCategory, failure];
}
