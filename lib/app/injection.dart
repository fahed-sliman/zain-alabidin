import 'package:get_it/get_it.dart';

import '../core/network/api_client.dart';
import '../core/services/auth_service.dart';
import '../core/services/storage_service.dart';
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

  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      authService: getIt<AuthService>(),
      onUnauthorized: onUnauthorized == null ? null : (_) => onUnauthorized(),
    ),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => ApiAuthRepository(
      api: getIt<ApiClient>(),
      authService: getIt<AuthService>(),
    ),
  );

  getIt.registerLazySingleton<StudentRepository>(
    () => ApiStudentRepository(api: getIt<ApiClient>()),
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
}
