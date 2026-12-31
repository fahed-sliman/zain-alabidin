import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/core/theme/theme_bloc/theme_bloc.dart';
import 'package:my_masjid/cubits/teacher/teacher_home_cubit.dart';
import 'package:my_masjid/cubits/teacher/teacher_navigation_cubit.dart';
import 'package:my_masjid/cubits/teacher/teacher_profile_cubit.dart';
import 'package:my_masjid/data/repositories/teacher/teacher_repository.dart';
import 'package:my_masjid/models/teacher/teacher_recitation_record.dart';
import 'package:my_masjid/views/teacher/main_wrapper/teacher_main_wrapper_screen.dart';

import '../support/fakes.dart';

class RecordingTeacherRepository extends MockTeacherRepository {
  List<TeacherRecitationRecord>? savedRecitation;

  @override
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<TeacherRecitationRecord> records,
  }) async {
    savedRecitation = List<TeacherRecitationRecord>.from(records);
    await super.saveSessionRecitation(
      circleId: circleId,
      sessionId: sessionId,
      records: records,
    );
  }
}

void main() {
  group('Teacher App UI flow', () {
    testWidgets(
      'navigates through home tabs, halaqah manage, sessions, attendance, recitation, notes, announcements, profile, and notifications',
      (tester) async {
        usePhoneSurface(tester);
        final services = await TestServices(
          authService: FakeAuthService(token: 'teacher-token', role: 'teacher'),
        ).register();
        final teacherRepository = RecordingTeacherRepository();
        getIt.registerLazySingleton<TeacherRepository>(() => teacherRepository);

        await tester.pumpWidget(
          appWithProviders(
            storage: services.storage,
            home: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => ThemeBloc(storageService: services.storage),
                ),
                BlocProvider(create: (_) => TeacherNavigationCubit()),
                BlocProvider(
                  create: (_) => TeacherHomeCubit(
                    repository: getIt<TeacherRepository>(),
                    storageService: services.storage,
                  )..load(),
                ),
                BlocProvider(
                  create: (_) => TeacherProfileCubit(
                    repository: getIt<TeacherRepository>(),
                    authService: services.authService,
                    storageService: services.storage,
                  )..load(),
                ),
              ],
              child: const TeacherMainWrapperScreen(),
            ),
          ),
        );
        await pumpFrames(tester);

        // Screen 18: Quran Halaqat
        expect(find.text('أ. حسن الحموي'), findsOneWidget);
        expect(find.text('حلقة سيدنا عمر بن الخطاب'), findsOneWidget);

        // Switch to Screen 19: Scientific Halaqat
        await tester.tap(find.text(AppStrings.teacherScientificHalaqat));
        await pumpFrames(tester);
        expect(find.text('الحلقة العامة'), findsOneWidget);

        // Switch back to Quran Halaqat and open Screen 20: Halaqah Manage
        await tester.tap(find.text(AppStrings.teacherQuranHalaqat));
        await pumpFrames(tester);
        await tester.tap(find.text(AppStrings.teacherViewAction).first);
        await pumpFrames(tester);
        expect(find.text(AppStrings.adminHalaqahManage), findsOneWidget);
        expect(find.text('أحمد السعيد'), findsOneWidget);

        // Open Screen 27: Student Notes
        await tester.tap(
          find.byIcon(Icons.edit_note_rounded).first,
          warnIfMissed: false,
        );
        await pumpFrames(tester);
        expect(find.text(AppStrings.adminRecordNote), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'ملاحظة تجريبية');
        await tester.tap(find.text(AppStrings.adminActionSave));
        await pumpFrames(tester);
        expect(find.text('ملاحظة تجريبية'), findsOneWidget);

        // Back to Screen 20 -> Open Screen 21: Sessions
        await tester.tap(
          find.byIcon(Icons.chevron_left_rounded).first,
          warnIfMissed: false,
        );
        await pumpFrames(tester);
        await tester.tap(find.text(AppStrings.adminViewSessions));
        await pumpFrames(tester);
        expect(find.text(AppStrings.adminSessionsTitle), findsOneWidget);
        expect(find.text(AppStrings.adminSessionRecitation), findsWidgets);

        // Open Screen 23: Create Session
        await tester.tap(find.byIcon(Icons.add_rounded));
        await pumpFrames(tester);
        expect(find.text(AppStrings.teacherCreateSession), findsOneWidget);
        await tester.tap(find.text(AppStrings.teacherSaveSession));
        await pumpFrames(tester);
        expect(find.text(AppStrings.adminSessionsTitle), findsOneWidget);

        // Open Screen 25: Attendance
        await tester.tap(find.text(AppStrings.adminSessionAttendance).first);
        await pumpFrames(tester);
        expect(find.text(AppStrings.teacherRecordAttendance), findsOneWidget);
        await tester.tap(find.text(AppStrings.teacherSaveAttendance));
        await pumpFrames(tester);

        // Open Screen 26: Recitation
        await tester.tap(find.text(AppStrings.adminSessionRecitation).first);
        await pumpFrames(tester);
        expect(find.text(AppStrings.teacherRecordRecitation), findsOneWidget);
        // First student is auto-expanded; ensure grade field is visible.
        await pumpFrames(tester);
        expect(find.text(AppStrings.teacherGradeRangeLabel), findsWidgets);

        final gradeField = find.byWidgetPredicate(
          (w) => w is TextField && w.keyboardType == const TextInputType.numberWithOptions(decimal: true),
        );
        await tester.ensureVisible(gradeField.first);
        await tester.enterText(gradeField.first, '8.5');
        await pumpFrames(tester);

        final saveButton = find.ancestor(
          of: find.text(AppStrings.teacherSaveRecitation),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton && w.onPressed != null),
        );
        tester.widget<ButtonStyleButton>(saveButton).onPressed!();
        await pumpFrames(tester);

        expect(teacherRepository.savedRecitation, isNotNull);
        expect(teacherRepository.savedRecitation!.isNotEmpty, isTrue);

        // Switch to Screen 28: Announcements tab
        await tester.tap(find.text(AppStrings.navAnnouncements));
        await pumpFrames(tester);
        expect(find.text('بدء التسجيل في مسابقة حفظ سورة البقرة'), findsOneWidget);

        // Switch to Screen 29: Profile tab
        await tester.tap(find.text(AppStrings.navProfile));
        await pumpFrames(tester);
        expect(find.text(AppStrings.teacherRoleLabel), findsOneWidget);
        expect(find.text('hasan.hamwi@masjid.com'), findsOneWidget);
      },
    );
  });
}
