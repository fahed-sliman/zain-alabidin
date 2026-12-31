import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/app/app_router.dart';
import 'package:my_masjid/app/injection.dart';
import 'package:my_masjid/core/constants/app_assets.dart';
import 'package:my_masjid/core/errors/app_exception.dart';
import 'package:my_masjid/core/errors/failure.dart';
import 'package:my_masjid/core/services/auth_service.dart';
import 'package:my_masjid/core/services/storage_service.dart';
import 'package:my_masjid/core/theme/app_theme.dart';
import 'package:my_masjid/core/theme/theme_bloc/theme_bloc.dart';
import 'package:my_masjid/data/repositories/admin/admin_announcements_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_courses_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_read_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_sessions_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_students_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_supervisors_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_teachers_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_write_repository.dart';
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
import 'package:my_masjid/data/repositories/users_repository.dart';
import 'package:my_masjid/data/repositories/teacher/teacher_repository.dart';
import 'package:my_masjid/models/teacher/teacher_attendance_record.dart';
import 'package:my_masjid/models/teacher/teacher_halaqah.dart';
import 'package:my_masjid/models/teacher/teacher_profile.dart';
import 'package:my_masjid/models/teacher/teacher_recitation_record.dart';
import 'package:my_masjid/models/teacher/teacher_session.dart';
import 'package:my_masjid/models/teacher/teacher_student.dart';
import 'package:my_masjid/models/teacher/teacher_student_note.dart';
import 'package:my_masjid/models/admin/admin_announcement.dart';
import 'package:my_masjid/models/admin/admin_course.dart';
import 'package:my_masjid/models/admin/admin_halaqah.dart';
import 'package:my_masjid/models/admin/admin_session.dart';
import 'package:my_masjid/models/admin/admin_session_attendance.dart';
import 'package:my_masjid/models/admin/admin_session_recitation.dart';
import 'package:my_masjid/models/admin/admin_student.dart';
import 'package:my_masjid/models/admin/admin_student_note.dart';
import 'package:my_masjid/models/admin/admin_supervisor.dart';
import 'package:my_masjid/models/admin/admin_teacher.dart';
import 'package:my_masjid/models/announcement_model.dart';
import 'package:my_masjid/models/auth_session.dart';
import 'package:my_masjid/models/attendance_model.dart';
import 'package:my_masjid/models/course_model.dart';
import 'package:my_masjid/models/notification_model.dart';
import 'package:my_masjid/models/parent_model.dart';
import 'package:my_masjid/models/recitation_model.dart';
import 'package:my_masjid/models/student_dashboard.dart';
import 'package:my_masjid/models/student_model.dart';
import 'package:my_masjid/models/surah_progress.dart';
import 'package:my_masjid/models/teacher_note.dart';
import 'package:my_masjid/models/user_summary.dart';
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

List<T> _pageSlice<T>(List<T> items, {int? page, int? limit}) {
  if (page == null && limit == null) return items;
  final p = page ?? 1;
  final l = limit ?? 100;
  final start = (p - 1) * l;
  if (start >= items.length) return <T>[];
  final end = (start + l).clamp(0, items.length);
  return items.sublist(start, end);
}

class FakeAuthService extends AuthService {
  FakeAuthService({this.token, this.role, this.studentId, this.studentName})
    : super(storage: const FlutterSecureStorage());

  String? token;
  String? role;
  String? studentId;
  String? studentName;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String value) async => token = value;

  @override
  Future<String?> readRole() async => AuthService.normalizeRole(role);

  @override
  Future<void> writeRole(String value) async =>
      role = AuthService.normalizeRole(value);

  @override
  Future<bool> isAdmin() async {
    final value = AuthService.normalizeRole(role);
    return value == 'admin' || value == 'super_admin';
  }

  @override
  Future<bool> isSuperAdmin() async =>
      AuthService.normalizeRole(role) == 'super_admin';

  @override
  Future<bool> isTeacher() async =>
      AuthService.normalizeRole(role) == 'teacher';

  @override
  Future<void> clearStudentSelection() async {
    studentId = null;
    studentName = null;
  }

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
  Future<void> clearSession({bool notify = true}) async {
    token = null;
    role = null;
    studentId = null;
    studentName = null;
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.requestOtpError,
    this.verifyOtpError,
    this.token = 'test-token',
    this.role = '',
    this.loginRole = '',
    this.resendAfterSeconds,
  });

  Object? requestOtpError;
  Object? verifyOtpError;
  String token;
  String role;
  String loginRole;

  int requestOtpCalls = 0;
  int verifyOtpCalls = 0;
  final List<String> requestedEmails = <String>[];
  final List<String> verifiedOtps = <String>[];
  bool didLogout = false;

  int? resendAfterSeconds;

  @override
  Future<OtpRequestResult> requestOtp({required String email}) async {
    requestOtpCalls++;
    if (requestOtpError != null) throw requestOtpError!;
    requestedEmails.add(email);
    return OtpRequestResult(
      resendAfterSeconds: resendAfterSeconds,
      role: loginRole,
    );
  }

  @override
  Future<AuthSession> verifyOtp({
    required String email,
    required String otp,
  }) async {
    verifyOtpCalls++;
    if (verifyOtpError != null) throw verifyOtpError!;
    verifiedOtps.add(otp);
    return AuthSession(token: token, role: role.trim());
  }

  @override
  Future<void> logout() async {
    didLogout = true;
  }
}

