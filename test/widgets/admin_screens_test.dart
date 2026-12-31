import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/core/utils/surah_names.dart';
import 'package:my_masjid/cubits/admin/admin_list_cubit.dart';
import 'package:my_masjid/models/admin/admin_announcement.dart';
import 'package:my_masjid/models/admin/admin_halaqah.dart';
import 'package:my_masjid/models/admin/admin_session.dart';
import 'package:my_masjid/models/admin/admin_session_attendance.dart';
import 'package:my_masjid/models/admin/admin_session_recitation.dart';
import 'package:my_masjid/models/admin/admin_supervisor.dart';
import 'package:my_masjid/models/admin/admin_teacher.dart';
import 'package:my_masjid/models/user_summary.dart';
import 'package:my_masjid/views/admin/announcements/announcements_screen.dart';
import 'package:my_masjid/views/admin/halaqat/admin_session_attendance_screen.dart';
import 'package:my_masjid/views/admin/halaqat/admin_session_recitation_screen.dart';
import 'package:my_masjid/views/admin/halaqat/admin_sessions_screen.dart';
import 'package:my_masjid/views/admin/supervisors/edit_supervisor_screen.dart';
import 'package:my_masjid/views/admin/supervisors/supervisors_screen.dart';
import 'package:my_masjid/views/admin/teachers/teacher_details_screen.dart';
import 'package:my_masjid/views/admin/teachers/teachers_screen.dart';

import '../support/fakes.dart';

