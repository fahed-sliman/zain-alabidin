import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/cubits/teacher/teacher_profile_cubit.dart';
import 'package:my_masjid/data/repositories/teacher/teacher_repository.dart';

import '../support/fakes.dart';

void main() {
  test('logout clears cached teacher storage after repository logout (D8)',
      () async {
    final storage = await createStorageService(
      values: <String, Object>{
        'is_logged_in': true,
        'cached_teacher_name': 'أ. حسن الحموي',
        'cached_teacher_email': 'hasan@masjid.com',
        'cached_teacher_date_of_join': '01/09/2026',
      },
    );
    final authService = FakeAuthService(token: 'token', role: 'teacher');
    final repository = FakeAuthRepository();
    final cubit = TeacherProfileCubit(
      repository: MockTeacherRepository(),
      authService: authService,
      storageService: storage,
      authRepository: repository,
    );
    addTearDown(cubit.close);

    await cubit.logout();

    expect(repository.didLogout, isTrue);
    expect(cubit.state.status, TeacherProfileStatus.loggedOut);
    expect(storage.isLoggedIn, isFalse);
    expect(storage.cachedTeacherName, isNull);
    expect(storage.cachedTeacherEmail, isNull);
    expect(storage.cachedTeacherDateOfJoin, isNull);
  });
}
