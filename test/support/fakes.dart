import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/app_router.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/errors/app_exception.dart';
import 'package:my_masjid/core/errors/failure.dart';
import 'package:my_masjid/core/services/auth_service.dart';
import 'package:my_masjid/core/services/storage_service.dart';
import 'package:my_masjid/core/theme/app_theme.dart';
import 'package:my_masjid/data/repositories/announcements_repository.dart';
import 'package:my_masjid/data/repositories/attendance_repository.dart';
import 'package:my_masjid/data/repositories/auth_repository.dart';
import 'package:my_masjid/data/repositories/courses_repository.dart';
import 'package:my_masjid/data/repositories/dashboard_repository.dart';
import 'package:my_masjid/data/repositories/notes_repository.dart';
import 'package:my_masjid/data/repositories/notifications_repository.dart';
import 'package:my_masjid/data/repositories/progress_repository.dart';
import 'package:my_masjid/data/repositories/recitation_repository.dart';
import 'package:my_masjid/data/repositories/student_repository.dart';
import 'package:my_masjid/models/announcement_model.dart';
import 'package:my_masjid/models/attendance_model.dart';
import 'package:my_masjid/models/course_model.dart';
import 'package:my_masjid/models/notification_model.dart';
import 'package:my_masjid/models/parent_model.dart';
import 'package:my_masjid/models/recitation_model.dart';
import 'package:my_masjid/models/student_dashboard.dart';
import 'package:my_masjid/models/student_model.dart';
import 'package:my_masjid/models/surah_progress.dart';
import 'package:my_masjid/models/teacher_note.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds an [AppException] for the "repository failed" branches.
AppException appError(String message) => AppException(Failure(message));

/// A [StorageService] backed by a mocked [SharedPreferences].
Future<StorageService> createStorageService({
  Map<String, Object> values = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(values);
  return StorageService.init();
}

/// In-memory [AuthService]; never touches the platform keychain.
class FakeAuthService extends AuthService {
  FakeAuthService({this.token, this.studentId, this.studentName})
    : super(storage: const FlutterSecureStorage());

  String? token;
  String? studentId;
  String? studentName;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String value) async => token = value;

  @override
  Future<String?> readStudentId() async => studentId;

  @override
  Future<void> writeStudentId(String value) async => studentId = value;

  @override
  Future<String?> readStudentName() async => studentName;

  @override
  Future<void> writeStudentName(String value) async => studentName = value;

  @override
  Future<bool> isAuthenticated() async => (token ?? '').isNotEmpty;

  @override
  Future<void> clearSession() async {
    token = null;
    studentId = null;
    studentName = null;
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.requestOtpError,
    this.verifyOtpError,
    this.token = 'test-token',
  });

  Object? requestOtpError;
  Object? verifyOtpError;
  String token;

  int requestOtpCalls = 0;
  int verifyOtpCalls = 0;
  final List<String> requestedEmails = <String>[];
  final List<String> verifiedOtps = <String>[];
  bool didLogout = false;

  @override
  Future<void> requestOtp({required String email}) async {
    requestOtpCalls++;
    if (requestOtpError != null) throw requestOtpError!;
    requestedEmails.add(email);
  }

  @override
  Future<String> verifyOtp({required String email, required String otp}) async {
    verifyOtpCalls++;
    if (verifyOtpError != null) throw verifyOtpError!;
    verifiedOtps.add(otp);
    return token;
  }

  @override
  Future<void> logout() async {
    didLogout = true;
  }
}

class FakeStudentRepository implements StudentRepository {
  FakeStudentRepository({
    this.parent = const ParentModel(
      name: 'والد',
      email: 'parent@example.com',
      dateOfJoin: '',
    ),
    this.students = const <StudentModel>[],
    this.profileError,
    this.studentsError,
  });

  ParentModel parent;
  List<StudentModel> students;
  Object? profileError;
  Object? studentsError;

  int calls = 0;
  int studentsCalls = 0;