void main() {
  setUp(() async {
    await TestServices().register();
  });

  tearDown(() => getIt.reset());

  group('AdminSupervisorsScreen', () {
    testWidgets('renders top add supervisor card and supervisor list', (
      tester,
    ) async {
      usePhoneSurface(tester);

      const supervisor = AdminSupervisor(
        id: 'sup1',
        name: 'عبد الله المحمود',
        email: 'abdullah@masjid.com',
      );

      final fakeRepo = FakeAdminSupervisorsRepository(
        supervisors: const [supervisor],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AdminListCubit<AdminSupervisor>>(
            create: (_) => AdminListCubit<AdminSupervisor>(
              fetch: fakeRepo.fetchSupervisors,
              matches: (s, q) => s.name.contains(q) || s.email.contains(q),
            ),
            child: const Directionality(
              textDirection: TextDirection.rtl,
              child: AdminSupervisorsScreen(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('إضافة مشرف'), findsNWidgets(2)); // Card title & button
      expect(find.text('جميع المشرفين'), findsOneWidget);
      expect(find.text('عبد الله المحمود'), findsOneWidget);
      expect(find.text('abdullah@masjid.com'), findsOneWidget);
    });
  });

  group('AdminEditSupervisorScreen', () {
    testWidgets('renders name and email fields only', (tester) async {
      usePhoneSurface(tester);

      const supervisor = AdminSupervisor(
        id: 'sup1',
        name: 'عبد الله المحمود',
        email: 'abdullah@masjid.com',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: AdminEditSupervisorScreen(supervisor: supervisor),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('عبد الله المحمود'), findsOneWidget);
      expect(find.text('abdullah@masjid.com'), findsOneWidget);
      // Verify phone and role fields are not present
      expect(find.text('رقم الهاتف'), findsNothing);
      expect(find.text('الدور'), findsNothing);
    });
  });

  group('AdminTeachersScreen & TeacherDetailsScreen', () {
    testWidgets('renders teachers screen with add card and teacher details', (
      tester,
    ) async {
      usePhoneSurface(tester);

      const teacher = AdminTeacher(
        id: 't1',
        name: 'الشيخ سعيد',
        specialty: 'تجويد وقراءات',
        email: 'saeed@masjid.com',
      );

      final fakeRepo = FakeAdminTeachersRepository(teachers: const [teacher]);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AdminListCubit<AdminTeacher>>(
            create: (_) => AdminListCubit<AdminTeacher>(
              fetch: fakeRepo.fetchTeachers,
              matches: (t, q) => t.name.contains(q) || t.specialty.contains(q),
            ),
            child: const Directionality(
              textDirection: TextDirection.rtl,
              child: AdminTeachersScreen(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('إضافة أستاذ'), findsOneWidget); // Card title
      expect(find.text('حفظ'), findsOneWidget);
      expect(find.text('جميع الأساتذة'), findsOneWidget);
      expect(find.text('الشيخ سعيد'), findsOneWidget);
      expect(find.text('عرض'), findsOneWidget);
      expect(find.text('تعديل'), findsOneWidget);
    });

    testWidgets('renders teacher details screen', (tester) async {
      usePhoneSurface(tester);
      await getIt.reset();
      await TestServices(
        usersRepository: FakeUsersRepository(
          adminTeachers: const [
            UserSummary(
              id: 't1',
              name: 'الشيخ سعيد',
              email: 'saeed@masjid.com',
              phone: '0509988776',
              dateOfJoin: '2026-09-02',
            ),
          ],
        ),
      ).register();

      const teacher = AdminTeacher(
        id: 't1',
        name: 'الشيخ سعيد',
        specialty: 'تجويد وقراءات',
        email: 'saeed@masjid.com',
        phone: '0509988776',
      );

      await tester.pumpWidget(
        appWithProviders(
          home: const AdminTeacherDetailsScreen(teacher: teacher),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('الشيخ سعيد'), findsWidgets);
      expect(find.text('saeed@masjid.com'), findsOneWidget);
      expect(find.text('معلومات الحساب'), findsOneWidget);
      expect(find.text('تاريخ التسجيل'), findsOneWidget);
      expect(find.text('الحلقات المسندة'), findsOneWidget);
    });
  });

  group('AdminAnnouncementsScreen', () {
    testWidgets('renders announcements list with circular FAB', (tester) async {
      usePhoneSurface(tester);

      final fakeRepo = FakeAdminAnnouncementsRepository(
        announcements: const [
          AdminAnnouncement(
            id: 'a1',
            title: 'افتتاح دورة الصيف للقرآن الكريم',
            content: 'يسر إدارة المسجد أن تعلن عن فتح باب التسجيل',
            category: 'all',
            isPinned: true,
            date: '10/9/2026',
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AdminListCubit<AdminAnnouncement>>(
            create: (_) => AdminListCubit<AdminAnnouncement>(
              fetch: fakeRepo.fetchAnnouncements,
              matches: (a, q) => a.title.contains(q),
            ),
            child: const Directionality(
              textDirection: TextDirection.rtl,
              child: AdminAnnouncementsScreen(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('افتتاح دورة الصيف للقرآن الكريم'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      // Admin reuses the same announcement card as parent/teacher.
      expect(
        find.text('يسر إدارة المسجد أن تعلن عن فتح باب التسجيل'),
        findsOneWidget,
      );
    });
  });

  group('AdminSessionsScreen', () {
    testWidgets('lists sessions without create or edit controls', (
      tester,
    ) async {
      usePhoneSurface(tester);
      final sessions = FakeAdminSessionsRepository(
        sessions: const [
          AdminSession(
            id: 'sess1',
            date: '20/12/2026',
            startTime: '08:00',
            endTime: '09:30',
            notes: 'ملاحظة الجلسة',
          ),
        ],
      );
      await TestServices(adminSessionsRepository: sessions).register();

      const halaqah = AdminHalaqah(id: 'c1', name: 'حلقة الفجر');

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: AdminSessionsScreen(halaqah: halaqah),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
      expect(find.textContaining('08:00'), findsOneWidget);
      expect(find.textContaining('09:30'), findsOneWidget);
      expect(find.text('ملاحظة الجلسة'), findsOneWidget);
      expect(find.text(AppStrings.adminSessionRecitation), findsOneWidget);
      expect(find.text(AppStrings.adminSessionAttendance), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Admin session read-only screens', () {
    testWidgets('attendance has no save or status toggles', (tester) async {
      usePhoneSurface(tester);
      await TestServices(
        adminSessionsRepository: FakeAdminSessionsRepository(
          attendance: const [
            AdminSessionAttendanceRecord(
              studentId: 's1',
              studentName: 'أحمد',
              isPresent: true,
            ),
          ],
        ),
      ).register();

      await tester.pumpWidget(
        MaterialApp(
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: AdminSessionAttendanceScreen(sessionId: 'sess1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('أحمد'), findsOneWidget);
      expect(find.text(AppStrings.present), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text(AppStrings.adminActionSave), findsNothing);

      await tester.tap(find.text(AppStrings.present));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.absent), findsNothing);
    });

    testWidgets('recitation uses read-only teacher-style cards', (
      tester,
    ) async {
      usePhoneSurface(tester);
      await TestServices(
        adminSessionsRepository: FakeAdminSessionsRepository(
          attendance: const [
            AdminSessionAttendanceRecord(studentId: 's1', studentName: 'أحمد'),
          ],
          recitation: const [
            AdminSessionRecitationRecord(
              studentId: 's1',
              studentName: 'أحمد',
              surahId: 1,
              fromAyah: 1,
              toAyah: 7,
              grade: 90,
              requiredSurahId: 2,
              homeworkFromAyah: 1,
              homeworkToAyah: 5,
              homeworkSurah: 'البقرة',
              notes: 'أداء جيد',
            ),
          ],
        ),
      ).register();

      await tester.pumpWidget(
        MaterialApp(
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: AdminSessionRecitationScreen(
              sessionId: 'sess1',
              circleId: 'c1',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('أحمد'), findsOneWidget);
      expect(find.text(SurahNames.arabic.first), findsWidgets);
      expect(find.text('البقرة'), findsOneWidget);
      expect(find.text('أداء جيد'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(DropdownButton), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text(AppStrings.adminActionSave), findsNothing);
    });
  });
}
