import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/core/theme/theme_bloc/theme_bloc.dart';
import 'package:my_masjid/cubits/announcements/announcements_cubit.dart';
import 'package:my_masjid/cubits/attendance/attendance_cubit.dart';
import 'package:my_masjid/cubits/home/home_cubit.dart';
import 'package:my_masjid/cubits/navigation/navigation_cubit.dart';
import 'package:my_masjid/cubits/notifications/notifications_cubit.dart';
import 'package:my_masjid/cubits/profile/profile_cubit.dart';
import 'package:my_masjid/cubits/recitation/recitation_cubit.dart';
import 'package:my_masjid/models/recitation_model.dart';
import 'package:my_masjid/views/main_wrapper/main_wrapper_screen.dart';

import '../support/fakes.dart';

void main() {
  tearDown(() => getIt.reset());

  testWidgets('shows the home tab and switches to recitation', (tester) async {
    final services = await TestServices(
      recitationRepository: FakeRecitationRepository(
        page: const RecitationPageData(
          records: <RecitationRecord>[
            RecitationRecord(
              surahName: 'البقرة',
              fromAyah: 1,
              toAyah: 5,
              grade: 0,
            ),          ],
        ),
      ),
    ).register();

    final navigationCubit = NavigationCubit();
    final homeCubit = HomeCubit(
      dashboardRepository: services.dashboardRepository,
    );
    final recitationCubit = RecitationCubit(
      recitationRepository: services.recitationRepository,
      coursesRepository: services.coursesRepository,
    );
    final notificationsCubit = NotificationsCubit(
      notificationsRepository: services.notificationsRepository,
    );
    final attendanceCubit = AttendanceCubit(
      attendanceRepository: services.attendanceRepository,
      coursesRepository: services.coursesRepository,
    );
    final announcementsCubit = AnnouncementsCubit(
      announcementsRepository: services.announcementsRepository,
    );
    final profileCubit = ProfileCubit(
      studentRepository: services.studentRepository,
      storageService: services.storage,
      authService: services.authService,
    );
    final themeBloc = ThemeBloc(storageService: services.storage);

    addTearDown(navigationCubit.close);
    addTearDown(homeCubit.close);
    addTearDown(recitationCubit.close);
    addTearDown(notificationsCubit.close);
    addTearDown(attendanceCubit.close);
    addTearDown(announcementsCubit.close);
    addTearDown(profileCubit.close);
    addTearDown(themeBloc.close);

    await homeCubit.loadDashboard();
    await attendanceCubit.initialize();
    await announcementsCubit.fetchAnnouncements();
    await notificationsCubit.fetchNotifications();

    await tester.pumpWidget(
      appWithProviders(
        storage: services.storage,
        routes: stubRoutes(),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<NavigationCubit>.value(value: navigationCubit),
            BlocProvider<HomeCubit>.value(value: homeCubit),
            BlocProvider<RecitationCubit>.value(value: recitationCubit),
            BlocProvider<NotificationsCubit>.value(value: notificationsCubit),
            BlocProvider<AttendanceCubit>.value(value: attendanceCubit),
            BlocProvider<AnnouncementsCubit>.value(value: announcementsCubit),
            BlocProvider<ProfileCubit>.value(value: profileCubit),
            BlocProvider<ThemeBloc>.value(value: themeBloc),
          ],
          child: const MainWrapperScreen(),
        ),
      ),
    );
    await pumpFrames(tester);

    expect(navigationCubit.state, 0);
    expect(find.text(AppStrings.navHome), findsOneWidget);

    await tester.tap(find.text(AppStrings.navRecitation));
    await pumpFrames(tester);

    expect(navigationCubit.state, 1);
    expect(find.text(AppStrings.recitationLog), findsOneWidget);
  });
}
