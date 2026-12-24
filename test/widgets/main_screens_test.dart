import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/core/theme/theme_bloc/theme_bloc.dart';
import 'package:my_masjid/cubits/announcements/announcements_cubit.dart';
import 'package:my_masjid/cubits/attendance/attendance_cubit.dart';
import 'package:my_masjid/cubits/courses/courses_cubit.dart';
import 'package:my_masjid/cubits/home/home_cubit.dart';
import 'package:my_masjid/cubits/notifications/notifications_cubit.dart';
import 'package:my_masjid/cubits/profile/profile_cubit.dart';
import 'package:my_masjid/cubits/profile/profile_state.dart';
import 'package:my_masjid/cubits/recitation/recitation_cubit.dart';
import 'package:my_masjid/models/announcement_model.dart';
import 'package:my_masjid/models/attendance_model.dart';
import 'package:my_masjid/models/course_model.dart';
import 'package:my_masjid/models/notification_model.dart';
import 'package:my_masjid/models/parent_model.dart';
import 'package:my_masjid/models/recitation_model.dart';
import 'package:my_masjid/models/student_dashboard.dart';
import 'package:my_masjid/models/student_model.dart';
import 'package:my_masjid/models/surah_progress.dart';
import 'package:my_masjid/models/teacher_note.dart';
import 'package:my_masjid/views/announcements/announcements_screen.dart';
import 'package:my_masjid/views/attendance/attendance_screen.dart';
import 'package:my_masjid/views/courses/courses_screen.dart';
import 'package:my_masjid/views/home/home_screen.dart';
import 'package:my_masjid/views/notes/notes_screen.dart';
import 'package:my_masjid/views/notifications/notifications_screen.dart';
import 'package:my_masjid/views/profile/profile_screen.dart';
import 'package:my_masjid/views/recitation/recitation_screen.dart';
import 'package:my_masjid/views/surah_saved/surah_list_screen.dart';

import '../support/fakes.dart';

const quranCourse = CourseModel(id: 'c1', name: 'حفظ', type: 'quran');
const scienceCourse = CourseModel(id: 'c2', name: 'فيزياء', type: 'physics');
const dashboard = StudentDashboard(
  studentName: 'أحمد',
  latestRecitation: RecitationBrief(
    surahName: 'البقرة',
    fromAyah: 1,
    toAyah: 5,
  ),
  courses: <CourseModel>[quranCourse],
  announcements: <AnnouncementModel>[
    AnnouncementModel(id: 'a1', title: 'إعلان المسجد', content: 'نص الإعلان'),
  ],
);