  @override
  Future<({ParentModel account, List<StudentModel> students})>
  fetchProfile() async {
    calls++;
    if (profileError != null) throw profileError!;
    return (account: parent, students: students);
  }

  @override
  Future<List<StudentModel>> fetchStudents() async {
    studentsCalls++;
    if (studentsError != null) throw studentsError!;
    return students;
  }
}

class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({
    this.dashboard = const StudentDashboard(),
    this.error,
  });

  StudentDashboard dashboard;
  Object? error;
  int calls = 0;

  @override
  Future<StudentDashboard> getStudentDashboard() async {
    calls++;
    if (error != null) throw error!;
    return dashboard;
  }
}

class FakeCoursesRepository implements CoursesRepository {
  FakeCoursesRepository({this.courses = const <CourseModel>[], this.error});

  List<CourseModel> courses;
  Object? error;
  int calls = 0;

  @override
  Future<List<CourseModel>> fetchCourses() async {
    calls++;
    if (error != null) throw error!;
    return courses;
  }
}

class FakeAnnouncementsRepository implements AnnouncementsRepository {
  FakeAnnouncementsRepository({
    this.announcements = const <AnnouncementModel>[],
    this.error,
  });

  List<AnnouncementModel> announcements;
  Object? error;
  int calls = 0;

  @override
  Future<List<AnnouncementModel>> fetchAnnouncements() async {
    calls++;
    if (error != null) throw error!;
    return announcements;
  }
}

class FakeRecitationRepository implements RecitationRepository {
  FakeRecitationRepository({
    this.page = const RecitationPageData.empty(),
    this.error,
  });

  RecitationPageData page;
  Object? error;
  int calls = 0;
  final List<String?> requestedDates = <String?>[];

  @override
  Future<RecitationPageData> fetchPage({String? date}) async {
    calls++;
    requestedDates.add(date);
    if (error != null) throw error!;
    return page;
  }
}

class FakeAttendanceRepository implements AttendanceRepository {
  FakeAttendanceRepository({
    this.page = const AttendancePageData.empty(),
    this.error,
  });

  AttendancePageData page;
  Object? error;
  int calls = 0;
  final List<String?> requestedCourseIds = <String?>[];

  @override
  Future<AttendancePageData> fetchAttendance({String? courseId}) async {
    calls++;
    requestedCourseIds.add(courseId);
    if (error != null) throw error!;
    return page;
  }
}

class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({
    this.notifications = const <NotificationModel>[],
    this.error,
  });

  List<NotificationModel> notifications;
  Object? error;
  int calls = 0;

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    calls++;
    if (error != null) throw error!;
    return notifications;
  }
}

class FakeNotesRepository implements NotesRepository {
  FakeNotesRepository({this.notes = const <TeacherNote>[], this.error});

  List<TeacherNote> notes;
  Object? error;
  int calls = 0;

  @override
  Future<List<TeacherNote>> fetchNotes() async {
    calls++;
    if (error != null) throw error!;
    return notes;
  }
}

class FakeProgressRepository implements ProgressRepository {
  FakeProgressRepository({this.surahs = const <SurahProgress>[], this.error});

  List<SurahProgress> surahs;
  Object? error;
  int calls = 0;

  @override
  Future<List<SurahProgress>> fetchSurahProgress() async {
    calls++;
    if (error != null) throw error!;
    return surahs;
  }
}

