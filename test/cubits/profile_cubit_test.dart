import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/profile/profile_cubit.dart';
import 'package:my_masjid/cubits/profile/profile_state.dart';
import 'package:my_masjid/models/parent_model.dart';
import 'package:my_masjid/models/student_model.dart';

import '../support/fakes.dart';

const studentA = StudentModel(id: 's1', firstName: 'أحمد', lastName: 'محمد');
const studentB = StudentModel(id: 's2', firstName: 'سارة', lastName: 'محمد');
const parent = ParentModel(
  name: 'والد أحمد',
  email: 'parent@example.com',
  dateOfJoin: '',
);

void main() {
  group('ProfileCubit.loadProfile', () {
    test('loads the parent and defaults to the first child', () async {
      final repository = FakeStudentRepository(
        parent: parent,
        students: const [studentA, studentB],
      );
      final cubit = ProfileCubit(studentRepository: repository);
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state.status, ProfileStatus.success);
      expect(cubit.state.parent.name, 'والد أحمد');
      expect(cubit.state.children.length, 2);
      expect(cubit.state.selectedChild?.id, 's1');
    });

    test('honours the persisted selected child id', () async {
      final storage = await createStorageService(
        values: <String, Object>{'selected_child_id': 's2'},
      );
      final repository = FakeStudentRepository(
        parent: parent,
        students: const [studentA, studentB],
      );
      final cubit = ProfileCubit(
        studentRepository: repository,
        storageService: storage,
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state.selectedChild?.id, 's2');
    });

    test(
      'falls back to the first child when the stored id is unknown',
      () async {
        final storage = await createStorageService(
          values: <String, Object>{'selected_child_id': 'missing'},
        );
        final cubit = ProfileCubit(
          studentRepository: FakeStudentRepository(
            students: const [studentA, studentB],
          ),
          storageService: storage,
        );
        addTearDown(cubit.close);
        await pumpEventQueue();

        expect(cubit.state.selectedChild?.id, 's1');
      },
    );

    test('maps failures', () async {
      final repository = FakeStudentRepository(profileError: appError('فشل'));
      final cubit = ProfileCubit(studentRepository: repository);
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state.status, ProfileStatus.failure);
      expect(cubit.state.failure?.message, 'فشل');
    });
  });

  group('ProfileCubit.switchChild', () {
    test('persists the child in storage and the auth service', () async {
      final storage = await createStorageService();
      final authService = FakeAuthService();
      final cubit = ProfileCubit(
        studentRepository: FakeStudentRepository(
          parent: parent,
          students: const [studentA, studentB],
        ),
        storageService: storage,
        authService: authService,
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.switchChild(studentB);

      expect(cubit.state.status, ProfileStatus.childChanged);
      expect(cubit.state.selectedChild?.id, 's2');
      expect(storage.selectedChildId, 's2');
      expect(authService.studentId, 's2');
      expect(authService.studentName, 'سارة محمد');
    });
  });

  group('ProfileCubit.logout', () {
    test('clears storage and the auth session', () async {
      final storage = await createStorageService(
        values: <String, Object>{
          'is_logged_in': true,
          'selected_child_id': 's1',
        },
      );
      final authService = FakeAuthService(
        token: 'token',
        studentId: 's1',
        studentName: 'أحمد',
      );
      final cubit = ProfileCubit(
        studentRepository: FakeStudentRepository(parent: parent),
        storageService: storage,
        authService: authService,
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.logout();

      expect(cubit.state.status, ProfileStatus.loggedOut);
      expect(storage.isLoggedIn, isFalse);
      expect(storage.selectedChildId, isNull);
      expect(authService.token, isNull);
      expect(authService.studentId, isNull);
      expect(authService.studentName, isNull);
    });

    test('clears cached storage when a repository performs logout (D8)',
        () async {
      final storage = await createStorageService(
        values: <String, Object>{
          'is_logged_in': true,
          'selected_child_id': 's1',
          'cached_parent_name': 'والد أحمد',
          'cached_student_name': 'أحمد',
        },
      );
      final authService = FakeAuthService(
        token: 'token',
        studentId: 's1',
        studentName: 'أحمد',
      );
      final repository = FakeAuthRepository();
      final cubit = ProfileCubit(
        studentRepository: FakeStudentRepository(parent: parent),
        storageService: storage,
        authService: authService,
        authRepository: repository,
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.logout();

      expect(repository.didLogout, isTrue);
      expect(cubit.state.status, ProfileStatus.loggedOut);
      expect(storage.isLoggedIn, isFalse);
      expect(storage.selectedChildId, isNull);
      expect(storage.cachedParentName, isNull);
      expect(storage.cachedStudentName, isNull);
    });
  });
}
