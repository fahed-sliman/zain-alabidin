import '../constants/app_strings.dart';

/// Internal announcement audiences are backend enum values; the UI shows
/// localized labels. Keep the conversion in one place so no screen sends an
/// Arabic label as `audience`.
class Audience {
  Audience._();

  static const String all = 'all';
  static const String parent = 'parent';
  static const String teacher = 'teacher';
  static const String admin = 'admin';
  static const String superAdmin = 'super_admin';

  /// Display labels used by the existing admin selector, in the same order.
  static const List<String> displayOptions = <String>[
    AppStrings.adminAnnouncementAudienceAll,
    AppStrings.adminAnnouncementAudienceStudents,
    AppStrings.adminAnnouncementAudienceParents,
    AppStrings.adminAnnouncementAudienceTeachers,
  ];

  /// Backend enum values have no `student` role; parent-facing announcements
  /// are sent as `parent` for both student/parent labels.
  static String fromDisplayLabel(String label) {
    switch (label) {
      case AppStrings.adminAnnouncementAudienceStudents:
      case AppStrings.adminAnnouncementAudienceParents:
        return parent;
      case AppStrings.adminAnnouncementAudienceTeachers:
        return teacher;
      default:
        return all;
    }
  }

  static String displayLabel(String audience) {
    switch (audience) {
      case parent:
        return AppStrings.adminAnnouncementAudienceParents;
      case teacher:
        return AppStrings.adminAnnouncementAudienceTeachers;
      case admin:
      case superAdmin:
        return AppStrings.adminAnnouncementAudienceTeachers;
      default:
        return AppStrings.adminAnnouncementAudienceAll;
    }
  }
}
