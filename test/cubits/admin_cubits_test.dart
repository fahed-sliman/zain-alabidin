import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/admin/admin_courses_cubit.dart';
import 'package:my_masjid/cubits/admin/admin_list_cubit.dart';
import 'package:my_masjid/cubits/admin/admin_settings_cubit.dart';
import 'package:my_masjid/models/admin/admin_course.dart';
import 'package:my_masjid/models/admin/admin_student.dart';
import 'package:my_masjid/models/user_summary.dart';

import '../support/fakes.dart';

void main() {
  group('AdminCoursesCubit', () {
    const quran = AdminCourse(
      id: 'c1',
      name: 'حفظ القرآن',
      type: 'دورة قرآن',
      teacherName: 'أحمد',
    );
    const scientific = AdminCourse(
      id: 'c2',
      name: 'الفقه',
      type: 'دورة علمية',
      teacherName: 'سارة',
    );

    test('loads courses and filters them by the selected tab', () async {
      final repository = FakeAdminCoursesRepository(
        courses: const [quran, scientific],
      );
      final cubit = AdminCoursesCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.fetchCourses();

      expect(cubit.state.status, AdminCoursesStatus.success);
      expect(cubit.state.filteredCourses, const [quran]);

      cubit.changeTab(AdminCourseTab.scientific);
      expect(cubit.state.filteredCourses, const [scientific]);
    });

    test('searches within the selected tab', () async {
      final repository = FakeAdminCoursesRepository(
        courses: const [quran, scientific],
      );
      final cubit = AdminCoursesCubit(repository: repository);
      addTearDown(cubit.close);

      await cubit.fetchCourses();
      cubit.search('الفقه');

      expect(cubit.state.filteredCourses, isEmpty);

      cubit.changeTab(AdminCourseTab.scientific);
      expect(cubit.state.filteredCourses, const [scientific]);
    });

    test('exposes the repository failure', () async {
      final cubit = AdminCoursesCubit(
        repository: FakeAdminCoursesRepository(
          error: appError('تعذر تحميل الدورات'),
        ),
      );
      addTearDown(cubit.close);

      await cubit.fetchCourses();

      expect(cubit.state.status, AdminCoursesStatus.failure);
      expect(cubit.state.failure?.message, 'تعذر تحميل الدورات');
    });
  });

  group('AdminListCubit', () {
    const student = AdminStudent(id: 's1', name: 'أحمد علي');
    const other = AdminStudent(id: 's2', name: 'سارة');

    test('loads and filters items through the matches callback', () async {
      final repository = FakeAdminStudentsRepository(
        students: const [student, other],
      );
      final cubit = AdminListCubit<AdminStudent>(
        fetch: repository.fetchStudents,
        matches: (item, query) => item.name.contains(query),
      );
      addTearDown(cubit.close);

      await cubit.fetchItems();
      expect(cubit.state.status, AdminListStatus.success);
      expect(cubit.state.items, const [student, other]);

      cubit.search('أحمد');
      expect(
        cubit.state.filtered((item, query) => item.name.contains(query)),
        const [student],
      );
    });

    test('exposes the repository failure', () async {
      final cubit = AdminListCubit<AdminStudent>(
        fetch: FakeAdminStudentsRepository(
          error: appError('تعذر تحميل الطلاب'),
        ).fetchStudents,
        matches: (item, query) => true,
      );
      addTearDown(cubit.close);

      await cubit.fetchItems();

      expect(cubit.state.status, AdminListStatus.failure);
      expect(cubit.state.failure?.message, 'تعذر تحميل الطلاب');
    });
  });

  group('AdminSettingsCubit', () {
    test('loads the current user from the shared users repository', () async {
      const user = UserSummary(
        id: 'a1',
        name: 'أ. محمد',
        email: 'admin@masjid.com',
        role: 'admin',
        dateOfJoin: '01/09/2026',
      );
      final cubit = AdminSettingsCubit(
        authService: FakeAuthService(),
        storageService: await createStorageService(),
        usersRepository: FakeUsersRepository(currentUser: user),
      );
      addTearDown(cubit.close);

      await cubit.loadProfile();

      expect(cubit.state.profileStatus, AdminSettingsProfileStatus.success);
      expect(cubit.state.user, user);
      expect(cubit.state.user.name, 'أ. محمد');
    });

    test('exposes a current-user failure', () async {
      final cubit = AdminSettingsCubit(
        authService: FakeAuthService(),
        storageService: await createStorageService(),
        usersRepository: FakeUsersRepository(error: appError('فشل التحميل')),
      );
      addTearDown(cubit.close);

      await cubit.loadProfile();

      expect(cubit.state.profileStatus, AdminSettingsProfileStatus.failure);
      expect(cubit.state.failure?.message, 'فشل التحميل');
    });

    test('clears the session on logout', () async {
      final storage = await createStorageService(
        values: <String, Object>{
          'is_logged_in': true,
          'selected_child_id': 's1',
        },
      );
      final authService = FakeAuthService(
        token: 'token',
        role: 'admin',
        studentId: 's1',
      );
      final cubit = AdminSettingsCubit(
        authService: authService,
        storageService: storage,
        usersRepository: FakeUsersRepository(),
      );
      addTearDown(cubit.close);

      await cubit.logout();

      expect(cubit.state.status, AdminSettingsStatus.loggedOut);
      expect(authService.token, isNull);
      expect(authService.role, isNull);
      expect(storage.isLoggedIn, isFalse);
      expect(storage.selectedChildId, isNull);
    });

    test('clears cached names when a repository performs logout (D8)',
        () async {
      final storage = await createStorageService(
        values: <String, Object>{
          'is_logged_in': true,
          'cached_admin_name': 'أ. محمد',
          'cached_admin_email': 'admin@masjid.com',
        },
      );
      final authService = FakeAuthService(token: 'token', role: 'admin');
      final repository = FakeAuthRepository();
      final cubit = AdminSettingsCubit(
        authService: authService,
        storageService: storage,
        usersRepository: FakeUsersRepository(),
        authRepository: repository,
      );
      addTearDown(cubit.close);

      await cubit.logout();

      expect(repository.didLogout, isTrue);
      expect(cubit.state.status, AdminSettingsStatus.loggedOut);
      expect(storage.isLoggedIn, isFalse);
      expect(storage.cachedAdminName, isNull);
      expect(storage.cachedAdminEmail, isNull);
    });
  });
}
