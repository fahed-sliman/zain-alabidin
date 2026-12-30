import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/data/repositories/teacher/teacher_repository.dart';
import 'package:my_masjid/models/admin/admin_student.dart';
import 'package:my_masjid/models/teacher/teacher_recitation_record.dart';
import 'package:my_masjid/models/user_summary.dart';
import 'package:my_masjid/views/admin/students/edit_student_screen.dart';
import 'package:my_masjid/views/shared/widgets/app_button.dart';
import 'package:my_masjid/views/teacher/sessions/teacher_session_recitation_screen.dart';

import '../support/fakes.dart';

class RoundTripTeacherRepository extends MockTeacherRepository {
  RoundTripTeacherRepository(Iterable<TeacherRecitationRecord> records)
    : _byStudent = {for (final record in records) record.studentId: record};

  final Map<String, TeacherRecitationRecord> _byStudent;
  final List<TeacherRecitationRecord> saved = <TeacherRecitationRecord>[];
  final List<String> deletedIds = <String>[];
  int _nextId = 1;

  @override
  Future<List<TeacherRecitationRecord>> fetchSessionRecitation({
    required String circleId,
    required String sessionId,
  }) async {
    return _byStudent.values.toList();
  }

  @override
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<TeacherRecitationRecord> records,
  }) async {
    for (final record in records) {
      saved.add(record);
      final id = record.recitationId.trim().isEmpty
          ? 'rec-new-${_nextId++}'
          : record.recitationId;
      _byStudent[record.studentId] = record.copyWith(recitationId: id);
    }
  }

  @override
  Future<void> deleteRecitation(String recitationId) async {
    deletedIds.add(recitationId);
    _byStudent.removeWhere((_, record) => record.recitationId == recitationId);
  }
}

void main() {
  tearDown(() => getIt.reset());

  testWidgets(
    'edit student blocks saving when details fail and omits untouched circle lists after retry',
    (tester) async {
      usePhoneSurface(tester);
      final users = FakeUsersRepository(error: appError('تعذر تحميل بيانات الطالب'));
      final write = FakeAdminWriteRepository();
      await TestServices(
        usersRepository: users,
        adminWriteRepository: write,
      ).register();

      const student = AdminStudent(
        id: 's1',
        name: 'أحمد',
        circles: [
          {'id': 1, 'name': 'حلقة الفجر', 'type': 'دورة قرآن'},
        ],
      );
      await tester.pumpWidget(
        appWithProviders(home: const AdminEditStudentScreen(student: student)),
      );
      await pumpFrames(tester);

      expect(find.textContaining('تعذر تحميل بيانات الطالب'), findsOneWidget);
      expect(find.widgetWithText(AppButton, AppStrings.adminActionSave), findsNothing);
      expect(write.studentUpdateCalled, isFalse);

      users.error = null;
      users.adminStudents = const [
        UserSummary(
          id: 's1',
          firstName: 'أحمد',
          lastName: 'حسن',
          email: 'parent@example.com',
          circles: [
            {'id': 1, 'name': 'حلقة الفجر', 'type': 'دورة قرآن'},
          ],
        ),
      ];
      await tester.tap(find.text(AppStrings.retry));
      await pumpFrames(tester);

      await tester.enterText(find.byType(TextField).first, 'أحمد المحدث');
      await pumpFrames(tester);
      final save = tester.widget<AppButton>(
        find.widgetWithText(AppButton, AppStrings.adminActionSave),
      );
      save.onPressed!();
      await pumpFrames(tester);

      expect(write.studentUpdateCalled, isTrue);
      expect(write.lastStudentId, 's1');
      expect(write.lastStudentFirstName, 'أحمد');
      expect(write.lastStudentLastName, 'المحدث');
      expect(write.lastQuranCircleIds, isNull);
      expect(write.lastScientificCircleIds, isNull);
    },
  );

  testWidgets(
    'teacher recitation round-trip keeps range/grade/notes and never saves un-recited students',
    (tester) async {
      usePhoneSurface(tester);
      await TestServices().register();
      final repo = RoundTripTeacherRepository(const [
        TeacherRecitationRecord(
          recitationId: 'rec-1',
          studentId: 's1',
          studentName: 'أحمد',
          recited: true,
          surahId: 2,
          fromAyah: 3,
          toAyah: 5,
          grade: 88,
          requiredSurahId: 3,
          homeworkFromAyah: 1,
          homeworkToAyah: 2,
          homeworkSurah: 'آل عمران',
          notes: 'ملاحظة',
        ),
        TeacherRecitationRecord(
          studentId: 's2',
          studentName: 'سعيد',
          recited: false,
        ),
      ]);
      getIt.registerSingleton<TeacherRepository>(repo);

      await tester.pumpWidget(
        appWithProviders(
          home: const TeacherSessionRecitationScreen(
            circleId: 'circle-1',
            sessionId: 'session-1',
          ),
        ),
      );
      await pumpFrames(tester);

      Future<void> tapSave() async {
        final button = find.ancestor(
          of: find.text(AppStrings.teacherSaveRecitation),
          matching: find.byWidgetPredicate(
            (widget) => widget is ButtonStyleButton && widget.onPressed != null,
          ),
        );
        tester.widget<ButtonStyleButton>(button).onPressed!();
        await pumpFrames(tester);
      }

      await tapSave();
      expect(repo.saved, hasLength(1));
      expect(repo.saved.single.studentId, 's1');
      expect(repo.saved.single.surahId, 2);
      expect(repo.saved.single.fromAyah, 3);
      expect(repo.saved.single.toAyah, 5);
      expect(repo.saved.single.grade, 88);
      expect(repo.saved.single.requiredSurahId, 3);
      expect(repo.saved.single.homeworkFromAyah, 1);
      expect(repo.saved.single.homeworkToAyah, 2);
      expect(repo.saved.single.notes, 'ملاحظة');
      expect(repo.saved.single.recitationId, 'rec-1');

      // Reopen the same session: loaded values must be unchanged, and saving
      // again must not drift or create a phantom record for student s2.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        appWithProviders(
          home: const TeacherSessionRecitationScreen(
            circleId: 'circle-1',
            sessionId: 'session-1',
          ),
        ),
      );
      await pumpFrames(tester);
      await tapSave();

      expect(repo.saved, hasLength(2));
      expect(repo.saved.last, repo.saved.first);
      expect(repo.saved.any((record) => record.studentId == 's2'), isFalse);
    },
  );

  testWidgets(
    'un-ticking an existing recited student deletes the recitation on save',
    (tester) async {
      usePhoneSurface(tester);
      await TestServices().register();
      final repo = RoundTripTeacherRepository(const [
        TeacherRecitationRecord(
          recitationId: 'rec-1',
          studentId: 's1',
          studentName: 'أحمد',
          recited: true,
        ),
      ]);
      getIt.registerSingleton<TeacherRepository>(repo);

      await tester.pumpWidget(
        appWithProviders(
          home: const TeacherSessionRecitationScreen(
            circleId: 'circle-1',
            sessionId: 'session-1',
          ),
        ),
      );
      await pumpFrames(tester);

      await tester.tap(find.byType(Switch).first);
      await pumpFrames(tester);

      final button = find.ancestor(
        of: find.text(AppStrings.teacherSaveRecitation),
        matching: find.byWidgetPredicate(
          (widget) => widget is ButtonStyleButton && widget.onPressed != null,
        ),
      );
      tester.widget<ButtonStyleButton>(button).onPressed!();
      await pumpFrames(tester);

      expect(repo.deletedIds, ['rec-1']);
      expect(repo.saved, isEmpty);
    },
  );
}