class FakeUsersRepository implements UsersRepository {
  FakeUsersRepository({
    this.currentUser = const UserSummary.empty(),
    this.account = const UserSummary.empty(),
    this.children = const <UserSummary>[],
    this.adminStudents = const <UserSummary>[],
    this.adminTeachers = const <UserSummary>[],
    this.adminSupervisors = const <UserSummary>[],
    this.error,
  });

  UserSummary currentUser;
  UserSummary account;
  List<UserSummary> children;
  List<UserSummary> adminStudents;
  List<UserSummary> adminTeachers;
  List<UserSummary> adminSupervisors;
  Object? error;

  @override
  Future<UserSummary> fetchCurrentUser() async {
    if (error != null) throw error!;
    return currentUser;
  }

  @override
  Future<UserSummary> fetchAccountProfile() async {
    if (error != null) throw error!;
    return account;
  }

  @override
  Future<List<UserSummary>> fetchParentChildren({
    int? page,
    int? limit,
    String? search,
  }) async {
    if (error != null) throw error!;
    return children;
  }

  @override
  Future<List<UserSummary>> fetchAdminStudents({
    String? courseId,
    String? circleId,
    int? page,
    int? limit,
    String? search,
  }) async {
    if (error != null) throw error!;
    return adminStudents;
  }

  @override
  Future<UserSummary> fetchAdminStudent(String id) async {
    if (error != null) throw error!;
    return adminStudents.firstWhere(
      (user) => user.id == id,
      orElse: () => const UserSummary.empty(),
    );
  }

  @override
  Future<List<UserSummary>> fetchAdminTeachers({
    int? page,
    int? limit,
    String? search,
  }) async {
    if (error != null) throw error!;
    return adminTeachers;
  }

  @override
  Future<UserSummary> fetchAdminTeacher(String id) async {
    if (error != null) throw error!;
    return adminTeachers.firstWhere(
      (user) => user.id == id,
      orElse: () => const UserSummary.empty(),
    );
  }

