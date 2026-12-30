/// Every backend path the app talks to, relative to [AppConfig.baseUrl].
///
/// Keep this file as the single source of truth for API routes.
class AppEndpoints {
  AppEndpoints._();

  // Auth (no headers)
  static const String login = '/users/login';
  static const String verifyOtp = '/users/verify-otp';

  // Shared user scope (Bearer)
  static const String currentUser = '/users/get_current_user';
  static const String profile = '/users/profile';
  static const String students = '/users/students';
  static const String announcements = '/announcements';
  static String announcement(String id) => '/announcements/$id';

  // Student scope (Bearer + x-student-id)
  static const String studentDashboard = '/users/student-dashboard';
  static const String courses = '/courses';
  static String course(String id) => '/courses/$id';
  static const String studentCourses = '/courses/student';
  static const String recitations = '/recitations/page';
  static const String teacherRecitations = '/recitations';
  static String recitation(String id) => '/recitations/$id';
  static String recitationBulk(String circleId, String sessionId) =>
      '/recitations/circle/$circleId/session/$sessionId/bulk';
  static String recitationSessionRoster(String circleId, String sessionId) =>
      '/recitations/circle/$circleId/session/$sessionId/roster';
  static const String attendance = '/attendance';
  static const String studentNotifications = '/users/student-notifications';
  static const String fcmToken = '/users/fcm-token';
  static const String logout = '/users/logout';
  static const String unreadNotificationsCount = '/users/unread-notifications-count';
  static const String markAllNotificationsRead = '/users/notifications/read-all';
  static const String parentNotes = '/parent-notes/student';
  static const String surahsProgress = '/recitations/surahs/progress';

  // Admin scope (Bearer)
  static const String adminCourses = '/courses/admin';
  static const String createCourse = '/courses';
  static String adminCourse(String id) => '/courses/$id';
  static const String adminStudents = '/users/admin/students';
  static String adminStudent(String id) => '/users/admin/students/$id';
  static const String adminTeachers = '/users/admin/teachers';
  static String adminTeacher(String id) => '/users/admin/teachers/$id';
  static const String adminSupervisors = '/users/super-admin/admins';
  static String adminSupervisor(String id) => '/users/super-admin/admins/$id';
  static const String addParentByAdmin = '/users/add_user';

  static String adminCourseHalaqat(String courseId) =>
      '/courses/admin/$courseId/circles';
  static String adminCreateCircle(String courseId) =>
      '/courses/admin/$courseId/circles';
  static String adminUpdateCircle(String id) =>
      '/courses/admin/circles/$id';
  static const String quranCircles = '/quran-circles';
  static String adminHalaqahManagement(String id) =>
      '/quran-circles/management/$id';
  static String quranCircle(String id) => '/quran-circles/$id';
  static String deleteCircle(String id) => '/quran-circles/$id';

  static const String sessions = '/sessions';
  static String session(String id) => '/sessions/$id';
  static const String teacherCircles = '/teacher-circles';
  static String adminHalaqatSessions(String circleId) =>
      '/sessions/circle/$circleId';
  static String adminSessionAttendance(String sessionId) =>
      '/sessions/$sessionId/attendance';
  static String adminSession(String sessionId) => '/sessions/$sessionId';
  static String adminSessionRecitation(String sessionId) =>
      '/recitations/session/$sessionId/admin';
  static String adminStudentAttendance(String studentId) =>
      '/attendance/admin/students/$studentId';
  static String adminStudentRecitation(String studentId) =>
      '/recitations/admin/students/$studentId/page';
  static String adminStudentSurahProgress(String studentId) =>
      '/recitations/admin/students/$studentId/surahs/progress';
  static String adminStudentNotes(String studentId, String sessionId) =>
      '/parent-notes/student/$studentId/session/$sessionId';
  static const String adminNotifications = '/users/admin/notifications';
  static const String teacherAndAdminNotifications = '/users/teacher-and-admin-notifications';
}
