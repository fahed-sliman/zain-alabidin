import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_strings.dart';
import 'package:my_masjid/cubits/admin/admin_list_cubit.dart';
import 'package:my_masjid/models/admin/admin_halaqah.dart';
import 'package:my_masjid/models/admin/admin_student.dart';
import 'package:my_masjid/models/admin/admin_teacher.dart';
import 'package:my_masjid/views/admin/halaqat/widgets/admin_halaqah_card.dart';
import 'package:my_masjid/views/admin/students/widgets/admin_student_card.dart';
import 'package:my_masjid/views/admin/teachers/teacher_details_screen.dart';
import 'package:my_masjid/views/admin/teachers/teachers_screen.dart';
import 'package:my_masjid/views/admin/teachers/widgets/admin_teacher_card.dart';

import '../support/fakes.dart';

void main() {
  setUp(() async {
    await TestServices().register();
  });

  tearDown(() => getIt.reset());

  testWidgets('rows without ids render but expose no id-based actions', (
    tester,
  ) async {
    usePhoneSurface(tester);

    const teacher = AdminTeacher(id: '', name: 'الشيخ بلا معرف');
    const student = AdminStudent(id: '', name: 'الطالب بلا معرف');
    const halaqah = AdminHalaqah(id: '', name: 'حلقة بلا معرف');

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                AdminTeacherCard(teacher: teacher),
                AdminStudentCard(student: student),
                AdminHalaqahCard(halaqah: halaqah),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text(teacher.name), findsOneWidget);
    expect(find.text(student.name), findsOneWidget);
    expect(find.text(halaqah.name), findsOneWidget);

    // Edit actions are full-width capsules now; the old icon-only edit action
    // must not reappear on these cards.
    expect(find.widgetWithIcon(IconButton, Icons.edit_outlined), findsNothing);

    for (final label in <String>[
      AppStrings.adminActionView,
      AppStrings.adminActionEdit,
    ]) {
      final finder = find.ancestor(
        of: find.text(label),
        matching: find.byType(ElevatedButton),
      );
      expect(finder, findsWidgets, reason: '$label must be present');
      for (final element in finder.evaluate()) {
        final button = element.widget as ElevatedButton;
        expect(button.onPressed, isNull, reason: '$label must be disabled');
      }
    }

    final disabledInkWells = find.byWidgetPredicate(
      (widget) => widget is InkWell && widget.onTap == null,
    );
    expect(disabledInkWells, findsAtLeastNWidgets(3));
  });

  testWidgets('teacher list does not open details for a row without an id', (
    tester,
  ) async {
    usePhoneSurface(tester);

    const noIdTeacher = AdminTeacher(id: '', name: 'الشيخ بلا معرف');
    final fakeRepo = FakeAdminTeachersRepository(
      teachers: const <AdminTeacher>[noIdTeacher],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AdminListCubit<AdminTeacher>>(
          create: (_) => AdminListCubit<AdminTeacher>(
            fetch: fakeRepo.fetchTeachers,
            matches: (teacher, query) => teacher.name.contains(query),
          ),
          child: const Directionality(
            textDirection: TextDirection.rtl,
            child: AdminTeachersScreen(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text(noIdTeacher.name));
    await tester.pumpAndSettle();

    expect(find.byType(AdminTeacherDetailsScreen), findsNothing);
  });
}
