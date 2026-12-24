import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/data/repositories/teacher/teacher_repository.dart';
import 'package:my_masjid/models/admin/admin_teacher.dart';
import 'package:my_masjid/models/recitation_model.dart';
import 'package:my_masjid/models/teacher_note.dart';
import 'package:my_masjid/models/user_summary.dart';
import 'package:my_masjid/views/admin/teachers/edit_teacher_screen.dart';
import 'package:my_masjid/views/admin/teachers/widgets/admin_teacher_card.dart';
import 'package:my_masjid/views/notes/widgets/note_card.dart';
import 'package:my_masjid/views/recitation/widgets/recitation_record_card.dart';
import 'package:my_masjid/views/shared/widgets/app_date_badge.dart';
import 'package:my_masjid/views/teacher/sessions/teacher_session_recitation_screen.dart';

import '../support/fakes.dart';

const detailsTeacher = UserSummary(
  id: '4',
  name: 'أ. سالم',
  email: 'salem@example.com',
  circles: <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 12,
      'name': 'حلقة جزء عم',
      'courseName': 'دورة القرآن الكريم',
      'courseType': 'دورة قرآن',
      'scheduleTime': 'السبت 5:00 م',
    },
  ],
  availableCircles: <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 12,
      'name': 'حلقة جزء عم',
      'courseName': 'دورة القرآن الكريم',
      'courseType': 'دورة قرآن',
    },
    <String, dynamic>{
      'id': 13,
      'name': 'حلقة جزء يس',
      'courseName': 'دورة القرآن الكريم',
      'courseType': 'دورة قرآن',
    },
    <String, dynamic>{
      'id': 14,
      'name': 'حلقة التجويد',
      'courseName': 'دورة التجويد',
      'courseType': 'دورة قرآن',
    },
    <String, dynamic>{
      'id': 20,
      'name': 'حلقة العلوم',
      'courseName': 'دورة العلوم',
      'courseType': 'دورة علمية',
    },
  ],
);

void main() {
  tearDown(() => getIt.reset());

  test('AdminTeacher summarizes assigned courses and circles', () {
    final teacher = AdminTeacher.fromUser(detailsTeacher);
    expect(teacher.assignedCourseNames, ['دورة القرآن الكريم']);
    expect(teacher.circleLabels, ['حلقة جزء عم — دورة القرآن الكريم']);
    expect(teacher.assignmentSummary, 'حلقة جزء عم — دورة القرآن الكريم');
  });

  testWidgets('AdminTeacherCard shows assigned course/circle info', (tester) async {
    usePhoneSurface(tester);
    final teacher = AdminTeacher.fromUser(detailsTeacher);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(home: AdminTeacherCard(teacher: teacher)),
      ),
    );

    expect(
      find.textContaining('حلقة جزء عم — دورة القرآن الكريم'),
      findsOneWidget,
    );
  });

  testWidgets('AdminEditTeacherScreen keeps assigned circles and picks from details options',
      (tester) async {
    usePhoneSurface(tester);
    final writeRepo = FakeAdminWriteRepository();
    final courseRepo = FakeAdminCoursesRepository();
    await TestServices(
      usersRepository: FakeUsersRepository(adminTeachers: [detailsTeacher]),
      adminWriteRepository: writeRepo,
      adminCoursesRepository: courseRepo,
    ).register();

    await tester.pumpWidget(
      appWithProviders(
        home: AdminEditTeacherScreen(teacher: AdminTeacher.fromUser(detailsTeacher)),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('حلقة جزء عم — دورة القرآن الكريم'), findsWidgets);

    // Course filter appears in the picker when multiple courses exist.
    await tester.tap(find.text(AppStrings.adminAddAnotherQuranCircle));
    await pumpFrames(tester);
    expect(find.text('${AppStrings.adminCourseFilterLabel}:'), findsOneWidget);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
    expect(find.text('حلقة التجويد — دورة التجويد'), findsOneWidget);

    // Filter to the Quran course, then add its second circle.
    await tester.tap(find.byType(DropdownButton<String>));
    await pumpFrames(tester);
    await tester.tap(find.text('دورة القرآن الكريم').last);
    await pumpFrames(tester);
    expect(find.byType(CheckboxListTile), findsNWidgets(2));
    await tester.tap(find.byType(CheckboxListTile).last);
    await pumpFrames(tester);
    await tester.tap(find.text(AppStrings.confirm));
    await pumpFrames(tester);

    await tester.ensureVisible(find.text(AppStrings.adminSaveEdits));
    await pumpFrames(tester);
    await tester.tap(find.text(AppStrings.adminSaveEdits));
    await pumpFrames(tester);

    expect(writeRepo.calls, contains('updateTeacher:4'));
    expect(writeRepo.lastTeacherCircleIds, unorderedEquals([12, 13]));
    // availableCircles from teacher details avoids the courses -> circles N+1.
    expect(courseRepo.calls, 0);
  });

  testWidgets('RecitationRecordCard places the date badge below the card content',
      (tester) async {
    usePhoneSurface(tester);
    const record = RecitationRecord(
      surahName: 'البقرة',
      fromAyah: 1,
      toAyah: 5,
      grade: 9,
      sessionDate: '2026-09-04',
      notes: 'تسميع جيد مع مراجعة مخارج الحروف',
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(home: RecitationRecordCard(record: record)),
      ),
    );

    final noteBottom = tester.getBottomLeft(
      find.text(record.teacherNote!),
    ).dy;
    final badgeTop = tester.getTopLeft(find.byType(AppDateBadge)).dy;
    expect(badgeTop, greaterThan(noteBottom));
  });

  testWidgets('NoteCard clamps long note content', (tester) async {
    usePhoneSurface(tester);
    const longContent =
        'ملاحظة طويلة جداً من الأستاذ حول التسميع والحفظ اليومي وتكرار الآيات مع مراعاة مخارج الحروف والتجويد';
    final note = TeacherNote(
      teacherName: 'أ. سالم',
      date: '2026-09-04',
      content: longContent,
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(home: NoteCard(note: note)),
      ),
    );

    final text = tester.widget<Text>(find.text(longContent));
    expect(text.maxLines, 3);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('Ayah number field steps up and down quickly', (tester) async {
    usePhoneSurface(tester);
    await TestServices().register();
    getIt.registerSingleton<TeacherRepository>(MockTeacherRepository());

    await tester.pumpWidget(
      appWithProviders(
        home: const TeacherSessionRecitationScreen(
          sessionId: 'session-1',
          circleId: 'circle-1',
        ),
      ),
    );
    await pumpFrames(tester);

    final increase = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.button == true &&
          widget.properties.label ==
              '${AppStrings.stepIncreaseLabel} ${AppStrings.adminFromAyah}',
    );
    final decrease = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.button == true &&
          widget.properties.label ==
              '${AppStrings.stepDecreaseLabel} ${AppStrings.adminFromAyah}',
    );
    expect(increase, findsAtLeastNWidgets(1));
    expect(decrease, findsAtLeastNWidgets(1));

    await tester.tap(increase.first);
    await pumpFrames(tester);
    expect(find.text('2'), findsWidgets);

    await tester.tap(decrease.first);
    await pumpFrames(tester);
    expect(find.text('1'), findsWidgets);
  });
}
