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
  });

  test('backend audience values render localized labels only', () {
    expect(Audience.displayLabel(Audience.all), 'الجميع');
    expect(Audience.displayLabel(Audience.parent), 'أولياء الأمور فقط');
    expect(Audience.displayLabel(Audience.teacher), 'الأساتذة فقط');
    expect(Audience.displayLabel('دورات القرآن'), 'الجميع');
  });
}
