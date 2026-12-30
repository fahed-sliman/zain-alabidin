import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/core/theme/app_theme.dart';
import 'package:my_masjid/cubits/teacher/teacher_sessions_cubit.dart';
import 'package:my_masjid/data/repositories/teacher/teacher_repository.dart';
import 'package:my_masjid/models/admin/admin_course.dart';
import 'package:my_masjid/models/admin/admin_session_attendance.dart';
import 'package:my_masjid/models/admin/admin_student.dart';
import 'package:my_masjid/models/admin/admin_teacher.dart';
import 'package:my_masjid/models/announcement_model.dart';
import 'package:my_masjid/models/attendance_model.dart';
import 'package:my_masjid/models/notification_model.dart';
import 'package:my_masjid/models/teacher/teacher_attendance_record.dart';
import 'package:my_masjid/models/teacher/teacher_session.dart';
import 'package:my_masjid/models/user_summary.dart';
import 'package:my_masjid/views/admin/courses/edit_course_screen.dart';
import 'package:my_masjid/views/admin/halaqat/admin_session_attendance_screen.dart';
import 'package:my_masjid/views/admin/shared/widgets/admin_form_action_button.dart';
import 'package:my_masjid/views/admin/students/edit_student_screen.dart';
import 'package:my_masjid/views/admin/teachers/edit_teacher_screen.dart';
import 'package:my_masjid/views/shared/widgets/app_card.dart';
import 'package:my_masjid/views/shared/widgets/app_error_state.dart';
import 'package:my_masjid/views/teacher/announcements/teacher_announcements_screen.dart';
import 'package:my_masjid/views/teacher/notifications/teacher_notifications_screen.dart';
import 'package:my_masjid/views/teacher/sessions/teacher_session_attendance_screen.dart';
import 'package:my_masjid/views/teacher/sessions/teacher_session_form_screen.dart';

import '../support/fakes.dart';

class RecordingTeacherRepository extends MockTeacherRepository {
  List<TeacherAttendanceRecord>? savedAttendance;
  TeacherSession? updatedSession;
  bool failAnnouncements = false;
  bool failNotifications = false;

  @override
  Future<void> saveSessionAttendance(
    String sessionId,
    List<TeacherAttendanceRecord> records,
  ) async {
    savedAttendance = List<TeacherAttendanceRecord>.from(records);
    await super.saveSessionAttendance(sessionId, records);
  }

  @override
  Future<TeacherSession> updateSession(TeacherSession session) async {
    updatedSession = session;
    return super.updateSession(session);
  }

  @override
  Future<List<AnnouncementModel>> fetchAnnouncements() async {
    if (failAnnouncements) throw appError('تعذر تحميل الإعلانات');
    return super.fetchAnnouncements();
  }

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    if (failNotifications) throw appError('تعذر تحميل الإشعارات');
    return super.fetchNotifications();
  }
}

