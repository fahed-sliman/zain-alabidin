import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/cubits/admin/admin_courses_cubit.dart';
import 'package:my_masjid/cubits/admin/admin_list_cubit.dart';
import 'package:my_masjid/cubits/admin/admin_navigation_cubit.dart';
import 'package:my_masjid/data/repositories/admin/admin_announcements_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_courses_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_students_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_supervisors_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_teachers_repository.dart';
import 'package:my_masjid/models/admin/admin_announcement.dart';
import 'package:my_masjid/models/admin/admin_student.dart';
import 'package:my_masjid/models/admin/admin_supervisor.dart';
import 'package:my_masjid/models/admin/admin_teacher.dart';
import 'package:my_masjid/views/admin/admin_gate.dart';
import 'package:my_masjid/views/admin/main_wrapper/admin_main_wrapper_screen.dart';
import 'package:my_masjid/views/admin/shared/widgets/admin_bottom_navigation.dart';

import '../support/fakes.dart';

Widget _wrapper({bool isSuperAdmin = false}) {
  return AdminRoleScope(
    isSuperAdmin: isSuperAdmin,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AdminNavigationCubit()),
        BlocProvider(
          create: (_) =>
              AdminCoursesCubit(repository: getIt<AdminCoursesRepository>()),
        ),
        BlocProvider(
          create: (_) => AdminListCubit<AdminStudent>(
            fetch: () => getIt<AdminStudentsRepository>().fetchStudents(),
            matches: (item, query) => item.name.contains(query),
          ),
        ),
        BlocProvider(
          create: (_) => AdminListCubit<AdminTeacher>(
            fetch: () => getIt<AdminTeachersRepository>().fetchTeachers(),
            matches: (item, query) => item.name.contains(query),
          ),
        ),
        BlocProvider(
          create: (_) => AdminListCubit<AdminSupervisor>(
            fetch: () => getIt<AdminSupervisorsRepository>().fetchSupervisors(),
            matches: (item, query) => item.name.contains(query),
          ),
        ),
        BlocProvider(
          create: (_) => AdminListCubit<AdminAnnouncement>(
            fetch: () =>
                getIt<AdminAnnouncementsRepository>().fetchAnnouncements(),
            matches: (item, query) => item.title.contains(query),
          ),
        ),
      ],
      child: const AdminMainWrapperScreen(),
    ),
  );
}

void main() {
  setUp(() async {
    await TestServices().register();
  });

  tearDown(() => getIt.reset());

  testWidgets('shows five Figma labels and switches tabs', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      appWithProviders(home: _wrapper(isSuperAdmin: true)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AdminBottomNavigation), findsOneWidget);
    for (final label in AdminBottomNavigation.items.map((item) => item.label)) {
      expect(find.text(label), findsWidgets);
    }

    final studentsLabel = AppStrings.adminStudentsTitle;
    await tester.tap(find.text(studentsLabel).last);
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<AdminBottomNavigation>(find.byType(AdminBottomNavigation))
          .currentIndex,
      1,
    );
  });

  testWidgets('regular admin does not see the supervisors tab', (tester) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(appWithProviders(home: _wrapper()));
    await tester.pumpAndSettle();

    final nav = tester.widget<AdminBottomNavigation>(
      find.byType(AdminBottomNavigation),
    );
    expect(nav.isSuperAdmin, isFalse);
    expect(find.text(AppStrings.adminSupervisorsTitle), findsNothing);

    final visibleLabels = AdminBottomNavigation.visibleItems(
      isSuperAdmin: false,
    ).map((item) => item.label).toList();
    expect(visibleLabels, hasLength(4));
    for (final label in visibleLabels) {
      expect(find.text(label), findsWidgets);
    }
  });

  testWidgets('pushed detail screens keep the bottom nav visible', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      appWithProviders(home: _wrapper(isSuperAdmin: true)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(AdminBottomNavigation), findsOneWidget);
    expect(
      tester
          .widget<AdminBottomNavigation>(find.byType(AdminBottomNavigation))
          .currentIndex,
      0,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(AdminBottomNavigation), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
  });

  testWidgets('header notifications open inside the active tab', (
    tester,
  ) async {
    await usePhoneSurface(tester);
    await tester.pumpWidget(
      appWithProviders(home: _wrapper(isSuperAdmin: true)),
    );
    await tester.pumpAndSettle();

    final bell = find.byIcon(Icons.notifications_none_rounded);
    await tester.tap(bell.first);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.notificationsTitle), findsWidgets);
    expect(find.byType(AdminBottomNavigation), findsOneWidget);
  });
}
