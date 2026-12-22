import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/models/admin/admin_session.dart';
import 'package:my_masjid/models/admin/admin_student_note.dart';
import 'package:my_masjid/views/admin/halaqat/admin_student_notes_screen.dart';

import '../support/fakes.dart';

const _olderSession = AdminSession(
  id: 'old',
  date: '2026-09-15',
  startTime: '08:00',
);

const _newestSession = AdminSession(
  id: 'new',
  date: '2026-09-23',
  startTime: '08:00',
);

Widget _screen({String? circleId, String? sessionId}) {
  return AdminStudentNotesScreen(
    studentId: 's1',
    studentName: 'أحمد',
    circleId: circleId,
    sessionId: sessionId,
  );
}

void main() {
  tearDown(() => getIt.reset());

  testWidgets('resolves the latest circle session before fetching notes', (
    tester,
  ) async {
    final sessions = FakeAdminSessionsRepository(
      sessions: const [_olderSession, _newestSession],
      notes: const [
        AdminStudentNote(
          id: 'n1',
          teacherName: 'أ. حسن',
          date: '2026-09-23',
          content: 'ملاحظة من الجلسة الأخيرة',
        ),
      ],
    );
    await TestServices(adminSessionsRepository: sessions).register();

    await tester.pumpWidget(appWithProviders(home: _screen(circleId: 'h1')));
    await tester.pumpAndSettle();

    expect(sessions.lastCircleId, 'h1');
    expect(sessions.lastNoteSessionId, 'new');
    expect(find.text('ملاحظة من الجلسة الأخيرة'), findsOneWidget);
    expect(
      find.text('${AppStrings.adminNoteAuthorLabel} أ. حسن'),
      findsOneWidget,
    );
  });

  testWidgets('an explicit session id skips session resolution', (
    tester,
  ) async {
    final sessions = FakeAdminSessionsRepository();
    await TestServices(adminSessionsRepository: sessions).register();

    await tester.pumpWidget(
      appWithProviders(
        home: _screen(circleId: 'h1', sessionId: 'chosen'),
      ),
    );
    await tester.pumpAndSettle();

    expect(sessions.lastCircleId, isNull);
    expect(sessions.lastNoteSessionId, 'chosen');
  });

  testWidgets('saving a note uses the resolved session id', (tester) async {
    final sessions = FakeAdminSessionsRepository(
      sessions: const [_olderSession, _newestSession],
    );
    await TestServices(adminSessionsRepository: sessions).register();

    await tester.pumpWidget(appWithProviders(home: _screen(circleId: 'h1')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ملاحظة جديدة');
    await tester.tap(find.text(AppStrings.adminSaveNote));
    await tester.pumpAndSettle();

    expect(sessions.lastAddedNoteSessionId, 'new');
    expect(sessions.lastAddedNoteContent, 'ملاحظة جديدة');
  });

  testWidgets('no session shows the existing empty state', (tester) async {
    final sessions = FakeAdminSessionsRepository(sessions: const []);
    await TestServices(adminSessionsRepository: sessions).register();

    await tester.pumpWidget(appWithProviders(home: _screen(circleId: 'h1')));
    await tester.pumpAndSettle();

    expect(sessions.lastNoteSessionId, isNull);
    expect(find.text(AppStrings.adminNoNotes), findsOneWidget);
  });
}
