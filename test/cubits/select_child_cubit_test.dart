import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/select_child/select_child_cubit.dart';
import 'package:my_masjid/cubits/select_child/select_child_state.dart';
import 'package:my_masjid/models/student_model.dart';

import '../support/fakes.dart';

const studentA = StudentModel(id: 's1', firstName: 'أحمد', lastName: 'محمد');
const studentB = StudentModel(id: 's2', firstName: 'سارة', lastName: 'محمد');

void main() {
  group('SelectChildCubit.loadChildren', () {
    test('auto-loads and stores the children on success', () async {
      final repository = FakeStudentRepository(
        students: const [studentA, studentB],
      );
      final cubit = SelectChildCubit(studentRepository: repository);
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state.status, SelectChildStatus.success);
      expect(cubit.state.children.length, 2);
      expect(repository.studentsCalls, 1);
    });

    test('maps AppExceptions to a failure', () async {
      final repository = FakeStudentRepository(
        studentsError: appError('تعذّر'),
      );
      final cubit = SelectChildCubit(studentRepository: repository);
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state.status, SelectChildStatus.failure);
      expect(cubit.state.failure?.message, 'تعذّر');
    });

    test('uses the generic message for unexpected errors', () async {
      final repository = FakeStudentRepository(
        studentsError: Exception('boom'),
      );
      final cubit = SelectChildCubit(studentRepository: repository);
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state.status, SelectChildStatus.failure);
      expect(cubit.state.failure?.message, isNotEmpty);
    });
  });

  group('SelectChildCubit.selectChild', () {
    test('persists the child and emits selected', () async {
      final storage = await createStorageService();
      final authService = FakeAuthService();
      final cubit = SelectChildCubit(
        studentRepository: FakeStudentRepository(
          students: const [studentA, studentB],
        ),
        storageService: storage,
        authService: authService,
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.selectChild(studentB);

      expect(cubit.state.status, SelectChildStatus.selected);
      expect(cubit.state.selectedChild?.id, 's2');
      expect(storage.selectedChildId, 's2');
      expect(authService.studentId, 's2');
      expect(authService.studentName, 'سارة محمد');
    });
  });
}
