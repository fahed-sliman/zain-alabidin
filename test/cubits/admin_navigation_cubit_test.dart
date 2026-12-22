import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/cubits/admin/admin_navigation_cubit.dart';

void main() {
  group('AdminNavigationCubit', () {
    test('starts on the courses tab', () {
      expect(AdminNavigationCubit().state, 0);
    });

    test('changeTab updates the selected index', () {
      final cubit = AdminNavigationCubit();

      cubit.changeTab(3);

      expect(cubit.state, 3);
    });

    test('changeTab ignores an already selected index', () {
      final cubit = AdminNavigationCubit();

      cubit.changeTab(0);

      expect(cubit.state, 0);
    });
  });
}