void main() {
  tearDown(() => getIt.reset());

  group('HomeScreen', () {
    testWidgets('renders the dashboard content', (tester) async {
      await TestServices().register();
      final homeCubit = HomeCubit(
        dashboardRepository: FakeDashboardRepository(dashboard: dashboard),
      );
      final notificationsCubit = NotificationsCubit(
        notificationsRepository: FakeNotificationsRepository(),
      );
      addTearDown(homeCubit.close);
      addTearDown(notificationsCubit.close);
      await homeCubit.loadDashboard();

      await tester.pumpWidget(
        appWithProviders(
          routes: stubRoutes(),
          home: MultiBlocProvider(
            providers: [
              BlocProvider<HomeCubit>.value(value: homeCubit),
              BlocProvider<NotificationsCubit>.value(value: notificationsCubit),
            ],
            child: const HomeScreen(),
          ),
        ),
      );
      await pumpFrames(tester);

      expect(find.text('أحمد'), findsOneWidget);
      expect(find.text('حفظ'), findsOneWidget);
      expect(find.text('إعلان المسجد'), findsOneWidget);
    });
  });

  group('CoursesScreen', () {
    testWidgets('fetches courses and switches tabs', (tester) async {
      final services = await TestServices(
        coursesRepository: FakeCoursesRepository(
          courses: const <CourseModel>[quranCourse, scienceCourse],
        ),
      ).register();
      final cubit = CoursesCubit(coursesRepository: services.coursesRepository);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        appWithProviders(
          routes: stubRoutes(),
          home: BlocProvider<CoursesCubit>.value(
            value: cubit,
            child: const CoursesScreen(),
          ),
        ),
      );
      await pumpFrames(tester);

      expect(find.text(AppStrings.quranCoursesTab), findsOneWidget);
      expect(find.text('حفظ'), findsOneWidget);
      expect(find.text('فيزياء'), findsNothing);

      await tester.tap(find.text(AppStrings.scientificCoursesTab));
      await pumpFrames(tester);

      expect(find.text('فيزياء'), findsOneWidget);
      expect(find.text('حفظ'), findsNothing);
    });
  });

  group('AnnouncementsScreen', () {
    testWidgets('renders the announcement list', (tester) async {
      final services = await TestServices(
        announcementsRepository: FakeAnnouncementsRepository(
          announcements: const <AnnouncementModel>[
            AnnouncementModel(id: 'a1', title: 'إعلان', content: 'نص'),
          ],
        ),
      ).register();
      final cubit = AnnouncementsCubit(
        announcementsRepository: services.announcementsRepository,
      );
      addTearDown(cubit.close);
      await cubit.fetchAnnouncements();

      await tester.pumpWidget(
        appWithProviders(
          routes: stubRoutes(),
          home: BlocProvider<AnnouncementsCubit>.value(
            value: cubit,
            child: const AnnouncementsScreen(),
          ),
        ),
      );
      await pumpFrames(tester);

      expect(find.text(AppStrings.announcementsScreenTitle), findsOneWidget);
      expect(find.text('إعلان'), findsOneWidget);
    });
  });

  group('RecitationScreen', () {
    testWidgets('fetches on init and renders the log', (tester) async {
      final services = await TestServices(
        recitationRepository: FakeRecitationRepository(
          page: const RecitationPageData(
            records: <RecitationRecord>[
              RecitationRecord(
                surahName: 'البقرة',
                fromAyah: 1,
                toAyah: 5,
                grade: 0,
              ),            ],
          ),
        ),
      ).register();
      final cubit = RecitationCubit(
        recitationRepository: services.recitationRepository,
        coursesRepository: services.coursesRepository,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        appWithProviders(
          routes: stubRoutes(),
          home: BlocProvider<RecitationCubit>.value(
            value: cubit,
            child: const RecitationScreen(),
          ),
        ),
      );
      await pumpFrames(tester);

      expect(find.text(AppStrings.recitationLog), findsOneWidget);
      expect(find.text('البقرة'), findsOneWidget);
      expect(find.textContaining('0/10', findRichText: true), findsOneWidget);
      expect(services.recitationRepository.calls, 1);
    });
  });

  group('AttendanceScreen', () {
    testWidgets('renders the summary and records', (tester) async {
      final services = await TestServices(
        attendanceRepository: FakeAttendanceRepository(
          page: const AttendancePageData(
            records: <AttendanceRecord>[
              AttendanceRecord(courseName: 'حفظ', kind: AttendanceKind.present),
            ],
          ),
        ),
        coursesRepository: FakeCoursesRepository(
          courses: const <CourseModel>[quranCourse],
        ),
      ).register();
      final cubit = AttendanceCubit(
        attendanceRepository: services.attendanceRepository,
        coursesRepository: services.coursesRepository,
      );
      addTearDown(cubit.close);
      await cubit.initialize();

      await tester.pumpWidget(
        appWithProviders(
          routes: stubRoutes(),
          home: BlocProvider<AttendanceCubit>.value(
            value: cubit,
            child: const AttendanceScreen(),
          ),
        ),
      );
      await pumpFrames(tester);

      expect(find.text(AppStrings.attendanceLog), findsOneWidget);
      expect(find.text('حفظ'), findsWidgets);
    });
  });

  group('NotificationsScreen', () {
    testWidgets('renders notifications', (tester) async {
      await TestServices(
        notificationsRepository: FakeNotificationsRepository(
          notifications: const <NotificationModel>[
            NotificationModel(id: 'n1', title: 'تنبيه', body: 'نص'),
          ],
        ),
      ).register();

      await tester.pumpWidget(
        appWithProviders(
          home: const NotificationsScreen(),
          routes: stubRoutes(),
        ),
      );
      await pumpFrames(tester);

      expect(find.text(AppStrings.notificationsTitle), findsOneWidget);
      expect(find.text('تنبيه'), findsOneWidget);
    });
  });

  group('NotesScreen', () {
    testWidgets('renders teacher notes', (tester) async {
      await TestServices(
        notesRepository: FakeNotesRepository(
          notes: const <TeacherNote>[
            TeacherNote(teacherName: 'خالد', content: 'متميز'),
          ],
        ),
      ).register();

      await tester.pumpWidget(
        appWithProviders(home: const NotesScreen(), routes: stubRoutes()),
      );
      await pumpFrames(tester);

      expect(find.text(AppStrings.notesTitle), findsOneWidget);
      expect(find.text('متميز'), findsOneWidget);
      expect(find.textContaining('خالد', findRichText: true), findsOneWidget);
    });
  });

  group('SurahListScreen', () {
    testWidgets('renders the merged surah progress', (tester) async {
      await TestServices(
        progressRepository: FakeProgressRepository(
          surahs: const <SurahProgress>[
            SurahProgress(
              name: 'Al-Baqarah',
              totalAyahs: 286,
              recitedAyahsCount: 100,
            ),
          ],
        ),
      ).register();

      await tester.pumpWidget(
        appWithProviders(home: const SurahListScreen(), routes: stubRoutes()),
      );
      await pumpFrames(tester);

      expect(find.text(AppStrings.savedSurahsTitle), findsOneWidget);
      expect(find.text('${AppStrings.surah} البقرة'), findsOneWidget);
    });
  });

  group('ProfileScreen', () {
    testWidgets('shows the parent and logs out through the dialog', (
      tester,
    ) async {
      final services = await TestServices(
        studentRepository: FakeStudentRepository(
          parent: const ParentModel(
            name: 'والد أحمد',
            email: 'parent@example.com',
            dateOfJoin: '',
          ),
          students: const <StudentModel>[
            StudentModel(id: 's1', firstName: 'أحمد', lastName: 'محمد'),
          ],
        ),
      ).register();
      final themeBloc = ThemeBloc(storageService: services.storage);
      final profileCubit = ProfileCubit(
        studentRepository: services.studentRepository,
        storageService: services.storage,
        authService: services.authService,
      );
      addTearDown(themeBloc.close);
      addTearDown(profileCubit.close);

      await tester.pumpWidget(
        appWithProviders(
          routes: stubRoutes(),
          home: MultiBlocProvider(
            providers: [
              BlocProvider<ThemeBloc>.value(value: themeBloc),
              BlocProvider<ProfileCubit>.value(value: profileCubit),
            ],
            child: const ProfileScreen(),
          ),
        ),
      );
      await pumpFrames(tester);

      expect(find.text(AppStrings.profileScreenTitle), findsOneWidget);
      expect(find.text('والد أحمد'), findsOneWidget);

      await tester.tap(find.text(AppStrings.logout));
      await pumpFrames(tester);
      expect(find.text(AppStrings.logoutConfirmMessage), findsOneWidget);

      await tester.tap(find.text(AppStrings.logout).last);
      await pumpFrames(tester);

      expect(profileCubit.state.status, ProfileStatus.loggedOut);
    });
  });
}
