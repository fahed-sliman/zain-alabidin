/// Every backend path the app talks to, relative to [AppConfig.baseUrl].
///
/// See plan.md §2 for the endpoint → repo → cubit → screen map.
class AppEndpoints {
  AppEndpoints._();

  // Auth (no headers)
  static const String login = '/users/login';
  static const String verifyOtp = '/users/verify-otp';

  // Parent scope (Bearer)
  static const String profile = '/users/profile';
  static const String students = '/users/students';
  static const String announcements = '/announcements/parent';

  // Student scope (Bearer + x-student-id)
  static const String studentDashboard = '/users/student-dashboard';
  static const String quranCourses = '/courses/quran';
  static const String scientificCourses = '/courses/scientific';
  static const String recitations = '/recitations/page';
  static const String attendance = '/attendance';
  static const String studentNotifications = '/users/student-notifications';
  static const String parentNotes = '/parent-notes/student';
  static const String surahsProgress = '/recitations/surahs/progress';
}
