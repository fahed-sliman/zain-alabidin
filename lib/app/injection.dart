import 'package:get_it/get_it.dart';

import '../core/network/api_client.dart';
import '../core/services/auth_service.dart';
import '../core/services/storage_service.dart';
import '../core/services/connectivity_service.dart';
import '../core/services/admin_cache_service.dart';
import '../data/repositories/admin/admin_announcements_repository.dart';
import '../data/repositories/admin/admin_courses_repository.dart';
import '../data/repositories/admin/admin_read_repository.dart';
import '../data/repositories/admin/admin_sessions_repository.dart';
import '../data/repositories/admin/admin_students_repository.dart';
import '../data/repositories/admin/admin_write_repository.dart';
import '../data/repositories/admin/admin_supervisors_repository.dart';
import '../data/repositories/admin/admin_teachers_repository.dart';
import '../data/repositories/announcements_repository.dart';
import '../data/repositories/attendance_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/courses_repository.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/notes_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/notifications_repository.dart';
import '../data/repositories/recitation_repository.dart';
import '../data/repositories/student_repository.dart';
import '../data/repositories/teacher/api_teacher_repository.dart';
import '../data/repositories/teacher/teacher_repository.dart';
import '../data/repositories/users_repository.dart';

/// Service locator for the composition root.
///
/// Phase 3 registers the transport + auth only; the remaining 11 repositories
/// and cubit factories are added in Phases 4–5.
final GetIt getIt = GetIt.instance;

/// Called once from `main()` before `runApp`.
///
/// [onUnauthorized] is invoked when the API answers `401` (assumption A2) —
/// the app layer supplies it so navigation stays out of `core/`.
Future<void> setupInjection({
  StorageService? storageService,
  Future<void> Function()? onUnauthorized,
}) async {
  if (getIt.isRegistered<StorageService>()) return;

  if (storageService != null) {
    getIt.registerSingleton<StorageService>(storageService);
  }

  getIt.registerLazySingleton<AuthService>(AuthService.new);
  getIt.registerSingleton<ConnectivityService>(ConnectivityService());
  getIt.registerLazySingleton<AdminCacheService>(
    () => AdminCacheService(getIt<StorageService>()),
  );

  Future<void>? pendingUnauthorized;

  Future<void> runUnauthorizedCallback() async {
    try {
      await onUnauthorized!();
    } catch (_) {
      // A failed session teardown must never crash the request that saw 401.
    }
  }

  Future<void> handleUnauthorized() async {
    final pending = pendingUnauthorized;
    if (pending != null) return pending;

    final future = runUnauthorizedCallback();
    pendingUnauthorized = future;
    try {
      await future;
    } finally {
      pendingUnauthorized = null;
    }
  }

  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      authService: getIt<AuthService>(),
      onUnauthorized: onUnauthorized == null ? null : (_) => handleUnauthorized(),
    ),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => ApiAuthRepository(
      api: getIt<ApiClient>(),
      authService: getIt<AuthService>(),
    ),
  );

  getIt.registerLazySingleton<UsersRepository>(
    () => ApiUsersRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<StudentRepository>(
    () => ApiStudentRepository(
      api: getIt<ApiClient>(),
      users: getIt<UsersRepository>(),
    ),
  );

  getIt.registerLazySingleton<DashboardRepository>(
    () => ApiDashboardRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<CoursesRepository>(
    () => ApiCoursesRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<AnnouncementsRepository>(
    () => ApiAnnouncementsRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<RecitationRepository>(
    () => ApiRecitationRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<AttendanceRepository>(
    () => ApiAttendanceRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<NotificationsRepository>(
    () => ApiNotificationsRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<NotesRepository>(
    () => ApiNotesRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<ProgressRepository>(
    () => ApiProgressRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<AdminCoursesRepository>(
    () => ApiAdminCoursesRepository(api: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<AdminReadRepository>(
    () => ApiAdminReadRepository(
      api: getIt<ApiClient>(),
      users: getIt<UsersRepository>(),
    ),
  );
  getIt.registerLazySingleton<AdminSessionsRepository>(
    () => ApiAdminSessionsRepository(api: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<AdminStudentsRepository>(
    () => ApiAdminStudentsRepository(
      api: getIt<ApiClient>(),
      users: getIt<UsersRepository>(),
    ),
  );
  getIt.registerLazySingleton<AdminTeachersRepository>(
    () => ApiAdminTeachersRepository(
      api: getIt<ApiClient>(),
      users: getIt<UsersRepository>(),
    ),
  );
  getIt.registerLazySingleton<AdminSupervisorsRepository>(
    () => ApiAdminSupervisorsRepository(
      api: getIt<ApiClient>(),
      users: getIt<UsersRepository>(),
    ),
  );
  getIt.registerLazySingleton<AdminAnnouncementsRepository>(
    () => ApiAdminAnnouncementsRepository(
      announcements: getIt<AnnouncementsRepository>(),
    ),
  );
  getIt.registerLazySingleton<AdminWriteRepository>(
    () => ApiAdminWriteRepository(api: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<TeacherRepository>(
    () => ApiTeacherRepository(api: getIt<ApiClient>()),
  );
}
