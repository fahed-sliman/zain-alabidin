import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/models/admin/admin_halaqah.dart';
import 'package:my_masjid/views/admin/halaqat/admin_halaqat_screen.dart';
import 'package:my_masjid/views/shared/widgets/app_empty_state.dart';
import 'package:my_masjid/views/shared/widgets/app_error_state.dart';
import 'package:my_masjid/views/shared/widgets/app_loading.dart';

import '../support/fakes.dart';

class DelayedHalaqatRepository extends FakeAdminReadRepository {
  final Completer<List<AdminHalaqah>> completer = Completer<List<AdminHalaqah>>();

  @override
  Future<List<AdminHalaqah>> fetchHalaqat(String courseId) => completer.future;
}

void main() {
  tearDown(() => getIt.reset());

  Future<void> pumpScreen(WidgetTester tester) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(
      appWithProviders(
        home: const AdminHalaqatScreen(
          courseId: 'c1',
          courseName: 'دورة القرآن',
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows loading until the course circles arrive', (tester) async {
    final repository = DelayedHalaqatRepository();
    await TestServices(adminReadRepository: repository).register();

    await pumpScreen(tester);

    expect(find.byType(AppLoading), findsOneWidget);

    repository.completer.complete(const <AdminHalaqah>[]);
    await pumpFrames(tester);

    expect(find.byType(AppLoading), findsNothing);
    expect(find.byType(AppEmptyState), findsOneWidget);
  });

  testWidgets('shows empty state when the course has no circles', (tester) async {
    await TestServices(
      adminReadRepository: FakeAdminReadRepository(),
    ).register();

    await pumpScreen(tester);
    await pumpFrames(tester);

    expect(find.byType(AppEmptyState), findsOneWidget);
    expect(find.text(AppStrings.adminHalaqatEmpty), findsOneWidget);
  });

  testWidgets('shows an error state and retry recovers', (tester) async {
    final repository = FakeAdminReadRepository(error: appError('تعذر الاتصال'));
    await TestServices(adminReadRepository: repository).register();

    await pumpScreen(tester);
    await pumpFrames(tester);

    expect(find.byType(AppErrorState), findsOneWidget);
    expect(find.text('تعذر الاتصال'), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text(AppStrings.retry));
    await pumpFrames(tester);

    expect(find.byType(AppErrorState), findsNothing);
    expect(find.byType(AppEmptyState), findsOneWidget);
  });
}
