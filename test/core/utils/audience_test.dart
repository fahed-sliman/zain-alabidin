import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/core/utils/audience.dart';

void main() {
  test('display labels map to backend audience enum values', () {
    expect(
      Audience.fromDisplayLabel(AppStrings.adminAnnouncementAudienceAll),
      Audience.all,
    );
    expect(
      Audience.fromDisplayLabel(AppStrings.adminAnnouncementAudienceStudents),
      Audience.parent,
    );
    expect(
      Audience.fromDisplayLabel(AppStrings.adminAnnouncementAudienceParents),
      Audience.parent,
    );
    expect(
      Audience.fromDisplayLabel(AppStrings.adminAnnouncementAudienceTeachers),
      Audience.teacher,
    );
    expect(
      Audience.fromDisplayLabel(AppStrings.adminAnnouncementAudienceAdmins),
      Audience.admin,
    );
  });

  test('backend audience values render localized labels only', () {
    expect(Audience.displayLabel(Audience.all), 'الكل');
    expect(Audience.displayLabel(Audience.parent), 'أولياء الأمور');
    expect(Audience.displayLabel(Audience.teacher), 'المعلمون');
    expect(Audience.displayLabel(Audience.admin), 'الإدارة');
    expect(Audience.displayLabel(Audience.superAdmin), 'الإدارة');
    expect(Audience.displayLabel('دورات القرآن'), 'الكل');
  });
}
