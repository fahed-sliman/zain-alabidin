import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/cubits/home/home_cubit.dart';
import 'package:my_masjid/cubits/home/home_state.dart';
import 'package:my_masjid/models/student_dashboard.dart';

import '../support/fakes.dart';

void main() {
  group('HomeCubit.loadDashboard', () {
    test('loading -> success with the dashboard payload', () async {
      const dashboard = StudentDashboard(
        studentName: 'أحمد',
        latestRecitation: RecitationBrief(
          surahName: 'البقرة',
          fromAyah: 1,
          toAyah: 10,
        ),
      );
      final repository = FakeDashboardRepository(dashboard: dashboard);
      final cubit = HomeCubit(dashboardRepository: repository);
      addTearDown(cubit.close);

      final statuses = <HomeStatus>[];
      final subscription = cubit.stream.listen(
        (state) => statuses.add(state.status),
      );

      await cubit.loadDashboard();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(
        statuses,
        containsAllInOrder(<HomeStatus>[
          HomeStatus.loading,
          HomeStatus.success,
        ]),
      );
      expect(cubit.state.status, HomeStatus.success);
      expect(cubit.state.dashboard.studentName, 'أحمد');
      expect(repository.calls, 1);
    });

    test('maps an AppException to its failure message', () async {
      final repository = FakeDashboardRepository(
        error: appError('تعذّر التحميل'),
      );
      final cubit = HomeCubit(dashboardRepository: repository);
      addTearDown(cubit.close);

      await cubit.loadDashboard();

      expect(cubit.state.status, HomeStatus.failure);
      expect(cubit.state.failure?.message, 'تعذّر التحميل');
    });

    test('uses homeFailed for unexpected errors', () async {
      final repository = FakeDashboardRepository(error: Exception('boom'));
      final cubit = HomeCubit(dashboardRepository: repository);
      addTearDown(cubit.close);

      await cubit.loadDashboard();

      expect(cubit.state.status, HomeStatus.failure);
      expect(cubit.state.failure?.message, AppStrings.homeFailed);
    });
  });
}