void main() {
  tearDown(() => getIt.reset());

  Future<void> pumpPushed(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => screen),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await pumpFrames(tester);
  }

  testWidgets(
    'teacher attendance records and saves late status (D1)',
    (tester) async {
      usePhoneSurface(tester);
      await TestServices().register();
      final repo = RecordingTeacherRepository();
      getIt.registerLazySingleton<TeacherRepository>(() => repo);

      await pumpPushed(
        tester,
        const TeacherSessionAttendanceScreen(
          sessionId: 'sess-1',
          circleId: 'hq-1',
        ),
      );

      final student = find.text('أحمد السعيد');
      expect(student, findsOneWidget);
      expect(find.text(AppStrings.teacherPresent), findsWidgets);
      expect(find.text(AppStrings.teacherAbsent), findsWidgets);
      expect(find.text(AppStrings.teacherLate), findsWidgets);

      final card = find.ancestor(of: student, matching: find.byType(AppCard));
      await tester.tap(
        find.descendant(
          of: card,
          matching: find.text(AppStrings.teacherLate),
        ),
      );
      await tester.pump();

      await tester.ensureVisible(find.text(AppStrings.teacherSaveAttendance));
      await tester.tap(find.text(AppStrings.teacherSaveAttendance));
      await pumpFrames(tester);

      expect(repo.savedAttendance, isNotNull);
      final saved = repo.savedAttendance!.firstWhere(
        (record) => record.studentId == 'st-1',
      );
      expect(saved.status, AttendanceKind.late);
    },
  );

  testWidgets('admin attendance badge displays late separately (D1)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await TestServices(
      adminSessionsRepository: FakeAdminSessionsRepository(
        attendance: const [
          AdminSessionAttendanceRecord(
            studentId: 's1',
            studentName: 'أحمد',
            status: AttendanceKind.late,
          ),
        ],
      ),
    ).register();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: AdminSessionAttendanceScreen(sessionId: 'sess1'),
        ),
      ),
    );
    await tester.pump();
    await pumpFrames(tester);

    expect(find.text(AppStrings.late), findsOneWidget);
    expect(find.text(AppStrings.present), findsNothing);
    expect(find.text(AppStrings.absent), findsNothing);
  });

  testWidgets('editing a course initializes and sends isActive (D4)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    final writeRepo = FakeAdminWriteRepository();
    await TestServices(adminWriteRepository: writeRepo).register();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: AdminEditCourseScreen(
            course: AdminCourse(
              id: 'c1',
              name: 'دورة القرآن',
              type: 'دورة قرآن',
              schedule: 'يومياً',
              isActive: false,
            ),
          ),
        ),
      ),
    );
    await pumpFrames(tester);

    final switchFinder = find.byType(Switch);
    expect(tester.widget<Switch>(switchFinder).value, isFalse);
    await tester.tap(switchFinder);
    await tester.pump();

    await tester.tap(find.byType(AdminFormActionButton));
    await pumpFrames(tester);

    expect(writeRepo.lastCourseIsActive, isTrue);
  });

  testWidgets('removing an assigned teacher circle is blocked with a message (D3)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    const circles = [
      {
        'id': 1,
        'name': 'حلقة جزء عم',
        'courseName': 'دورة القرآن',
        'type': 'قرآن',
      },
    ];
    const user = UserSummary(
      id: 't1',
      name: 'أ. سالم',
      email: 'salem@example.com',
      role: 'teacher',
      isActive: true,
      circles: circles,
      availableCircles: circles,
    );
    await TestServices(
      usersRepository: FakeUsersRepository(adminTeachers: [user]),
    ).register();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: AdminEditTeacherScreen(
            teacher: AdminTeacher(
              id: 't1',
              name: 'أ. سالم',
              email: 'salem@example.com',
              isActive: true,
              circles: circles,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await pumpFrames(tester);

    expect(find.text('حلقة جزء عم — دورة القرآن'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await pumpFrames(tester);

    expect(
      find.text(AppStrings.adminTeacherCircleRemovalBlocked),
      findsOneWidget,
    );
    expect(find.text('حلقة جزء عم — دورة القرآن'), findsOneWidget);
  });

  testWidgets('student circle picker surfaces load errors (D6)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await TestServices(
      usersRepository: FakeUsersRepository(
        adminStudents: const [
          UserSummary(
            id: 's1',
            name: 'أحمد السعيد',
            email: 'ahmad@example.com',
          ),
        ],
      ),
      adminCoursesRepository: FakeAdminCoursesRepository(
        courses: const [
          AdminCourse(id: 'c1', name: 'دورة القرآن', type: 'دورة قرآن'),
        ],
      ),
      adminReadRepository: FakeAdminReadRepository(
        error: appError('فشل تحميل الحلقات'),
      ),
    ).register();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: AdminEditStudentScreen(
            student: AdminStudent(id: 's1', name: 'أحمد السعيد'),
          ),
        ),
      ),
    );
    await tester.pump();
    await pumpFrames(tester);

    expect(find.text(AppStrings.adminCirclesLoadError), findsOneWidget);
  });

  testWidgets('session form preserves arbitrary times and uses time picker (D5)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await TestServices().register();
    final repo = RecordingTeacherRepository();
    final cubit = TeacherSessionsCubit(repository: repo, halaqahId: 'hq-1');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: BlocProvider.value(
            value: cubit,
            child: const TeacherSessionFormScreen(
              halaqahId: 'hq-1',
              hasRecitation: true,
              existingSession: TeacherSession(
                id: 'sess-1',
                halaqahId: 'hq-1',
                date: '2026-12-30',
                startTime: '07:30',
                endTime: '08:15',
              ),
            ),
          ),
        ),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('07:30'), findsOneWidget);
    expect(find.text('08:15'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('session-start-time')),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    Navigator.of(tester.element(find.byType(TimePickerDialog))).pop();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ملاحظة جديدة');
    await tester.pump();
    await tester.tap(find.text(AppStrings.teacherSaveEdits));
    await pumpFrames(tester);

    expect(repo.updatedSession, isNotNull);
    expect(repo.updatedSession!.startTime, '07:30:00');
    expect(repo.updatedSession!.endTime, '08:15:00');
    await cubit.close();
  });

  testWidgets('session form blocks end time before start time (D5)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await TestServices().register();
    final repo = RecordingTeacherRepository();
    final cubit = TeacherSessionsCubit(repository: repo, halaqahId: 'hq-1');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: BlocProvider.value(
            value: cubit,
            child: const TeacherSessionFormScreen(
              halaqahId: 'hq-1',
              hasRecitation: true,
              existingSession: TeacherSession(
                id: 'sess-1',
                halaqahId: 'hq-1',
                date: '2026-12-30',
                startTime: '12:00',
                endTime: '10:00',
              ),
            ),
          ),
        ),
      ),
    );
    await pumpFrames(tester);

    expect(find.text(AppStrings.teacherInvalidTimeRange), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ملاحظة');
    await tester.pump();
    await tester.tap(find.text(AppStrings.teacherSaveEdits));
    await pumpFrames(tester);

    expect(repo.updatedSession, isNull);
    await cubit.close();
  });

  testWidgets('teacher announcements show error and retry recovers (D7)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await TestServices().register();
    final repo = RecordingTeacherRepository()..failAnnouncements = true;
    getIt.registerLazySingleton<TeacherRepository>(() => repo);

    await tester.pumpWidget(
      appWithProviders(home: const TeacherAnnouncementsScreen()),
    );
    await pumpFrames(tester);

    expect(find.byType(AppErrorState), findsOneWidget);
    expect(find.text('تعذر تحميل الإعلانات'), findsOneWidget);

    repo.failAnnouncements = false;
    await tester.tap(find.text(AppStrings.retry));
    await pumpFrames(tester);

    expect(find.byType(AppErrorState), findsNothing);
    expect(find.text('بدء التسجيل في مسابقة حفظ سورة البقرة'), findsOneWidget);
  });

  testWidgets('teacher notifications show error and retry recovers (D7)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await TestServices().register();
    final repo = RecordingTeacherRepository()..failNotifications = true;
    getIt.registerLazySingleton<TeacherRepository>(() => repo);

    await tester.pumpWidget(
      appWithProviders(home: const TeacherNotificationsScreen()),
    );
    await pumpFrames(tester);

    expect(find.byType(AppErrorState), findsOneWidget);
    expect(find.text('تعذر تحميل الإشعارات'), findsOneWidget);

    repo.failNotifications = false;
    await tester.tap(find.text(AppStrings.retry));
    await pumpFrames(tester);

    expect(find.byType(AppErrorState), findsNothing);
    expect(find.text('إعلان جديد'), findsOneWidget);
  });
}
