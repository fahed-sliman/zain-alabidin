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
  Future<List<UserSummary>> fetchParentChildren() async {
    if (error != null) throw error!;
    return children;
  }

  @override
  Future<List<UserSummary>> fetchAdminStudents({
    String? courseId,
    String? circleId,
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
  Future<List<UserSummary>> fetchAdminTeachers() async {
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
  Future<List<UserSummary>> fetchAdminSupervisors() async {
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
  Future<List<NotificationModel>> fetchNotifications() async {
    calls++;
    if (error != null) throw error!;
    return notifications;
  }

  @override
  Future<int> fetchUnreadNotificationsCount() async {
    if (error != null) throw error!;
    return unreadCount;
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

class FakeAdminCoursesRepository implements AdminCoursesRepository {
  FakeAdminCoursesRepository({
    this.courses = const <AdminCourse>[],
    this.error,
  });

  List<AdminCourse> courses;
  Object? error;
  int calls = 0;

  @override
  Future<List<AdminCourse>> fetchCourses() async {
    calls++;
    if (error != null) throw error!;
    return courses;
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

  @override
  Future<List<AdminStudent>> fetchStudents({
    String? courseId,
    String? circleId,
  }) async {
    calls++;
    lastCourseId = courseId;
    lastCircleId = circleId;
    if (error != null) throw error!;
    return students;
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

  @override
  Future<List<AdminTeacher>> fetchTeachers() async {
    calls++;
    if (error != null) throw error!;
    return teachers;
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

  @override
  Future<List<AdminSupervisor>> fetchSupervisors() async {
    calls++;
    if (error != null) throw error!;
    return supervisors;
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
    required String teacherName,
  }) async {
    calls.add('createCircle:$courseId');
    if (error != null) throw error!;
    return AdminHalaqah(
      id: 'created-circle',
      name: name,
      courseId: courseId,
      teacherName: teacherName,
    );
  }

  @override
  Future<AdminHalaqah> updateCircle(
    String id, {
    String? name,
    String? teacherName,
  }) async {
    calls.add('updateCircle:$id');
    if (error != null) throw error!;
    return AdminHalaqah(id: id, name: name ?? '');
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
    if (error != null) throw error!;
    return <String, dynamic>{'id': id};
  }

  @override
  Future<void> createSession({
    required String circleId,
    required String startTime,
    required String endTime,
    String? notes,
  }) async {
    calls.add('createSession:$circleId');
    lastStartTime = startTime;
    lastEndTime = endTime;
    lastNotes = notes;
    if (error != null) throw error!;
  }

  @override
  Future<void> deleteSession(String id) async {
    calls.add('deleteSession:$id');
    if (error != null) throw error!;
  }

  @override
  Future<void> updateSession(
    String id, {
    String? notes,
    String? startTime,
    String? endTime,
  }) async {
    calls.add('updateSession:$id');
    lastStartTime = startTime;
    lastEndTime = endTime;
    lastNotes = notes;
    if (error != null) throw error!;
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

  @override
  Future<List<AdminAnnouncement>> fetchAnnouncements() async {
    calls++;
    if (error != null) throw error!;
    return announcements;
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
