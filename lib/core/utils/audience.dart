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

  /// Supported admin selector labels, mapped to the backend enum values.
  static const List<String> displayOptions = <String>[
    AppStrings.adminAnnouncementAudienceAll,
    AppStrings.adminAnnouncementAudienceParents,
    AppStrings.adminAnnouncementAudienceTeachers,
    AppStrings.adminAnnouncementAudienceAdmins,
  ];

  static String fromDisplayLabel(String label) {
    switch (label) {
      case AppStrings.adminAnnouncementAudienceParents:
      case AppStrings.adminAnnouncementAudienceStudents:
        return parent;
      case AppStrings.adminAnnouncementAudienceTeachers:
        return teacher;
      case AppStrings.adminAnnouncementAudienceAdmins:
        return admin;
      case AppStrings.adminAnnouncementAudienceAll:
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
        return AppStrings.adminAnnouncementAudienceAdmins;
      default:
        return AppStrings.adminAnnouncementAudienceAll;
    }
  }
}