  @override
  Future<List<UserSummary>> fetchAdminSupervisors({
    int? page,
    int? limit,
    String? search,
  }) async {
    if (error != null) throw error!;
    return adminSupervisors;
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
  Future<List<CourseModel>> fetchCourses({
    int? page,
    int? limit,
    String? search,
  }) async {
    calls++;
    if (error != null) throw error!;
    return _pageSlice(courses, page: page, limit: limit);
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
  Future<List<AnnouncementModel>> fetchAnnouncements({
    int? page,
    int? limit,
    String? search,
  }) async {
    calls++;
    if (error != null) throw error!;
    return _pageSlice(announcements, page: page, limit: limit);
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
  final List<String?> requestedCourseIds = <String?>[];

  @override
  Future<RecitationPageData> fetchPage({String? date, String? courseId}) async {
    calls++;
    requestedDates.add(date);
    requestedCourseIds.add(courseId);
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
    this.unreadCount = 0,
    this.error,
  });

  List<NotificationModel> notifications;
  int unreadCount;
  Object? error;
  int calls = 0;

  @override
  Future<List<NotificationModel>> fetchNotifications({
    int? page,
    int? limit,
    String? search,
  }) async {
    calls++;
    if (error != null) throw error!;
    return _pageSlice(notifications, page: page, limit: limit);
  }

  @override
  Future<int> fetchUnreadNotificationsCount() async {
    if (error != null) throw error!;
    return unreadCount;
  }

  @override
  Future<void> markAllRead() async {
    if (error != null) throw error!;
    unreadCount = 0;
  }
}

class FakeNotesRepository implements NotesRepository {
  FakeNotesRepository({this.notes = const <TeacherNote>[], this.error});

  List<TeacherNote> notes;
  Object? error;
  int calls = 0;

  @override
  Future<List<TeacherNote>> fetchNotes({
    int? page,
    int? limit,
    String? search,
  }) async {
    calls++;
    if (error != null) throw error!;
    return _pageSlice(notes, page: page, limit: limit);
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

class FakeAdminCoursesRepository implements AdminCoursesRepository {
  FakeAdminCoursesRepository({
    this.courses = const <AdminCourse>[],
    this.error,
  });

  List<AdminCourse> courses;
  Object? error;
  int calls = 0;

  int? lastPage;
  int? lastLimit;
  String? lastSearch;

  @override
  Future<List<AdminCourse>> fetchCourses({
    int? page,
    int? limit,
    String? search,
  }) async {
    calls++;
    lastPage = page;
    lastLimit = limit;
    lastSearch = search;
    if (error != null) throw error!;
    return _pageSlice(courses, page: page, limit: limit);
  }
}

class FakeAdminSessionsRepository implements AdminSessionsRepository {
  FakeAdminSessionsRepository({
    this.sessions = const <AdminSession>[],
    this.attendance = const <AdminSessionAttendanceRecord>[],
    this.recitation = const <AdminSessionRecitationRecord>[],
    this.notes = const <AdminStudentNote>[],
    this.error,
  });

  List<AdminSession> sessions;
  List<AdminSessionAttendanceRecord> attendance;
  List<AdminSessionRecitationRecord> recitation;
  List<AdminStudentNote> notes;
  Object? error;

  String? lastCircleId;
  String? lastSessionId;
  String? lastNoteSessionId;
  String? lastAddedNoteSessionId;
  String? lastAddedNoteContent;

  @override
  Future<List<AdminSession>> fetchSessions(String circleId) async {
    lastCircleId = circleId;
    if (error != null) throw error!;
    return sessions;
  }

  @override
  Future<List<AdminSessionAttendanceRecord>> fetchSessionAttendance(
    String sessionId,
  ) async {
    lastSessionId = sessionId;
    if (error != null) throw error!;
    return attendance;
  }

  @override
  Future<void> saveSessionAttendance(
    String sessionId,
    List<AdminSessionAttendanceRecord> records,
  ) async {
    lastSessionId = sessionId;
    attendance = records;
    if (error != null) throw error!;
  }

  @override
  Future<List<AdminSessionRecitationRecord>> fetchSessionRecitation(
    String sessionId,
  ) async {
    lastSessionId = sessionId;
    if (error != null) throw error!;
    return recitation;
  }

  @override
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<AdminSessionRecitationRecord> records,
  }) async {
    lastCircleId = circleId;
    lastSessionId = sessionId;
    recitation = records;
    if (error != null) throw error!;
  }

  @override
  Future<List<AdminStudentNote>> fetchStudentNotes(
    String studentId,
    String sessionId,
  ) async {
    lastNoteSessionId = sessionId;
    if (error != null) throw error!;
    return notes;
  }

  @override
  Future<void> addStudentNote({
    required String studentId,
    required String sessionId,
    required String content,
  }) async {
    lastAddedNoteSessionId = sessionId;
    lastAddedNoteContent = content;
    if (error != null) throw error!;
  }
}

class FakeAdminStudentsRepository implements AdminStudentsRepository {
  FakeAdminStudentsRepository({
    this.students = const <AdminStudent>[],
    this.error,
  });

  List<AdminStudent> students;
  Object? error;
  int calls = 0;
  String? lastCourseId;
  String? lastCircleId;

  int? lastPage;
  int? lastLimit;
  String? lastSearch;
  bool Function(AdminStudent student, String query)? searchMatcher;

  @override
  Future<List<AdminStudent>> fetchStudents({
    String? courseId,
    String? circleId,
    int? page,
    int? limit,
    String? search,
  }) async {
    calls++;
    lastCourseId = courseId;
    lastCircleId = circleId;
    lastPage = page;
    lastLimit = limit;
    lastSearch = search;
    if (error != null) throw error!;
    var result = students;
    if (search != null && search.isNotEmpty) {
      result = result
          .where((s) => searchMatcher?.call(s, search) ?? true)
          .toList();
    }
    return _pageSlice(result, page: page, limit: limit);
  }
}

class FakeAdminTeachersRepository implements AdminTeachersRepository {
  FakeAdminTeachersRepository({
    this.teachers = const <AdminTeacher>[],
    this.error,
  });

  List<AdminTeacher> teachers;
  Object? error;
  int calls = 0;

  int? lastPage;
  int? lastLimit;
  String? lastSearch;

  @override
  Future<List<AdminTeacher>> fetchTeachers({
    int? page,
    int? limit,
    String? search,
  }) async {
    calls++;
    lastPage = page;
    lastLimit = limit;
    lastSearch = search;
    if (error != null) throw error!;
    return _pageSlice(teachers, page: page, limit: limit);
  }
}

class FakeAdminReadRepository implements AdminReadRepository {
  FakeAdminReadRepository({
    this.halaqat = const <AdminHalaqah>[],
    this.halaqahDetail,
    this.halaqatStudents = const <AdminStudent>[],
    this.attendance = const <AttendanceRecord>[],
    this.recitation = const <RecitationRecord>[],
    this.surahProgress = const <SurahProgress>[],
    this.notifications = const <NotificationModel>[],
    this.error,
  });

  List<AdminHalaqah> halaqat;
  AdminHalaqah? halaqahDetail;
  List<AdminStudent> halaqatStudents;
  List<AttendanceRecord> attendance;
  List<RecitationRecord> recitation;
  List<SurahProgress> surahProgress;
  List<NotificationModel> notifications;
  Object? error;

  String? lastCourseId;
  String? lastHalaqahId;
  String? lastManagementId;

  Future<List<T>> _result<T>(List<T> items) async {
    if (error != null) throw error!;
    return items;
  }

  @override
  Future<List<AdminHalaqah>> fetchHalaqat(String courseId) async {
    lastCourseId = courseId;
    return _result(halaqat);
  }

  @override
  Future<AdminHalaqah> fetchHalaqahManagement(String id) async {
    lastManagementId = id;
    if (error != null) throw error!;
    return halaqahDetail ??
        halaqat.firstWhere(
          (item) => item.id == id,
          orElse: () => AdminHalaqah(id: id, name: ''),
        );
  }

  @override
  Future<List<AdminStudent>> fetchHalaqatStudents(String halaqahId) async {
    lastHalaqahId = halaqahId;
    return _result(halaqatStudents);
  }

  @override
  Future<List<AttendanceRecord>> fetchStudentAttendance(String studentId) =>
      _result(attendance);

  @override
  Future<AttendancePageData> fetchStudentAttendancePage(
    String studentId,
  ) async {
    final records = await _result(attendance);
    return AttendancePageData(records: records);
  }

  @override
  Future<List<RecitationRecord>> fetchStudentRecitation(String studentId) =>
      _result(recitation);

  @override
  Future<RecitationPageData> fetchStudentRecitationPage(
    String studentId,
  ) async {
    final records = await _result(recitation);
    return RecitationPageData(records: records);
  }

  @override
  Future<List<SurahProgress>> fetchStudentSurahProgress(String studentId) =>
      _result(surahProgress);

  @override
  Future<List<NotificationModel>> fetchNotifications() =>
      _result(notifications);
}

class FakeAdminSupervisorsRepository implements AdminSupervisorsRepository {
  FakeAdminSupervisorsRepository({
    this.supervisors = const <AdminSupervisor>[],
    this.error,
  });

  List<AdminSupervisor> supervisors;
  Object? error;
  int calls = 0;

  int? lastPage;
  int? lastLimit;
  String? lastSearch;

  @override
  Future<List<AdminSupervisor>> fetchSupervisors({
    int? page,
    int? limit,
    String? search,
  }) async {
    calls++;
    lastPage = page;
    lastLimit = limit;
    lastSearch = search;
    if (error != null) throw error!;
    return _pageSlice(supervisors, page: page, limit: limit);
  }
}

class FakeAdminWriteRepository implements AdminWriteRepository {
  FakeAdminWriteRepository({this.error});

  Object? error;
  final List<String> calls = <String>[];
  String? lastStartTime;
  String? lastEndTime;
  String? lastNotes;
  List<int>? lastTeacherCircleIds;
  String? lastStudentId;
  String? lastStudentFirstName;
  String? lastStudentLastName;
  List<int>? lastQuranCircleIds;
  List<int>? lastScientificCircleIds;
  bool? lastCourseIsActive;
  bool studentUpdateCalled = false;

  @override
  Future<AdminCourse> createCourse({
    required String name,
    String description = '',
    required String type,
    required String scheduleType,
  }) async {
    calls.add('createCourse');
    if (error != null) throw error!;
    return AdminCourse(
      id: 'created-course',
      name: name,
      description: description,
      type: type,
      schedule: scheduleType,
    );
  }

  @override
  Future<AdminCourse> updateCourse(
    String id, {
    String? name,
    String? description,
    String? type,
    String? scheduleType,
    bool? isActive,
  }) async {
    calls.add('updateCourse:$id');
    lastCourseIsActive = isActive;
    if (error != null) throw error!;
    return AdminCourse(id: id, name: name ?? '');
  }

  @override
  Future<void> deleteCourse(String id) async {
    calls.add('deleteCourse:$id');
    if (error != null) throw error!;
  }

  @override
  Future<void> deleteCircle(String id) async {
    calls.add('deleteCircle:$id');
    if (error != null) throw error!;
  }

  @override
  Future<AdminAnnouncement> createAnnouncement({
    required String title,
    required String content,
    required String audience,
    List<String> attachmentPaths = const <String>[],
  }) async {
    calls.add('createAnnouncement');
    if (error != null) throw error!;
    return AdminAnnouncement(
      id: 'created-announcement',
      title: title,
      content: content,
    );
  }

  @override
  Future<AdminAnnouncement> updateAnnouncement(
    String id, {
    String? title,
    String? content,
    String? audience,
    List<String> attachmentPaths = const <String>[],
    bool clearAttachments = false,
  }) async {
    calls.add('updateAnnouncement:$id');
    if (error != null) throw error!;
    return AdminAnnouncement(
      id: id,
      title: title ?? '',
      content: content ?? '',
    );
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    calls.add('deleteAnnouncement:$id');
    if (error != null) throw error!;
  }

  @override
  Future<AdminHalaqah> createCircle({
    required String courseId,
    required String name,
    required int teacherId,
  }) async {
    calls.add('createCircle:$courseId');
    if (error != null) throw error!;
    return AdminHalaqah(
      id: 'created-circle',
      name: name,
      courseId: courseId,
      teacherId: teacherId.toString(),
    );
  }

  @override
  Future<AdminHalaqah> updateCircle(
    String id, {
    String? name,
    int? teacherId,
  }) async {
    calls.add('updateCircle:$id');
    if (error != null) throw error!;
    return AdminHalaqah(
      id: id,
      name: name ?? '',
      teacherId: teacherId?.toString() ?? '',
    );
  }

  @override
  Future<Map<String, dynamic>> createSupervisor({
    required String name,
    required String email,
  }) async {
    calls.add('createSupervisor');
    if (error != null) throw error!;
    return <String, dynamic>{'id': 'created-supervisor', 'name': name};
  }

  @override
  Future<Map<String, dynamic>> updateSupervisor(
    String id, {
    String? name,
    String? email,
    bool? isActive,
  }) async {
    calls.add('updateSupervisor:$id');
    if (error != null) throw error!;
    return <String, dynamic>{'id': id, 'name': name ?? ''};
  }

  @override
  Future<Map<String, dynamic>> createTeacher({
    required String name,
    required String email,
  }) async {
    calls.add('createTeacher');
    if (error != null) throw error!;
    return <String, dynamic>{'id': 'created-teacher', 'name': name};
  }

  @override
  Future<Map<String, dynamic>> updateTeacher(
    String id, {
    String? name,
    String? email,
    bool? isActive,
    List<int>? circleIds,
  }) async {
    calls.add('updateTeacher:$id');
    lastTeacherCircleIds = circleIds;
    if (error != null) throw error!;
    return <String, dynamic>{'id': id, 'name': name ?? ''};
  }

  @override
  Future<Map<String, dynamic>> createStudent({
    required String name,
    String? dateOfBirth,
    required String parentName,
    required String email,
    String? imagePath,
  }) async {
    calls.add('createStudent');
    if (error != null) throw error!;
    return <String, dynamic>{'id': 'created-student', 'name': name};
  }

  @override
  Future<Map<String, dynamic>> updateStudent(
    String id, {
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    String? parentName,
    String? email,
    bool? isActive,
    List<int>? quranCircleIds,
    List<int>? scientificCircleIds,
    String? imagePath,
    bool clearImage = false,
  }) async {
    calls.add('updateStudent:$id');
    studentUpdateCalled = true;
    lastStudentId = id;
    lastStudentFirstName = firstName;
    lastStudentLastName = lastName;
    lastQuranCircleIds = quranCircleIds;
    lastScientificCircleIds = scientificCircleIds;
    if (error != null) throw error!;
    return <String, dynamic>{'id': id};
  }


  @override
  Future<void> updateSessionAttendance(
    String sessionId, {
    required List<Map<String, dynamic>> students,
  }) async {
    calls.add('updateSessionAttendance:$sessionId');
    if (error != null) throw error!;
  }
}

class FakeAdminAnnouncementsRepository implements AdminAnnouncementsRepository {
  FakeAdminAnnouncementsRepository({
    this.announcements = const <AdminAnnouncement>[],
    this.error,
  });

  List<AdminAnnouncement> announcements;
  Object? error;
  int calls = 0;

  int? lastPage;
  int? lastLimit;
  String? lastSearch;

  @override
  Future<List<AdminAnnouncement>> fetchAnnouncements({
    int? page,
    int? limit,
    String? search,
  }) async {
    calls++;
    lastPage = page;
    lastLimit = limit;
    lastSearch = search;
    if (error != null) throw error!;
    return _pageSlice(announcements, page: page, limit: limit);
  }
}

/// Bundles every fake repository + the in-memory services, and registers them
/// in the [getIt] service locator so screens that build their own cubits work.
class TestServices {
  TestServices({
    this.prefs = const <String, Object>{},
    FakeAuthService? authService,
    FakeAuthRepository? authRepository,
    FakeUsersRepository? usersRepository,
    FakeStudentRepository? studentRepository,
    FakeDashboardRepository? dashboardRepository,
    FakeCoursesRepository? coursesRepository,
    FakeAnnouncementsRepository? announcementsRepository,
    FakeRecitationRepository? recitationRepository,
    FakeAttendanceRepository? attendanceRepository,
    FakeNotificationsRepository? notificationsRepository,
    FakeNotesRepository? notesRepository,
    FakeProgressRepository? progressRepository,
    FakeAdminCoursesRepository? adminCoursesRepository,
    FakeAdminReadRepository? adminReadRepository,
    FakeAdminSessionsRepository? adminSessionsRepository,
    FakeAdminStudentsRepository? adminStudentsRepository,
    FakeAdminTeachersRepository? adminTeachersRepository,
    FakeAdminSupervisorsRepository? adminSupervisorsRepository,
    FakeAdminAnnouncementsRepository? adminAnnouncementsRepository,
    FakeAdminWriteRepository? adminWriteRepository,
  }) : authService = authService ?? FakeAuthService(),
       authRepository = authRepository ?? FakeAuthRepository(),
       usersRepository = usersRepository ?? FakeUsersRepository(),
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
       progressRepository = progressRepository ?? FakeProgressRepository(),
       adminCoursesRepository =
           adminCoursesRepository ?? FakeAdminCoursesRepository(),
       adminReadRepository = adminReadRepository ?? FakeAdminReadRepository(),
       adminSessionsRepository =
           adminSessionsRepository ?? FakeAdminSessionsRepository(),
       adminStudentsRepository =
           adminStudentsRepository ?? FakeAdminStudentsRepository(),
       adminTeachersRepository =
           adminTeachersRepository ?? FakeAdminTeachersRepository(),
       adminSupervisorsRepository =
           adminSupervisorsRepository ?? FakeAdminSupervisorsRepository(),
       adminAnnouncementsRepository =
           adminAnnouncementsRepository ?? FakeAdminAnnouncementsRepository(),
       adminWriteRepository =
           adminWriteRepository ?? FakeAdminWriteRepository();

  final Map<String, Object> prefs;
  final FakeAuthService authService;
  final FakeAuthRepository authRepository;
  final FakeUsersRepository usersRepository;
  final FakeStudentRepository studentRepository;
  final FakeDashboardRepository dashboardRepository;
  final FakeCoursesRepository coursesRepository;
  final FakeAnnouncementsRepository announcementsRepository;
  final FakeRecitationRepository recitationRepository;
  final FakeAttendanceRepository attendanceRepository;
  final FakeNotificationsRepository notificationsRepository;
  final FakeNotesRepository notesRepository;
  final FakeProgressRepository progressRepository;
  final FakeAdminCoursesRepository adminCoursesRepository;
  final FakeAdminReadRepository adminReadRepository;
  final FakeAdminSessionsRepository adminSessionsRepository;
  final FakeAdminStudentsRepository adminStudentsRepository;
  final FakeAdminTeachersRepository adminTeachersRepository;
  final FakeAdminSupervisorsRepository adminSupervisorsRepository;
  final FakeAdminAnnouncementsRepository adminAnnouncementsRepository;
  final FakeAdminWriteRepository adminWriteRepository;

  StorageService? _storage;
  StorageService get storage => _storage!;

  Future<TestServices> register() async {
    await getIt.reset();
    _storage ??= await createStorageService(values: prefs);

    getIt.registerSingleton<StorageService>(_storage!);
    getIt.registerSingleton<AuthService>(authService);
    getIt.registerSingleton<AuthRepository>(authRepository);
    getIt.registerSingleton<UsersRepository>(usersRepository);
    getIt.registerSingleton<StudentRepository>(studentRepository);
    getIt.registerSingleton<DashboardRepository>(dashboardRepository);
    getIt.registerSingleton<CoursesRepository>(coursesRepository);
    getIt.registerSingleton<AnnouncementsRepository>(announcementsRepository);
    getIt.registerSingleton<RecitationRepository>(recitationRepository);
    getIt.registerSingleton<AttendanceRepository>(attendanceRepository);
    getIt.registerSingleton<NotificationsRepository>(notificationsRepository);
    getIt.registerSingleton<NotesRepository>(notesRepository);
    getIt.registerSingleton<ProgressRepository>(progressRepository);
    getIt.registerSingleton<AdminCoursesRepository>(adminCoursesRepository);
    getIt.registerSingleton<AdminReadRepository>(adminReadRepository);
    getIt.registerSingleton<AdminSessionsRepository>(adminSessionsRepository);
    getIt.registerSingleton<AdminStudentsRepository>(adminStudentsRepository);
    getIt.registerSingleton<AdminTeachersRepository>(adminTeachersRepository);
    getIt.registerSingleton<AdminSupervisorsRepository>(
      adminSupervisorsRepository,
    );
    getIt.registerSingleton<AdminAnnouncementsRepository>(
      adminAnnouncementsRepository,
    );
    getIt.registerSingleton<AdminWriteRepository>(adminWriteRepository);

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
    AppRoutes.teacher: (_) => page(AppRoutes.teacher),
    AppRoutes.admin: (_) => page(AppRoutes.admin),
    AppRoutes.adminSettings: (_) => page(AppRoutes.adminSettings),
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

  Widget root = BlocProvider<ThemeBloc>(
    create: (_) => ThemeBloc(storageService: storage),
    child: app,
  );

  if (storage == null) return root;
  return RepositoryProvider<StorageService>.value(value: storage, child: root);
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

class MockTeacherRepository implements TeacherRepository {
  final TeacherProfile _profile = const TeacherProfile(
    id: 'teacher-1',
    name: 'أ. حسن الحموي',
    email: 'hasan.hamwi@masjid.com',
  );

  final List<TeacherHalaqah> _halaqat = const [
    TeacherHalaqah(
      id: 'hq-1',
      name: 'حلقة سيدنا عمر بن الخطاب',
      description:
          'دورة القرآن الكريم الشتوية لسنة 2026 - 2027 لطلاب الإبتدائي والإعدادي',
      studentsCount: 10,
      sessionsCount: 7,
      schedule: 'الأحد - الثلاثاء - الخميس',
      isActive: true,
      type: TeacherHalaqahType.quran,
    ),
    TeacherHalaqah(
      id: 'hq-2',
      name: 'حلقة سيدنا أبي بكر الصديق',
      description:
          'دورة القرآن الكريم الصيفية لسنة 2026 لطلاب المرحلة الإعدادية',
      studentsCount: 12,
      sessionsCount: 14,
      schedule: 'السبت - الإثنين - الأربعاء',
      isActive: false,
      type: TeacherHalaqahType.quran,
    ),
    TeacherHalaqah(
      id: 'hs-1',
      name: 'الحلقة العامة',
      description: 'دورة الفقه الإسلامي على المذهب الشافعي لصيف 2026 لطلاب الثانوي',
      studentsCount: 40,
      sessionsCount: 6,
      schedule: 'السبت - الإثنين - الأربعاء',
      isActive: true,
      type: TeacherHalaqahType.scientific,
    ),
    TeacherHalaqah(
      id: 'hs-2',
      name: 'حلقة السيرة النبوية',
      description: 'دورة السيرة النبوية الشريفة لربيع 2026 لطلاب الإعدادي والثانوي',
      studentsCount: 25,
      sessionsCount: 10,
      schedule: 'الثلاثاء - الخميس',
      isActive: false,
      type: TeacherHalaqahType.scientific,
    ),
  ];

  final List<TeacherStudent> _students = const [
    TeacherStudent(id: 'st-1', name: 'أحمد السعيد'),
    TeacherStudent(id: 'st-2', name: 'عبد الرحمن السيد'),
    TeacherStudent(id: 'st-3', name: 'كريم الحمصي'),
    TeacherStudent(id: 'st-4', name: 'محمود العلي'),
  ];

  final List<TeacherSession> _sessions = [
    const TeacherSession(
      id: 'sess-1',
      halaqahId: 'hq-1',
      date: '2026-9-15',
      startTime: '8:00',
      endTime: '10:00',
      notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
      hasRecitation: true,
    ),
    const TeacherSession(
      id: 'sess-2',
      halaqahId: 'hq-1',
      date: '2026-9-23',
      startTime: '8:00',
      endTime: '10:00',
      notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
      hasRecitation: true,
    ),
    const TeacherSession(
      id: 'sess-3',
      halaqahId: 'hs-1',
      date: '2026-9-15',
      startTime: '8:00',
      endTime: '10:00',
      notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
      hasRecitation: false,
    ),
    const TeacherSession(
      id: 'sess-4',
      halaqahId: 'hs-1',
      date: '2026-9-20',
      startTime: '8:00',
      endTime: '10:00',
      notes: '',
      hasRecitation: false,
    ),
  ];

  final Map<String, List<TeacherAttendanceRecord>> _attendanceBySession = {};
  final Map<String, List<TeacherRecitationRecord>> _recitationBySession = {};

  final Map<String, List<TeacherStudentNote>> _notesByStudent = {
    'st-1': [
      const TeacherStudentNote(
        id: 'note-1',
        teacherName: 'أ. حسن الحموي',
        date: '17/9/2026',
        content: 'شغب مستمر في حلقة القرآن',
      ),
      const TeacherStudentNote(
        id: 'note-2',
        teacherName: 'أ. محمود الحلبي',
        date: '17/9/2026',
        content: 'تم ترشيح الطالب عند أحمد السعيد لسمع الأوقاف',
      ),
    ],
  };

  final List<AnnouncementModel> _announcements = const [
    AnnouncementModel(
      id: 'ann-1',
      title: 'بدء التسجيل في مسابقة حفظ سورة البقرة',
      content:
          'تعلن إدارة الحلقات عن انطلاق التسجيل للمسابقة السنوية الكبرى لحفظ وتجويد سورة البقرة لجميع الأعمار.',
      date: '17/9/2026',
      imageUrl: AppAssets.onboarding1,
      category: 'مسابقات',
      isPinned: true,
    ),
    AnnouncementModel(
      id: 'ann-2',
      title: 'تغيير مؤقت في مواعيد حلقة الإتقان للأسبوع القادم',
      content:
          'نحيطكم علماً بأن حلقة الأربعاء القادم ستبدأ استثناءً في تمام الساعة 5:00 مساءً نظراً لأعمال الصيانة بالمسجد.',
      date: '9/9/2026',
      imageUrl: AppAssets.mosqueLogo,
      category: 'تنبيهات',
      isPinned: false,
    ),
  ];

  final List<NotificationModel> _notifications = const [
    NotificationModel(
      id: 'notif-1',
      title: 'إعلان جديد',
      body: 'إدارة المسجد نشرت إعلاناً جديداً',
      type: 'announcement',
      createdAt: '9/9/2026',
    ),
    NotificationModel(
      id: 'notif-2',
      title: 'دورة جديدة',
      body: 'قامت إدارة المسجد بافتتاح دورة جديدة',
      type: 'course',
      createdAt: '9/9/2026',
    ),
  ];

  @override
  Future<TeacherProfile> fetchProfile() async => _profile;

  @override
  Future<List<TeacherHalaqah>> fetchHalaqat() async =>
      List<TeacherHalaqah>.from(_halaqat);

  @override
  Future<List<TeacherStudent>> fetchHalaqahStudents(String halaqahId) async =>
      List<TeacherStudent>.from(_students);

  @override
  Future<List<TeacherSession>> fetchSessions(String halaqahId) async {
    final filtered = _sessions.where((s) => s.halaqahId == halaqahId).toList();
    if (filtered.isNotEmpty) return filtered;
    final isQuran = _halaqat
        .where((h) => h.id == halaqahId)
        .any((h) => h.isQuran);
    return [
      TeacherSession(
        id: 'sess-default-$halaqahId',
        halaqahId: halaqahId,
        date: '2026-9-15',
        startTime: '8:00',
        endTime: '10:00',
        notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
        hasRecitation: isQuran,
      ),
    ];
  }

  @override
  Future<TeacherSession> createSession({
    required String halaqahId,
    required String startTime,
    required String endTime,
    required String notes,
    required bool hasRecitation,
  }) async {
    final now = DateTime.now();
    final created = TeacherSession(
      id: 'sess-${now.millisecondsSinceEpoch}',
      halaqahId: halaqahId,
      date: '${now.year}-${now.month}-${now.day}',
      startTime: startTime,
      endTime: endTime,
      notes: notes,
      hasRecitation: hasRecitation,
    );
    _sessions.insert(0, created);
    return created;
  }

  @override
  Future<TeacherSession> updateSession(TeacherSession session) async {
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      _sessions[index] = session;
    }
    return session;
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    _sessions.removeWhere((s) => s.id == sessionId);
  }

  @override
  Future<List<TeacherAttendanceRecord>> fetchSessionAttendance(
    String sessionId,
  ) async {
    return _attendanceBySession.putIfAbsent(
      sessionId,
      () => [
        const TeacherAttendanceRecord(
          studentId: 'st-1',
          studentName: 'أحمد السعيد',
          isPresent: false,
        ),
        const TeacherAttendanceRecord(
          studentId: 'st-2',
          studentName: 'عبد الرحمن السيد',
          isPresent: true,
        ),
        const TeacherAttendanceRecord(
          studentId: 'st-3',
          studentName: 'كريم الحمصي',
          isPresent: false,
        ),
        const TeacherAttendanceRecord(
          studentId: 'st-4',
          studentName: 'محمود العلي',
          isPresent: false,
        ),
      ],
    );
  }

  @override
  Future<void> saveSessionAttendance(
    String sessionId,
    List<TeacherAttendanceRecord> records,
  ) async {
    _attendanceBySession[sessionId] = List<TeacherAttendanceRecord>.from(
      records,
    );
  }

  @override
  Future<List<TeacherRecitationRecord>> fetchSessionRecitation({
    required String circleId,
    required String sessionId,
  }) async {
    return _recitationBySession.putIfAbsent(
      sessionId,
      () => _students
          .map(
            (student) => TeacherRecitationRecord(
              studentId: student.id,
              studentName: student.name,
              recited: true,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<TeacherRecitationRecord> records,
  }) async {
    final existing = _recitationBySession.putIfAbsent(
      sessionId,
      () => <TeacherRecitationRecord>[],
    );
    for (final record in records) {
      final index = existing.indexWhere(
        (r) => r.studentId == record.studentId,
      );
      if (index >= 0) {
        existing[index] = record;
      } else {
        existing.add(record);
      }
    }
  }

  @override
  Future<void> deleteRecitation(String recitationId) async {
    for (final records in _recitationBySession.values) {
      final index = records.indexWhere((r) => r.recitationId == recitationId);
      if (index >= 0) {
        records.removeAt(index);
        return;
      }
    }
  }

  @override
  Future<List<TeacherStudentNote>> fetchStudentNotes({required String studentId, required String sessionId}) async {
    return List<TeacherStudentNote>.from(
      _notesByStudent[studentId] ?? const [],
    );
  }

  @override
  Future<TeacherStudentNote> addStudentNote({
    required String studentId,
    required String sessionId,
    required String content,
  }) async {
    final now = DateTime.now();
    final note = TeacherStudentNote(
      id: 'note-${now.millisecondsSinceEpoch}',
      teacherName: _profile.name,
      date: '${now.day}/${now.month}/${now.year}',
      content: content,
    );
    final existing = _notesByStudent.putIfAbsent(studentId, () => []);
    existing.insert(0, note);
    return note;
  }

  @override
  Future<List<AnnouncementModel>> fetchAnnouncements() async =>
      List<AnnouncementModel>.from(_announcements);

  @override
  Future<List<NotificationModel>> fetchNotifications() async =>
      List<NotificationModel>.from(_notifications);
}