/// Bundles every fake repository + the in-memory services, and registers them
/// in the [getIt] service locator so screens that build their own cubits work.
class TestServices {
  TestServices({
    this.prefs = const <String, Object>{},
    FakeAuthService? authService,
    FakeAuthRepository? authRepository,
    FakeStudentRepository? studentRepository,
    FakeDashboardRepository? dashboardRepository,
    FakeCoursesRepository? coursesRepository,
    FakeAnnouncementsRepository? announcementsRepository,
    FakeRecitationRepository? recitationRepository,
    FakeAttendanceRepository? attendanceRepository,
    FakeNotificationsRepository? notificationsRepository,
    FakeNotesRepository? notesRepository,
    FakeProgressRepository? progressRepository,
  }) : authService = authService ?? FakeAuthService(),
       authRepository = authRepository ?? FakeAuthRepository(),
       studentRepository = studentRepository ?? FakeStudentRepository(),
       dashboardRepository = dashboardRepository ?? FakeDashboardRepository(),
       coursesRepository = coursesRepository ?? FakeCoursesRepository(),
       announcementsRepository =
           announcementsRepository ?? FakeAnnouncementsRepository(),
       recitationRepository =
           recitationRepository ?? FakeRecitationRepository(),
       attendanceRepository =
           attendanceRepository ?? FakeAttendanceRepository(),
       notificationsRepository =
           notificationsRepository ?? FakeNotificationsRepository(),
       notesRepository = notesRepository ?? FakeNotesRepository(),
       progressRepository = progressRepository ?? FakeProgressRepository();

  final Map<String, Object> prefs;
  final FakeAuthService authService;
  final FakeAuthRepository authRepository;
  final FakeStudentRepository studentRepository;
  final FakeDashboardRepository dashboardRepository;
  final FakeCoursesRepository coursesRepository;
  final FakeAnnouncementsRepository announcementsRepository;
  final FakeRecitationRepository recitationRepository;
  final FakeAttendanceRepository attendanceRepository;
  final FakeNotificationsRepository notificationsRepository;
  final FakeNotesRepository notesRepository;
  final FakeProgressRepository progressRepository;

  StorageService? _storage;
  StorageService get storage => _storage!;

  Future<TestServices> register() async {
    await getIt.reset();
    _storage ??= await createStorageService(values: prefs);

    getIt.registerSingleton<StorageService>(_storage!);
    getIt.registerSingleton<AuthService>(authService);
    getIt.registerSingleton<AuthRepository>(authRepository);
    getIt.registerSingleton<StudentRepository>(studentRepository);
    getIt.registerSingleton<DashboardRepository>(dashboardRepository);
    getIt.registerSingleton<CoursesRepository>(coursesRepository);
    getIt.registerSingleton<AnnouncementsRepository>(announcementsRepository);
    getIt.registerSingleton<RecitationRepository>(recitationRepository);
    getIt.registerSingleton<AttendanceRepository>(attendanceRepository);
    getIt.registerSingleton<NotificationsRepository>(notificationsRepository);
    getIt.registerSingleton<NotesRepository>(notesRepository);
    getIt.registerSingleton<ProgressRepository>(progressRepository);

    return this;
  }
}

/// Placeholder routes so `pushNamed` destinations can be asserted as text.
Map<String, WidgetBuilder> stubRoutes() {
  Widget page(String label) => Scaffold(body: Center(child: Text(label)));
  return <String, WidgetBuilder>{
    AppRoutes.onboarding: (_) => page(AppRoutes.onboarding),
    AppRoutes.login: (_) => page(AppRoutes.login),
    AppRoutes.otpVerification: (_) => page(AppRoutes.otpVerification),
    AppRoutes.selectChild: (_) => page(AppRoutes.selectChild),
    AppRoutes.home: (_) => page(AppRoutes.home),
    AppRoutes.courses: (_) => page(AppRoutes.courses),
    AppRoutes.surahList: (_) => page(AppRoutes.surahList),
  };
}

/// Wraps [home] in an RTL [MaterialApp] with the app theme, providing the
/// optional [storage] via a [RepositoryProvider].
Widget appWithProviders({
  required Widget home,
  StorageService? storage,
  Map<String, WidgetBuilder>? routes,
}) {
  final app = MaterialApp(
    theme: AppTheme.lightTheme,
    home: home,
    routes: routes ?? stubRoutes(),
    builder: (context, child) =>
        Directionality(textDirection: TextDirection.rtl, child: child!),
  );

  if (storage == null) return app;
  return RepositoryProvider<StorageService>.value(value: storage, child: app);
}

/// Pumps a few frames without waiting for network images to settle.
Future<void> pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

/// Gives the tester a phone-sized surface so layouts do not overflow.
Future<void> usePhoneSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
